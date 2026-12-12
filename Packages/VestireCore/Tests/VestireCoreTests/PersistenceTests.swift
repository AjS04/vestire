import Foundation
import SwiftData
import Testing
@testable import VestireCore

/// Q-02: the wardrobe is stored on the device and survives a relaunch.
@Suite("Persistence")
@MainActor
struct PersistenceTests {
    /// Opens the store the way the app does at launch: same schema, on disk.
    private func openStore(in folder: URL) throws -> ModelContainer {
        try ModelContainer(
            for: Schema(VestireSchema.models),
            configurations: ModelConfiguration(url: folder.appending(path: "wardrobe.store"))
        )
    }

    @Test("Items, outfits and wear logs are still there after recreating the container")
    func survivesRelaunch() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "PersistenceTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        let samples = ClothingItem.makeSamples()
        let expected = Dictionary(uniqueKeysWithValues: samples.map { ($0.id, $0.engineItem) })
        let worn = [samples[0], samples[3], samples[9]]
        let wornIDs = Set(worn.map(\.id))
        samples[0].brand = "Uniqlo"
        samples[0].size = "M"
        samples[0].imageFileName = "shirt.png"
        samples[1].isArchived = true

        // First launch. The container is released at the end of the block, like when the app quits.
        try {
            let container = try openStore(in: folder)
            let context = container.mainContext
            samples.forEach(context.insert)
            try WearTracker.wear(worn, in: context)
            try context.save()
            withExtendedLifetime(container) {}
        }()

        // Second launch.
        let container = try openStore(in: folder)
        let context = container.mainContext
        let items = try context.fetch(FetchDescriptor<ClothingItem>())
        #expect(Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0.engineItem) }) == expected)
        let shirt = try #require(items.first { $0.name == "Weißes Leinenhemd" })
        #expect(shirt.brand == "Uniqlo")
        #expect(shirt.size == "M")
        #expect(shirt.imageFileName == "shirt.png")
        #expect(items.filter(\.isArchived).map(\.name) == ["Marine Strickpullover"])

        let logs = try context.fetch(FetchDescriptor<WearLog>())
        #expect(logs.count == 1)
        #expect(Set(logs.first?.outfit?.items.map(\.id) ?? []) == wornIDs)
    }
}
