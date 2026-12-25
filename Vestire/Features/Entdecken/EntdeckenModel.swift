import SwiftUI
import Observation
import DesignSystem
import VestireCore
import VestireServices

/// State of Entdecken (E-01): colour ideas and new outfits from the user's own items, and archiving.
@MainActor
@Observable
final class EntdeckenModel {
    /// Everything below the header, worked out once per update.
    struct Content {
        struct NewOutfit: Identifiable {
            let outfit: OutfitSuggestion
            let title: String
            let isInPalette: Bool
            var id: String { outfit.id }
        }

        /// Items still missing for the first ideas and outfits; 0 if there are enough.
        let missingItems: Int
        /// `nil` without a colour profile or with too few items.
        let ideas: [ColorIdea]?
        let newOutfits: [NewOutfit]
    }

    /// Holds the routes of Entdecken and `DetailRoute`s.
    var path = NavigationPath()
    /// Offers "Rückgängig" right after archiving.
    let justArchived = JustArchived()
    /// Haptic feedback for archiving (#116).
    private(set) var haptic: VHapticEvent?

    let dependencies: Dependencies
    private var wardrobe: any WardrobeRepository { dependencies.wardrobe }

    init(_ dependencies: Dependencies) {
        self.dependencies = dependencies
    }

    var profile: ColorProfile? { dependencies.colorProfile.profile }

    var content: Content {
        // Read here, so the ideas move on at midnight.
        _ = dependencies.today.now
        let items = wardrobe.activeItems.map(\.engineItem)
        let missing = max(0, OutfitEngine.minimumWardrobeCount - items.count)
        guard missing == 0 else { return Content(missingItems: missing, ideas: nil, newOutfits: []) }

        let request = dependencies.request
        let outfits = OutfitEngine.newOutfits(
            from: items, worn: Set(wardrobe.wearLogs.map(\.record.combination)), request: request
        )
        let titles = OutfitEngine.alternativeTitles(for: outfits.map(\.clothes), comparedTo: [])
        return Content(
            missingItems: 0,
            ideas: profile.map { ColorIdea.ideas(from: items, type: $0.type, request: request) },
            newOutfits: zip(outfits, titles).map { outfit, title in
                .init(outfit: outfit, title: title, isInPalette: OutfitEngine.isInPalette(outfit.items, request: request))
            }
        )
    }

    /// The items as they are in the wardrobe.
    func clothing(_ items: [EngineItem]) -> [ClothingItem] {
        items.compactMap { item in wardrobe.activeItems.first { $0.id == item.id } }
    }

    // MARK: - Actions

    /// Back to the start of Entdecken.
    func showStart() {
        path = NavigationPath()
    }

    func archive(_ item: ClothingItem) {
        guard wardrobe.archiveAndAnnounce(item) else { return }
        haptic = VHapticEvent(.archived)
        path = NavigationPath()
        withVAnimation { justArchived.item = item }
    }

    func undoArchive(_ item: ClothingItem) {
        wardrobe.undoArchive(item)
    }
}
