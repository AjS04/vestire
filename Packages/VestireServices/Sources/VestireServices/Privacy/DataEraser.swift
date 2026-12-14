import Foundation

/// Deletes stored data for Profil → Datenschutz (P-01). Where the data is, is listed in
/// `StorageLocations` (files) and `AppDefaults` (settings).
public struct DataEraser: @unchecked Sendable {
    // UserDefaults is thread-safe; it is just not annotated as Sendable.
    private let defaults: UserDefaults
    private let defaultsDomain: String?
    private let locations: StorageLocations

    /// - Parameter defaultsDomain: name of the domain behind `defaults`: the bundle ID or the suite name.
    public init(
        locations: StorageLocations = .current,
        defaults: UserDefaults = .standard,
        defaultsDomain: String? = Bundle.main.bundleIdentifier
    ) {
        self.locations = locations
        self.defaults = defaults
        self.defaultsDomain = defaultsDomain
    }

    /// "Selfies und Farbprofil löschen": profile, consent and the flag of a running analysis.
    /// The app never writes a selfie to disk; temporary files are emptied in case the system did.
    public func eraseColorProfile() throws {
        AppDefaults.colorProfileKeys.forEach(defaults.removeObject)
        try empty([locations.temporary])
    }

    /// "Alle App-Daten löschen". Close the SwiftData container first.
    /// Goes on after an error, so as much as possible is gone, and then throws the first one.
    public func eraseAll() throws {
        AppDefaults.allKeys.forEach(defaults.removeObject)
        // Also what system frameworks stored in the app's name.
        if let defaultsDomain { defaults.removePersistentDomain(forName: defaultsDomain) }
        // iOS owns these folders and writes them again, so a failure there must not stop the user.
        try? empty(locations.systemState)
        try empty([locations.applicationSupport, locations.caches, locations.temporary])
    }

    /// Deletes everything inside the folders, but not the folders.
    private func empty(_ folders: [URL]) throws {
        let files = FileManager.default
        var firstError: (any Error)?
        for folder in folders where files.fileExists(atPath: folder.path(percentEncoded: false)) {
            do {
                for file in try files.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil) {
                    do { try files.removeItem(at: file) } catch CocoaError.fileNoSuchFile {
                        // SQLite removes its own -wal and -shm files when the store closes.
                    } catch { firstError = firstError ?? error }
                }
            } catch { firstError = firstError ?? error }
        }
        if let firstError { throw firstError }
    }
}
