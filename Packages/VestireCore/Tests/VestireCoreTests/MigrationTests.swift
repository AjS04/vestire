import Foundation
import SwiftData
import Testing
@testable import VestireCore

/// The models as they were before `archivedAt` (R1). Do not change: this is what is on people's phones.
private enum SchemaBeforeArchivedAt {
    static let models: [any PersistentModel.Type] = [ClothingItem.self, Outfit.self, WearLog.self]

    @Model final class ClothingItem {
        @Attribute(.unique) var id: UUID
        var name: String
        var categoryRaw: String
        var colorHex: String
        var seasonsRaw: [String]
        var imageFileName: String?
        var brand: String?
        var size: String?
        var createdAt: Date
        var isArchived: Bool
        @Relationship(inverse: \Outfit.items) var outfits: [Outfit] = []

        init(name: String, category: String, colorHex: String, seasons: [String], imageFileName: String?, brand: String?) {
            id = UUID()
            self.name = name
            categoryRaw = category
            self.colorHex = colorHex
            seasonsRaw = seasons
            self.imageFileName = imageFileName
            self.brand = brand
            createdAt = Date(timeIntervalSince1970: 1_790_000_000)
            isArchived = false
        }
    }

    @Model final class Outfit {
        @Attribute(.unique) var id: UUID
        var createdAt: Date
        var items: [ClothingItem] = []
        var reasons: [String]
        var isFavorite: Bool
        @Relationship(deleteRule: .cascade, inverse: \WearLog.outfit) var wearLogs: [WearLog] = []

        init(items: [ClothingItem]) {
            id = UUID()
            createdAt = .now
            self.items = items
            reasons = ["9 °C"]
            isFavorite = false
        }
    }

    @Model final class WearLog {
        @Attribute(.unique) var id: UUID
        var date: Date
        var outfit: Outfit?

        init(date: Date, outfit: Outfit) {
            id = UUID()
            self.date = date
            self.outfit = outfit
        }
    }
}

@Suite("Migration")
@MainActor
struct MigrationTests {
    @Test("A store from before archivedAt opens with all data, and the new field works")
    func addsArchivedAt() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "MigrationTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "wardrobe.store")
        let wornAt = Date(timeIntervalSince1970: 1_790_500_000)

        try {
            let container = try ModelContainer(
                for: Schema(SchemaBeforeArchivedAt.models), configurations: ModelConfiguration(url: url)
            )
            let shirt = SchemaBeforeArchivedAt.ClothingItem(
                name: "Hemd", category: "oberteil", colorHex: "#F5F2EA", seasons: ["sommer"], imageFileName: "hemd.png", brand: "Uniqlo"
            )
            let jeans = SchemaBeforeArchivedAt.ClothingItem(
                name: "Jeans", category: "hose", colorHex: "#2E3A59", seasons: ["herbst", "winter"], imageFileName: nil, brand: nil
            )
            let context = container.mainContext
            context.insert(shirt)
            context.insert(jeans)
            let outfit = SchemaBeforeArchivedAt.Outfit(items: [shirt, jeans])
            context.insert(outfit)
            context.insert(SchemaBeforeArchivedAt.WearLog(date: wornAt, outfit: outfit))
            try context.save()
            withExtendedLifetime(container) {}
        }()

        func open() throws -> ModelContainer {
            try ModelContainer(for: Schema(VestireSchema.models), configurations: ModelConfiguration(url: url))
        }
        try {
            let container = try open()
            let context = container.mainContext
            let items = try context.fetch(FetchDescriptor<ClothingItem>(sortBy: [SortDescriptor(\.name)]))
            #expect(items.map(\.name) == ["Hemd", "Jeans"])
            #expect(items.map(\.archivedAt) == [nil, nil])
            #expect(items.map(\.isArchived) == [false, false])
            #expect(items[0].imageFileName == "hemd.png")
            #expect(items[0].brand == "Uniqlo")
            #expect(items[1].seasons == [.herbst, .winter])
            let log = try #require(try context.fetch(FetchDescriptor<WearLog>()).first)
            #expect(log.date == wornAt)
            #expect(Set(log.outfit?.items.map(\.id) ?? []) == Set(items.map(\.id)))

            items[0].archive(on: wornAt)
            try context.save()
            withExtendedLifetime(container) {}
        }()

        let container = try open()
        let archived = try container.mainContext.fetch(FetchDescriptor(predicate: ClothingItem.archivedFilter))
        #expect(archived.map(\.archivedAt) == [wornAt])
    }
}
