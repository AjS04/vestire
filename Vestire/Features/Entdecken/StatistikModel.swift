import Foundation
import Observation
import VestireCore
import VestireServices

/// State of Statistik (E-02, E-03): the figures of the last 30 days and the item for "Neu kombinieren".
@MainActor
@Observable
final class StatistikModel {
    /// An item with the number of times it was worn.
    struct Counted {
        let item: ClothingItem
        let count: Int
    }

    /// The item for "Neu kombinieren".
    var combined: UUID?

    let dependencies: Dependencies
    private var wardrobe: any WardrobeRepository { dependencies.wardrobe }

    init(_ dependencies: Dependencies) {
        self.dependencies = dependencies
    }

    var stats: WardrobeStats {
        // Read here, so the period moves on at midnight.
        _ = dependencies.today.now
        return WardrobeStats(
            records: wardrobe.wearLogs.map(\.record), activeItems: wardrobe.activeItems.map(\.engineItem)
        )
    }

    func mostWorn(in stats: WardrobeStats) -> Counted? {
        stats.mostWorn.flatMap { most in item(most.id).map { Counted(item: $0, count: most.count) } }
    }

    /// "Lust auf ein Wiedersehen?"
    func rediscovery(in stats: WardrobeStats) -> Counted? {
        stats.rediscovery(in: wardrobe.activeItems.map(\.engineItem), request: dependencies.request)
            .flatMap { rare in item(rare.id).map { Counted(item: $0, count: rare.count) } }
    }

    private func item(_ id: UUID) -> ClothingItem? { wardrobe.activeItems.first { $0.id == id } }
}
