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

/// The models as they were before the details of #151 (v1.0.0-rc5). Do not change: this is what is on people's phones.
private enum SchemaBeforeTraits {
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
        var archivedAt: Date?
        @Relationship(inverse: \Outfit.items) var outfits: [Outfit] = []

        init(name: String, category: String, colorHex: String, seasons: [String], brand: String?, size: String?, archivedAt: Date?) {
            id = UUID()
            self.name = name
            categoryRaw = category
            self.colorHex = colorHex
            seasonsRaw = seasons
            imageFileName = "\(name).png"
            self.brand = brand
            self.size = size
            createdAt = Date(timeIntervalSince1970: 1_790_000_000)
            isArchived = archivedAt != nil
            self.archivedAt = archivedAt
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

    @Test("A store from before the details opens unchanged, all details are empty, and new ones are kept (#151)")
    func addsDetails() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: "MigrationTests-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        let url = folder.appending(path: "wardrobe.store")
        let day = Date(timeIntervalSince1970: 1_790_500_000)
        var ids: [UUID] = []

        try {
            let container = try ModelContainer(for: Schema(SchemaBeforeTraits.models), configurations: ModelConfiguration(url: url))
            let shirt = SchemaBeforeTraits.ClothingItem(
                name: "Hemd", category: "oberteil", colorHex: "#F5F2EA", seasons: ["sommer"], brand: "Uniqlo", size: "M", archivedAt: nil
            )
            let jeans = SchemaBeforeTraits.ClothingItem(
                name: "Jeans", category: "hose", colorHex: "#2E3A59", seasons: ["herbst", "winter"], brand: nil, size: nil, archivedAt: day
            )
            let context = container.mainContext
            context.insert(shirt)
            context.insert(jeans)
            let outfit = SchemaBeforeTraits.Outfit(items: [shirt, jeans])
            context.insert(outfit)
            context.insert(SchemaBeforeTraits.WearLog(date: day, outfit: outfit))
            try context.save()
            ids = [shirt.id, jeans.id]
            withExtendedLifetime(container) {}
        }()

        func open() throws -> ModelContainer {
            try ModelContainer(for: Schema(VestireSchema.models), configurations: ModelConfiguration(url: url))
        }
        func items(_ container: ModelContainer) throws -> [ClothingItem] {
            try container.mainContext.fetch(FetchDescriptor<ClothingItem>(sortBy: [SortDescriptor(\.name)]))
        }
        try {
            let container = try open()
            let items = try items(container)
            #expect(items.map(\.id) == ids)
            #expect(items.map(\.name) == ["Hemd", "Jeans"])
            #expect(items.map(\.category) == [.oberteil, .hose])
            #expect(items.map(\.colorHex) == ["#F5F2EA", "#2E3A59"])
            #expect(items.map(\.seasons) == [[.sommer], [.herbst, .winter]])
            #expect(items.map(\.imageFileName) == ["Hemd.png", "Jeans.png"])
            #expect(items.map(\.brand) == ["Uniqlo", nil] && items.map(\.size) == ["M", nil])
            #expect(items.map(\.isArchived) == [false, true] && items.map(\.archivedAt) == [nil, day])
            #expect(items.map(\.createdAt) == Array(repeating: Date(timeIntervalSince1970: 1_790_000_000), count: 2))
            let log = try #require(try container.mainContext.fetch(FetchDescriptor<WearLog>()).first)
            #expect(log.date == day && log.outfit?.reasons == ["9 °C"])
            #expect(Set(log.outfit?.items.map(\.id) ?? []) == Set(ids))

            #expect(items.allSatisfy { [$0.kindRaw, $0.necklineRaw, $0.sleeveRaw, $0.lengthRaw] == [nil, nil, nil, nil] })
            items[0].traits = GarmentTraits(kind: .hemd, neckline: .hemdkragen, sleeve: .langarm, length: .normal)
            try container.mainContext.save()
            withExtendedLifetime(container) {}
        }()

        let container = try open()
        let reopened = try items(container)
        #expect(reopened[0].traits == GarmentTraits(kind: .hemd, neckline: .hemdkragen, sleeve: .langarm, length: .normal))
        #expect(reopened[1].traits.isEmpty)
    }
}
