import SwiftUI
import VestireCore

/// Screens that Heute and Kleiderschrank both open in their own navigation stack.
/// Outfits are passed as item IDs in the order of the outfit (main piece first).
enum DetailRoute: Hashable {
    /// Kleidungsdetail (Flow-16)
    case item(ClothingItem)
    /// Outfitdetail (Flow-17)
    case outfit([UUID])
    /// Andere Outfits (Flow-08), starting from this outfit
    case otherOutfits([UUID])
    /// Archiv (Flow-16b)
    case archive
}

extension View {
    /// - Parameters:
    ///   - onArchive: the user confirmed "Archivieren" on Kleidungsdetail.
    ///   - onShowToday: back to the start of Heute, after choosing or wearing an outfit.
    func detailDestinations(
        onArchive: @escaping (ClothingItem) -> Void, onShowToday: @escaping () -> Void
    ) -> some View {
        navigationDestination(for: DetailRoute.self) { route in
            switch route {
            case .item(let item): ItemDetailView(item: item) { onArchive(item) }
            case .outfit(let itemIDs): OutfitDetailView(itemIDs: itemIDs, onShowToday: onShowToday)
            case .otherOutfits(let itemIDs): OtherOutfitsView(start: .outfit(itemIDs), onChosen: onShowToday)
            case .archive: ArchiveView()
            }
        }
    }
}
