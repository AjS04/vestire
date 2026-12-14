import Foundation

/// Every folder the app writes to. Nothing may be stored anywhere else, otherwise "Alle App-Daten
/// löschen" (P-01) would miss it; `StorageRegistryTests` checks the source code for that.
public struct StorageLocations: Sendable {
    /// Wardrobe database and photos.
    public let applicationSupport: URL
    public let caches: URL
    public let temporary: URL
    /// Screenshots and window state that iOS keeps for the app switcher. They can show the wardrobe.
    public let systemState: [URL]

    /// The SwiftData store. SQLite adds `-wal` and `-shm` files next to it.
    public var store: URL { applicationSupport.appending(path: "default.store", directoryHint: .notDirectory) }
    /// Photos of clothes (`ImageStore`).
    public var images: URL { applicationSupport.appending(path: "Images", directoryHint: .isDirectory) }

    public init(applicationSupport: URL, caches: URL, temporary: URL, systemState: [URL] = []) {
        self.applicationSupport = applicationSupport
        self.caches = caches
        self.temporary = temporary
        self.systemState = systemState
    }

    /// The folders of the running app.
    public static let current: StorageLocations = {
        #if DEBUG
        // The UI tests have their own folder, so they never change or delete the installed app's data.
        if ProcessInfo.processInfo.arguments.contains("-uitest") {
            return StorageLocations(root: .applicationSupportDirectory.appending(path: "UITests", directoryHint: .isDirectory))
        }
        #endif
        return StorageLocations(
            applicationSupport: .applicationSupportDirectory,
            caches: .cachesDirectory,
            temporary: .temporaryDirectory,
            systemState: [
                .libraryDirectory.appending(path: "SplashBoard/Snapshots", directoryHint: .isDirectory),
                .libraryDirectory.appending(path: "Saved Application State", directoryHint: .isDirectory),
            ]
        )
    }()

    /// All folders below one root, for tests.
    public init(root: URL) {
        self.init(
            applicationSupport: root.appending(path: "Application Support", directoryHint: .isDirectory),
            caches: root.appending(path: "Caches", directoryHint: .isDirectory),
            temporary: root.appending(path: "tmp", directoryHint: .isDirectory)
        )
    }

    /// Creates the folder of the database, which SwiftData expects to exist.
    public func prepare() throws {
        try FileManager.default.createDirectory(at: applicationSupport, withIntermediateDirectories: true)
    }
}
