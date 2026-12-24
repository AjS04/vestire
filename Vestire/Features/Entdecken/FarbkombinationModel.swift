import Foundation
import Observation
import DesignSystem
import VestireCore
import VestireServices

/// State of Farbkombination (E-01): the items of the colour idea, today's entry for them, and wearing them.
@MainActor
@Observable
final class FarbkombinationModel {
    let idea: ColorIdea
    var showsWorn = false
    var wearFailure: WearFailure?
    /// Haptic feedback for wearing and "Rückgängig" (#116).
    private(set) var haptic: VHapticEvent?

    private let dependencies: Dependencies

    init(idea: ColorIdea, dependencies: Dependencies) {
        self.idea = idea
        self.dependencies = dependencies
    }

    /// Also archived items: an outfit worn today stays complete.
    var items: [ClothingItem] {
        let allItems = dependencies.wardrobe.allItems
        return idea.outfit.compactMap { item in allItems.first { $0.id == item.id } }
    }

    /// Today's wear entry for exactly these items.
    var entry: WearLog? {
        dependencies.wardrobe.wearLogs.todaysEntry(for: Set(idea.outfit.map(\.id)))
    }

    /// `false` if an item was deleted or archived meanwhile.
    func canWear(_ items: [ClothingItem]) -> Bool {
        items.count == idea.outfit.count && !items.contains(where: \.isArchived)
    }

    /// "Diese Kombination anziehen"
    func wear(_ items: [ClothingItem]) {
        let reasons = OutfitEngine.explain(idea.outfit, request: dependencies.request).reasons
        showsWorn = dependencies.wardrobe.wearToday(items, reasons: reasons)
        if showsWorn { haptic = VHapticEvent(.worn) } else { wearFailure = .wear }
    }

    /// "Eintrag rückgängig machen"
    func undo(_ entry: WearLog) {
        if dependencies.wardrobe.removeWearEntry(entry) {
            showsWorn = false
            haptic = VHapticEvent(.undone)
        } else { wearFailure = .undo }
    }
}
