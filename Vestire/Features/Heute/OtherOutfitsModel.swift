import Foundation
import Observation
import DesignSystem
import VestireCore
import VestireServices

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
    /// Haptic feedback for "Anziehen" (#116).
    private(set) var haptic: VHapticEvent?
    private var selectedID: OutfitOption.ID?
    private let start: Start
    private let dependencies: Dependencies

    init(start: Start, dependencies: Dependencies) {
        self.start = start
        self.dependencies = dependencies
    }

    private var wardrobe: [ClothingItem] { dependencies.wardrobe.activeItems }
    var request: OutfitRequest { dependencies.request }

    func options(for request: OutfitRequest) -> [OutfitOption] {
        let items = wardrobe.map(\.engineItem)
        let records = dependencies.wardrobe.wearLogs.map(\.record)
        return switch start {
        case .outfit(let itemIDs):
            OutfitEngine.options(alternativesTo: itemIDs, from: items, records: records, request: request)
        case .item(let itemID):
            OutfitEngine.options(with: itemID, from: items, records: records, request: request)
        }
    }

    /// The item of "Neu kombiniert mit: …".
    var focusItem: ClothingItem? {
        guard case .item(let id) = start else { return nil }
        return wardrobe.first { $0.id == id }
    }

    /// Heute keeps showing an outfit that was already worn, so choosing another one would do nothing.
    var isOutfitWornToday: Bool { dependencies.wardrobe.wearLogs.todaysOutfit != nil }

    /// The items of an offered outfit as they are in the wardrobe.
    func clothing(of option: OutfitOption) -> [ClothingItem] {
        option.outfit.items.compactMap { item in wardrobe.first { $0.id == item.id } }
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

    /// "Dieses Outfit wählen": Heute shows it for the rest of the day.
    func choose(_ option: OutfitOption) {
        dependencies.today.choose(option.outfit.items.map(\.id))
    }

    /// "Anziehen". Returns `false` and shows the alert if it could not be saved.
    func wear(_ option: OutfitOption) -> Bool {
        let saved = dependencies.wardrobe.wearToday(clothing(of: option), reasons: option.outfit.reasons)
        if saved { haptic = VHapticEvent(.worn) } else { wearFailure = .wear }
        return saved
    }
}
