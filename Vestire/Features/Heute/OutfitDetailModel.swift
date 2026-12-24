import Foundation
import Observation
import SwiftUI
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
        /// Today's wear entry for these clothes.
        let entry: WearLog?
        /// What the button below the items does with the accessory; `nil` for no button.
        let accessoryChange: AccessoryChange?
        /// "Frisch" only if this combination was never worn before today.
        let wasWornBefore: Bool
        /// After "Angezogen" Heute shows the worn outfit, so a new choice would have no effect.
        let offersOtherOutfits: Bool

        @MainActor var canWear: Bool { !items.isEmpty && !items.contains(where: \.isArchived) }
    }

    /// "Ohne Accessoire" and, after that, "Mit Accessoire" (#152).
    enum AccessoryChange {
        case takeOff(EngineItem), putBack(EngineItem)
    }

    /// Without the accessory after "Ohne Accessoire".
    private(set) var itemIDs: [UUID]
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
        let shown = itemIDs.compactMap { id in allItems.first { $0.id == id } }
        let entry = wearLogs.todaysEntry(for: shown.combination)
        // Once worn, the entry says which accessory it was, or that there was none.
        let items = entry?.sortedItems ?? shown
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
            entry: entry,
            accessoryChange: entry == nil ? accessoryChange(for: outfit, request: request) : nil,
            wasWornBefore: WearTracker.wasWorn(
                outfit.combination, before: .now, in: wearLogs.map(\.record), calendar: .current
            ),
            offersOtherOutfits: wearLogs.todaysOutfit == nil
        )
    }

    // MARK: - Accessory (#152)

    private func accessoryChange(for outfit: OutfitSuggestion, request: OutfitRequest) -> AccessoryChange? {
        if let accessory = outfit.accessory { return .takeOff(accessory) }
        guard let id = dependencies.today.takenOffAccessory else { return nil }
        var request = request
        request.accessory = .keep(id)
        let wardrobe = dependencies.wardrobe.activeItems.map(\.engineItem)
        return OutfitEngine.complete(outfit.clothes, from: wardrobe, request: request).accessory.map(AccessoryChange.putBack)
    }

    /// Counts for today and on every screen, so "Anziehen" on Heute records what is really worn.
    func change(_ change: AccessoryChange) {
        switch change {
        case .takeOff(let accessory):
            itemIDs.removeAll { $0 == accessory.id }
            dependencies.today.takeOffAccessory(accessory.id)
            AccessibilityNotification.Announcement("Heute ohne \(accessory.name).").post()
        case .putBack(let accessory):
            itemIDs.append(accessory.id)
            dependencies.today.keepAccessory(accessory.id)
            AccessibilityNotification.Announcement("\(accessory.name) ist wieder dabei.").post()
        }
    }

    // MARK: - Wearing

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
