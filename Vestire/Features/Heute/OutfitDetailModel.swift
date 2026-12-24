import Foundation
import Observation
import DesignSystem
import VestireCore
import VestireServices

/// State of Outfitdetail (H-05): the outfit of these items, today's entry for it, and wearing and undoing it.
@MainActor
@Observable
final class OutfitDetailModel {
    /// Everything the screen shows, worked out once per update.
    struct Content {
        /// Also archived items: an outfit worn today stays complete.
        let items: [ClothingItem]
        let outfit: OutfitSuggestion
        let harmony: ColorHarmony
        /// Only what is known and true: no tick for rain without a jacket; the appointment from the calendar (P-04).
        let facts: [String]
        /// Today's wear entry for exactly these items.
        let entry: WearLog?
        /// "Frisch" only if this combination was never worn before today.
        let wasWornBefore: Bool
        /// After "Angezogen" Heute shows the worn outfit, so a new choice would have no effect.
        let offersOtherOutfits: Bool

        @MainActor var canWear: Bool { !items.isEmpty && !items.contains(where: \.isArchived) }
    }

    let itemIDs: [UUID]
    var showsWorn = false
    var wearFailure: WearFailure?
    /// Haptic feedback for wearing and "Rückgängig" (#116).
    private(set) var haptic: VHapticEvent?

    private let dependencies: Dependencies

    init(itemIDs: [UUID], dependencies: Dependencies) {
        self.itemIDs = itemIDs
        self.dependencies = dependencies
    }

    var weather: WeatherModel { dependencies.weather }
    var profile: ColorProfile? { dependencies.colorProfile.profile }
    var occasionEvent: DayEvent? { dependencies.calendar.occasionEvent() }

    var content: Content {
        let allItems = dependencies.wardrobe.allItems
        let wearLogs = dependencies.wardrobe.wearLogs
        let items = itemIDs.compactMap { id in allItems.first { $0.id == id } }
        let request = dependencies.request
        let outfit = OutfitEngine.explain(items.map(\.engineItem), request: request)
        return Content(
            items: items,
            outfit: outfit,
            harmony: ColorHarmony(items: outfit.items, type: profile?.type),
            facts: [
                OutfitEngine.suitsWeather(outfit.items, request: request) == true ? OutfitReasons.weatherNote(request) : nil,
                request.occasion,
            ].compactMap { $0 },
            entry: wearLogs.todaysEntry(for: Set(itemIDs)),
            wasWornBefore: WearTracker.wasWorn(
                Set(itemIDs), before: .now, in: wearLogs.map(\.record), calendar: .current
            ),
            offersOtherOutfits: wearLogs.todaysOutfit == nil
        )
    }

    /// "Angezogen"
    func wear(_ content: Content) {
        showsWorn = dependencies.wardrobe.wearToday(content.items, reasons: content.outfit.reasons)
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
