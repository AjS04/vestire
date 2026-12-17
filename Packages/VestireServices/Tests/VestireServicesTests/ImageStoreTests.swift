import Foundation
import Testing
@testable import VestireServices

@Suite("ImageStore")
struct ImageStoreTests {
    private func makeStore() throws -> ImageStore {
        let dir = FileManager.default.temporaryDirectory
            .appending(path: "ImageStoreTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        return try ImageStore(directory: dir)
    }

    @Test("Saves and loads the same bytes")
    func roundTrip() async throws {
        let store = try makeStore()
        let data = Data([0x01, 0x02, 0x03])
        let name = try await store.save(data)
        #expect(try await store.load(name) == data)
    }

    /// macOS keeps the attribute, so this runs without a device. The Simulator doesn't report it.
    @Test("Photos can only be read while the iPhone is unlocked (V2)")
    func photosAreProtected() async throws {
        let store = try makeStore()
        let path = store.url(for: try await store.save(Data([0x01]))).path(percentEncoded: false)
        #expect(try FileManager.default.attributesOfItem(atPath: path)[.protectionKey] as? FileProtectionType == .complete)
    }

    @Test("Loading a missing file throws notFound")
    func missing() async throws {
        let store = try makeStore()
        await #expect(throws: ImageStore.StoreError.notFound("nope.png")) {
            try await store.load("nope.png")
        }
    }
}

@Suite("ImageStore · delete items")
struct ImageStoreDeleteTests {
    @Test("Deleting several names removes only those files and ignores missing ones")
    func deleteMany() async throws {
        let dir = FileManager.default.temporaryDirectory
            .appending(path: "ImageStoreTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        let store = try ImageStore(directory: dir)
        let a = try await store.save(Data([0x01]))
        let b = try await store.save(Data([0x02]), fileExtension: "jpg")
        let keep = try await store.save(Data([0x03]))
        try await store.delete([a, b, "missing.png"])
        #expect(try await store.count() == 1)
        #expect(try await store.load(keep) == Data([0x03]))
    }
}

@Suite("ImageStore · paths with spaces")
struct ImageStoreSpaceTests {
    /// The real store lives in "Application Support" — a folder name with a space.
    @Test("Load, delete and count work when the folder name contains a space")
    func spaceInPath() async throws {
        let dir = FileManager.default.temporaryDirectory
            .appending(path: "Image Store \(UUID().uuidString)/Application Support", directoryHint: .isDirectory)
        let store = try ImageStore(directory: dir)
        let name = try await store.save(Data([0x07]))
        #expect(try await store.load(name) == Data([0x07]))
        #expect(try await store.count() == 1)
        try await store.delete(name)
        #expect(try await store.count() == 0)
    }
}
