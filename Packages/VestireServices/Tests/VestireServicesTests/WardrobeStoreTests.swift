import Foundation
import SwiftData
import Testing
import VestireCore
@testable import VestireServices

@Suite("WardrobeStore (K-08, K-09)")
@MainActor
struct WardrobeStoreTests {
    let container: ModelContainer
    let images: ImageStore
    var context: ModelContext { container.mainContext }

    init() throws {
        container = try ModelContainer(
            for: Schema(VestireSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        images = try ImageStore(directory: FileManager.default.temporaryDirectory
            .appending(path: "WardrobeStoreTests-\(UUID().uuidString)", directoryHint: .isDirectory))
    }

    private func makeItem(photo: Data? = Data([1])) async throws -> ClothingItem {
        var file: String?
        if let photo { file = try await images.save(photo) }
        let item = ClothingItem(name: "Hemd", category: .oberteil, colorHex: "#F5F2EA", imageFileName: file, brand: "Uniqlo")
        context.insert(item)
        try context.save()
        return item
    }

    private let changed = WardrobeStore.Details(
        name: "Roter Rock", category: .rock, colorHex: "#B5485D", seasons: [.sommer], brand: nil, size: "38"
    )

    @Test("Changed details are stored; the photo stays")
    func updateDetails() async throws {
        let item = try await makeItem()
        let file = item.imageFileName
        try await WardrobeStore.update(item, with: changed, in: context, images: images)

        let stored = try #require(try ModelContext(container).fetch(FetchDescriptor<ClothingItem>()).first)
        #expect(WardrobeStore.Details(stored) == changed)
        #expect(stored.imageFileName == file)
        #expect(try await images.count() == 1)
        // What the engine sees right after saving.
        #expect(item.engineItem.category == .rock)
        #expect(item.engineItem.seasons == [.sommer])
    }

    @Test("Art, Ausschnitt, Ärmel and Länge are stored, changed and cleared like the other details (#151)")
    func garmentDetails() async throws {
        func stored() throws -> ClothingItem {
            try #require(try ModelContext(container).fetch(FetchDescriptor<ClothingItem>()).first)
        }
        let traits = GarmentTraits(kind: .pullover, neckline: .rollkragen, sleeve: .langarm, length: .normal)
        var details = WardrobeStore.Details(
            name: "Rolli", category: .oberteil, colorHex: "#1A1A1A", seasons: [.winter], brand: nil, size: nil, traits: traits
        )
        let item = try await WardrobeStore.add(details, photo: nil, in: context, images: images)
        #expect(try stored().traits == traits)
        #expect(WardrobeStore.Details(item) == details)

        details.traits = GarmentTraits(kind: .pullover, sleeve: .kurzarm)
        try await WardrobeStore.update(item, with: details, in: context, images: images)
        #expect(try stored().traits == details.traits)

        // `changed` has none.
        try await WardrobeStore.update(item, with: changed, in: context, images: images)
        #expect(try stored().traits.isEmpty)
        #expect(try stored().kindRaw == nil)
    }

    @Test("A new photo replaces the old file", arguments: [true, false])
    func replacePhoto(hadPhoto: Bool) async throws {
        let item = try await makeItem(photo: hadPhoto ? Data([1]) : nil)
        let photo = WardrobeStore.Photo(data: Data([2]), fileExtension: "jpg")
        try await WardrobeStore.update(item, with: WardrobeStore.Details(item), photo: photo, in: context, images: images)

        let file = try #require(item.imageFileName)
        #expect(file.hasSuffix(".jpg"))
        #expect(try await images.load(file) == Data([2]))
        #expect(try await images.count() == 1)
    }

    @Test("Removing the photo deletes the file; the item keeps its details and shows its colour")
    func removePhoto() async throws {
        let item = try await makeItem()
        let details = WardrobeStore.Details(item)
        try await WardrobeStore.update(item, with: details, removesPhoto: true, in: context, images: images)

        let stored = try #require(try ModelContext(container).fetch(FetchDescriptor<ClothingItem>()).first)
        #expect(stored.imageFileName == nil)
        #expect(WardrobeStore.Details(stored) == details)
        #expect(stored.colorHex == "#F5F2EA")
        #expect(try await images.count() == 0)
    }

    @Test("A new photo wins over removing, and removing without a photo changes nothing")
    func removeEdgeCases() async throws {
        let item = try await makeItem()
        let photo = WardrobeStore.Photo(data: Data([3]), fileExtension: "png")
        try await WardrobeStore.update(item, with: WardrobeStore.Details(item), photo: photo, removesPhoto: true, in: context, images: images)
        #expect(try await images.load(try #require(item.imageFileName)) == Data([3]))
        #expect(try await images.count() == 1)

        let plain = try await makeItem(photo: nil)
        try await WardrobeStore.update(plain, with: changed, removesPhoto: true, in: context, images: images)
        #expect(plain.imageFileName == nil)
        #expect(plain.name == "Roter Rock")
        #expect(try await images.count() == 1)
    }

    @Test("Restoring brings an archived item back and is saved")
    func restore() async throws {
        let item = try await makeItem(photo: nil)
        item.archive(on: .now)
        try context.save()
        try WardrobeStore.restore(item, in: context)
        #expect(item.archivedAt == nil)
        #expect(!context.hasChanges)
    }

    @Test("Deleting removes the item and its photo; outfit and wear log stay")
    func delete() async throws {
        let shirt = try await makeItem()
        let jeans = try await makeItem(photo: Data([7]))
        let jeansID = jeans.id
        let jeansFile = try #require(jeans.imageFileName)
        try WearTracker.wear([shirt, jeans], in: context)

        #expect(!shirt.isGone)
        try await WardrobeStore.delete(shirt, in: context, images: images)
        // A view that still shows the item can tell before it reads a value.
        #expect(shirt.isGone)
        #expect(!jeans.isGone)
        #expect(try context.fetch(FetchDescriptor<ClothingItem>()).map(\.id) == [jeansID])
        #expect(try await images.count() == 1)
        #expect(try await images.load(jeansFile) == Data([7]))
        let log = try #require(try context.fetch(FetchDescriptor<WearLog>()).first)
        #expect(log.record.itemIDs == [jeansID])
        #expect(try context.fetchCount(FetchDescriptor<Outfit>()) == 1)
    }

    @Test("Undo right after saving removes the new item and its photo file (K-04)")
    func undoAfterSaving() async throws {
        let kept = try await makeItem(photo: Data([2]))
        let saved = try await makeItem(photo: Data([3]))
        #expect(try await images.count() == 2)

        try await WardrobeStore.delete(saved, in: context, images: images)

        #expect(try context.fetch(FetchDescriptor<ClothingItem>()).map(\.id) == [kept.id])
        #expect(try await images.count() == 1)
        #expect(try await images.load(try #require(kept.imageFileName)) == Data([2]))
    }

    @Test("Deleting an item without a photo")
    func deleteWithoutPhoto() async throws {
        let item = try await makeItem(photo: nil)
        try await WardrobeStore.delete(item, in: context, images: images)
        #expect(try context.fetchCount(FetchDescriptor<ClothingItem>()) == 0)
    }
}
