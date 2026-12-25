import Foundation
import Observation
import DesignSystem
import VestireCore
import VestireServices

/// State of the wardrobe grid (K-05, K-06, K-09): the items, search and filters, and archiving.
@MainActor
@Observable
final class KleiderschrankModel {
    var path: [DetailRoute] = []
    var filter = WardrobeFilter()
    /// Offers "Rückgängig" right after archiving.
    let justArchived = JustArchived()
    /// Haptic feedback for archiving (#116).
    private(set) var haptic: VHapticEvent?

    let dependencies: Dependencies
    private var wardrobe: any WardrobeRepository { dependencies.wardrobe }

    init(_ dependencies: Dependencies) {
        self.dependencies = dependencies
    }

    /// Newest first.
    var items: [ClothingItem] { wardrobe.activeItems }
    var visibleItems: [ClothingItem] { items.filter(filter.matches) }
    var archivedCount: Int { wardrobe.archivedItems.count }
    /// How often each item was worn.
    var wearCounts: [UUID: Int] { WearTracker.wearCounts(wardrobe.wearLogs.map(\.record)) }

    // MARK: - Texts

    var subtitle: String {
        if items.isEmpty { return "Noch keine Teile" }
        if filter.isActive { return "\(visibleItems.count) von \(items.count) Teilen" }
        return "\(WardrobeFilter.countLabel(items.count)) · viele Möglichkeiten"
    }

    /// "Für „Gelb“ in Oberteile gibt es nichts. Probier einen anderen Filter oder setz alle zurück."
    var noResultsHint: String {
        let query = filter.searchText.trimmingCharacters(in: .whitespaces)
        let terms = [query.isEmpty ? nil : query, filter.kind?.label, filter.colorFamily?.label, filter.season?.label].compactMap { $0 }
        let hasFilter = filter.category != nil || filter.hasMenuFilters
        let tip = hasFilter ? "Probier einen anderen Filter oder setz alle zurück." : "Probier einen anderen Suchbegriff."
        switch (terms.isEmpty, filter.category) {
        case (false, let category?): return "Für „\(terms.joined(separator: ", "))“ in \(category.pluralLabel) gibt es nichts. \(tip)"
        case (false, nil): return "Für „\(terms.joined(separator: ", "))“ gibt es nichts. \(tip)"
        case (true, let category?): return "In \(category.pluralLabel) gibt es noch nichts. \(tip)"
        case (true, nil): return tip
        }
    }

    // MARK: - Actions

    func showGrid() {
        path = []
    }

    func openArchive() {
        justArchived.item = nil
        path = [.archive]
    }

    func archive(_ item: ClothingItem) {
        guard wardrobe.archiveAndAnnounce(item) else { return }
        haptic = VHapticEvent(.archived)
        path = []
        withVAnimation { justArchived.item = item }
    }

    func undoArchive(_ item: ClothingItem) {
        wardrobe.undoArchive(item)
    }

    // MARK: - Debug helpers

    #if DEBUG
    func insertSamples() async {
        // The last one added comes first in the grid.
        for item in ClothingItem.makeSamples().reversed() {
            _ = try? await wardrobe.add(.init(item), photo: nil)
        }
    }

    /// Deletes every item and its photo file.
    func deleteAll() async {
        justArchived.item = nil
        for item in wardrobe.allItems { try? await wardrobe.delete(item) }
        ThumbnailCache.shared.removeAll()
    }
    #endif
}
