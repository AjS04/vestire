import Foundation

/// Stores clothing photos as files in Application Support.
/// SwiftData keeps only the returned file name (see CLAUDE.md → Rules).
public actor ImageStore {
    public enum StoreError: Error, Equatable {
        case notFound(String)
    }

    /// Shared store in Application Support/Images. `nil` only if that folder cannot be created.
    public static let shared: ImageStore? = try? ImageStore()

    public nonisolated let directory: URL
    private let fileManager = FileManager.default

    /// - Parameter directory: Override for tests. Defaults to `Application Support/Images`.
    public init(directory: URL? = nil) throws {
        let base = try directory ?? FileManager.default
            .url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
            .appending(path: "Images", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        self.directory = base
    }

    /// Saves image data and returns the generated file name.
    @discardableResult
    public func save(_ data: Data, fileExtension: String = "png") throws -> String {
        let name = "\(UUID().uuidString).\(fileExtension)"
        try data.write(to: url(for: name), options: [.atomic, .completeFileProtection])
        return name
    }

    public func load(_ fileName: String) throws -> Data {
        let fileURL = url(for: fileName)
        guard fileManager.fileExists(atPath: fileURL.path(percentEncoded: false)) else { throw StoreError.notFound(fileName) }
        return try Data(contentsOf: fileURL)
    }

    public func delete(_ fileName: String) throws {
        let fileURL = url(for: fileName)
        if fileManager.fileExists(atPath: fileURL.path(percentEncoded: false)) {
            try fileManager.removeItem(at: fileURL)
        }
    }

    /// Deletes several files, e.g. when items are deleted. Missing files are ignored.
    public func delete(_ fileNames: some Sequence<String>) throws {
        for name in fileNames {
            try delete(name)
        }
    }

    /// Removes every stored image ("Alle Daten löschen" in Profil → Datenschutz).
    public func deleteAll() throws {
        for file in try fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil) {
            try fileManager.removeItem(at: file)
        }
    }

    public func count() throws -> Int {
        try fileManager.contentsOfDirectory(atPath: directory.path(percentEncoded: false)).count
    }

    /// File URL for a stored name, for read-only use such as thumbnail decoding.
    public nonisolated func url(for fileName: String) -> URL {
        directory.appending(path: fileName, directoryHint: .notDirectory)
    }
}
