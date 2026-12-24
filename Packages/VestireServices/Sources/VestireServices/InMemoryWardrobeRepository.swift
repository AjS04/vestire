import Foundation
import SwiftData
import VestireCore

/// The repository for previews and tests: the same rules as in the app, but nothing is kept.
/// Items and wear entries stay in memory, photos go to a temporary folder.
@MainActor
public final class InMemoryWardrobeRepository: WardrobeRepository {
    private let live: LiveWardrobeRepository

    /// - Parameters:
    ///   - samples: starts with the twelve example items.
    ///   - wornToday: also records an outfit (shirt, jeans, sneakers) as worn today.
    ///   - wornThisMonth: also records outfits of the last weeks, for Statistik.
    public init(
        samples: Bool = false, wornToday: Bool = false, wornThisMonth: Bool = false, images: ImageStore? = nil
    ) {
        do {
            let container = try ModelContainer(
                for: Schema(VestireSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true)
            )
            let context = container.mainContext
            if samples {
                let items = ClothingItem.makeSamples()
                items.forEach(context.insert)
                if wornThisMonth { try WearTracker.wearSampleHistory(items, in: context) }
                if wornToday { try WearTracker.wear([items[0], items[3], items[9]], in: context) }
                try context.save()
            }
            let folder = FileManager.default.temporaryDirectory.appending(path: "InMemoryWardrobe-\(UUID().uuidString)")
            live = LiveWardrobeRepository(context: context, images: try images ?? ImageStore(directory: folder))
        } catch {
            fatalError("No wardrobe in memory: \(error)")
        }
    }

    public var activeItems: [ClothingItem] { live.activeItems }
    public var archivedItems: [ClothingItem] { live.archivedItems }
    public var wearLogs: [WearLog] { live.wearLogs }

    @discardableResult
    public func add(_ details: WardrobeStore.Details, photo: WardrobeStore.Photo?) async throws -> ClothingItem {
        try await live.add(details, photo: photo)
    }

    public func update(
        _ item: ClothingItem, with details: WardrobeStore.Details, photo: WardrobeStore.Photo?, removesPhoto: Bool
    ) async throws {
        try await live.update(item, with: details, photo: photo, removesPhoto: removesPhoto)
    }

    public func archive(_ item: ClothingItem) throws { try live.archive(item) }
    public func restore(_ item: ClothingItem) throws { try live.restore(item) }
    public func delete(_ item: ClothingItem) async throws { try await live.delete(item) }

    @discardableResult
    public func wear(_ items: [ClothingItem], reasons: [String]) throws -> WearLog {
        try live.wear(items, reasons: reasons)
    }

    @discardableResult
    public func wearSingle(_ item: ClothingItem) throws -> WearLog? { try live.wearSingle(item) }
    public func undoWear(_ log: WearLog) throws { try live.undoWear(log) }
}
