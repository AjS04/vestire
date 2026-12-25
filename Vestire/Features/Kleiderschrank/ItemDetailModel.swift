import Foundation
import Observation
import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// State of Kleidungsdetail (K-07): wear history, matching outfits, and marking the item as worn.
@MainActor
@Observable
final class ItemDetailModel {
    let item: ClothingItem
    var wearFailure: WearFailure?
    /// Haptic feedback for "Rückgängig" (#116).
    private(set) var haptic: VHapticEvent?

    let dependencies: Dependencies
    private var wardrobe: any WardrobeRepository { dependencies.wardrobe }

    init(item: ClothingItem, dependencies: Dependencies) {
        self.item = item
        self.dependencies = dependencies
    }

    /// Deleted in the Archiv while the details are open in another tab. Check this before anything else (#87).
    var isGone: Bool {
        // Read here, so the screen hears about it: the deleted item itself no longer reports changes.
        _ = wardrobe.archivedItems
        return item.isGone
    }

    var profile: ColorProfile? { dependencies.colorProfile.profile }
    var stats: ItemStats { WearTracker.stats(for: item.id, in: wardrobe.wearLogs.map(\.record)) }

    /// Best first. If today's outfit on Heute, chosen (H-02) or suggested, has this item, it comes before all others.
    var matchingOutfits: [OutfitSuggestion] {
        let items = wardrobe.activeItems.map(\.engineItem)
        let request = dependencies.request
        let today = dependencies.today
        let outfitToday = today.chosenItems(in: items) ?? today.keptSuggestion(in: items, request: request)?.clothes
        return OutfitEngine.suggestions(containing: item.id, from: items, request: request, chosenToday: outfitToday)
    }

    /// Why there is no outfit with this item today.
    var noOutfitHint: String { OutfitEngine.noOutfitHint(for: item.engineItem, request: dependencies.request) }

    /// The items of an outfit as they are in the wardrobe.
    func clothing(of outfit: OutfitSuggestion) -> [ClothingItem] {
        outfit.items.compactMap { item in wardrobe.activeItems.first { $0.id == item.id } }
    }

    // MARK: - Actions

    /// "Als getragen markieren"
    func markWorn() {
        do {
            try wardrobe.wearSingle(item)
        } catch {
            wearFailure = .wear
            return
        }
        AccessibilityNotification.Announcement("Heute getragen.").post()
    }

    func undo(_ logID: UUID) {
        guard let log = wardrobe.wearLogs.first(where: { $0.id == logID }) else { return }
        if wardrobe.removeWearEntry(log) { haptic = VHapticEvent(.undone) } else { wearFailure = .undo }
    }
}
