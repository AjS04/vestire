import Foundation
import Observation
import SwiftData
import VestireCore

/// The repository of the app: SwiftData for items and wear entries, `ImageStore` for the photos.
/// Changes go through `WardrobeStore` and `WearTracker`; afterwards the lists are read again.
@MainActor
@Observable
public final class LiveWardrobeRepository: WardrobeRepository {
    public private(set) var activeItems: [ClothingItem] = []
    public private(set) var archivedItems: [ClothingItem] = []
    public private(set) var wearLogs: [WearLog] = []

    @ObservationIgnored let context: ModelContext
    /// A context doesn't keep its container alive, and without one every change ends the app.
    @ObservationIgnored private let container: ModelContainer
    @ObservationIgnored private let images: ImageStore?

    public init(context: ModelContext, images: ImageStore? = .shared) {
        self.context = context
        container = context.container
        self.images = images
        refresh()
    }

    @discardableResult
    public func add(_ details: WardrobeStore.Details, photo: WardrobeStore.Photo?) async throws -> ClothingItem {
        let item = try await WardrobeStore.add(details, photo: photo, in: context, images: photoStore())
        refresh()
        return item
    }

    /// The lists stay the same; the item itself is observed.
    public func update(
        _ item: ClothingItem, with details: WardrobeStore.Details, photo: WardrobeStore.Photo?, removesPhoto: Bool
    ) async throws {
        try await WardrobeStore.update(
            item, with: details, photo: photo, removesPhoto: removesPhoto, in: context, images: photoStore()
        )
    }

    public func archive(_ item: ClothingItem) throws {
        try WardrobeStore.archive(item, in: context)
        refresh()
    }

    public func restore(_ item: ClothingItem) throws {
        try WardrobeStore.restore(item, in: context)
        refresh()
    }

    public func delete(_ item: ClothingItem) async throws {
        // Before the photo file is deleted: screens redraw meanwhile and must not find the deleted item (#87).
        try await WardrobeStore.delete(item, in: context, images: photoStore(), onDeleted: refresh)
    }

    @discardableResult
    public func wear(_ items: [ClothingItem], reasons: [String]) throws -> WearLog {
        let log = try WearTracker.wear(items, reasons: reasons, in: context)
        refresh()
        return log
    }

    @discardableResult
    public func wearSingle(_ item: ClothingItem) throws -> WearLog? {
        let log = try WearTracker.wearSingle(item, in: context)
        refresh()
        return log
    }

    public func undoWear(_ log: WearLog) throws {
        try WearTracker.undo(log, in: context)
        refresh()
    }

    // MARK: - Private

    private func photoStore() throws -> ImageStore {
        guard let images else { throw WardrobeError.photosUnavailable }
        return images
    }

    private func refresh() {
        activeItems = fetch(ClothingItem.activeFilter, by: SortDescriptor(\.createdAt, order: .reverse), current: activeItems)
        archivedItems = fetch(ClothingItem.archivedFilter, by: SortDescriptor(\.archivedAt, order: .reverse), current: archivedItems)
        wearLogs = fetch(nil, by: SortDescriptor(\.date, order: .reverse), current: wearLogs)
    }

    /// If reading fails, the list stays, without anything that was deleted.
    private func fetch<Model: PersistentModel>(
        _ filter: Predicate<Model>?, by order: SortDescriptor<Model>, current: [Model]
    ) -> [Model] {
        (try? context.fetch(FetchDescriptor(predicate: filter, sortBy: [order])))
            ?? current.filter { $0.modelContext != nil && !$0.isDeleted }
    }
}
