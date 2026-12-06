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

    @Test("deleteAll removes every file")
    func deleteAll() async throws {
        let store = try makeStore()
        try await store.save(Data([0x01]))
        try await store.save(Data([0x02]))
        try await store.deleteAll()
        #expect(try await store.count() == 0)
    }

    @Test("Loading a missing file throws notFound")
    func missing() async throws {
        let store = try makeStore()
        await #expect(throws: ImageStore.StoreError.notFound("nope.png")) {
            try await store.load("nope.png")
        }
    }
}
