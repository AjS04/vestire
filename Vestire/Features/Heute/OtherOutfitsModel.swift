import Foundation
import Observation
import SwiftData
import VestireCore

/// State of Andere Outfits (H-02): which outfits are offered, which one is selected, and what the
/// button does with it. The rules are in `OutfitEngine.options`.
@MainActor
@Observable
final class OtherOutfitsModel {
    enum Start: Hashable {
        /// The outfit the user came from, selected at first, and alternatives to it.
        case outfit([UUID])
        /// Only outfits with this item ("Neu kombinieren" on Statistik, E-02).
        case item(UUID)
    }

    /// Up to this number of outfits the hint "Füge mehr Teile hinzu …" is shown.
    private static let fewOptions = 2

    var wearFailure: WearFailure?
    private var selectedID: OutfitOption.ID?
    private let start: Start

    init(start: Start) {
        self.start = start
    }

    func options(in wardrobe: [ClothingItem], wearLogs: [WearLog], request: OutfitRequest) -> [OutfitOption] {
        let items = wardrobe.map(\.engineItem)
        let records = wearLogs.map(\.record)
        return switch start {
        case .outfit(let itemIDs):
            OutfitEngine.options(alternativesTo: itemIDs, from: items, records: records, request: request)
        case .item(let itemID):
            OutfitEngine.options(with: itemID, from: items, records: records, request: request)
        }
    }

    /// The item of "Neu kombiniert mit: …".
    func focusItem(in wardrobe: [ClothingItem]) -> ClothingItem? {
        guard case .item(let id) = start else { return nil }
        return wardrobe.first { $0.id == id }
    }

    func showsFewOptionsHint(for options: [OutfitOption]) -> Bool {
        options.count <= Self.fewOptions
    }

    /// The tapped outfit, or the first one.
    func selected(in options: [OutfitOption]) -> OutfitOption? {
        options.first { $0.id == selectedID } ?? options.first
    }

    func select(_ option: OutfitOption) {
        selectedID = option.id
    }

    /// "Anziehen". Returns `false` and shows the alert if it could not be saved.
    func wear(_ option: OutfitOption, from wardrobe: [ClothingItem], in context: ModelContext) -> Bool {
        let items = option.outfit.items.compactMap { item in wardrobe.first { $0.id == item.id } }
        let saved = context.wearToday(items, reasons: option.outfit.reasons)
        if !saved { wearFailure = .wear }
        return saved
    }
}
