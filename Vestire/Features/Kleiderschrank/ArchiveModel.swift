import Foundation
import Observation
import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// State of the Archiv (K-09): the archived items, restoring them and deleting them for good (R2).
@MainActor
@Observable
final class ArchiveModel {
    /// Asks "… endgültig löschen?" for this item.
    var itemToDelete: ClothingItem?
    var error: String?
    /// Haptic feedback for deleting for good (#116).
    private(set) var haptic: VHapticEvent?

    private let wardrobe: any WardrobeRepository

    init(wardrobe: any WardrobeRepository) {
        self.wardrobe = wardrobe
    }

    /// Last archived first.
    var items: [ClothingItem] { wardrobe.archivedItems }
    /// How often each item was worn.
    var wearCounts: [UUID: Int] { WearTracker.wearCounts(wardrobe.wearLogs.map(\.record)) }

    func restore(_ item: ClothingItem) {
        let name = item.name
        var restored = true
        withVAnimation {
            do { try wardrobe.restore(item) } catch { restored = false }
        }
        if restored {
            AccessibilityNotification.Announcement("\(name) ist wieder im Kleiderschrank.").post()
        } else {
            error = "Das Teil konnte nicht wiederhergestellt werden."
        }
    }

    func delete(_ item: ClothingItem) async {
        do {
            try await wardrobe.delete(item)
        } catch {
            self.error = "Das Teil konnte nicht gelöscht werden."
            return
        }
        // No copy of the deleted photo stays in memory.
        ThumbnailCache.shared.removeAll()
        haptic = VHapticEvent(.deleted)
        AccessibilityNotification.Announcement("Endgültig gelöscht.").post()
    }
}
