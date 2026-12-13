import Foundation
import SwiftData
import SwiftUI
import VestireCore

/// Wear tracking (H-03) as used by Heute, Outfitdetail and Kleidungsdetail.
extension ModelContext {
    /// "Anziehen" / "Angezogen": records the items as worn today.
    func wearToday(_ items: [ClothingItem], reasons: [String]) -> Bool {
        guard !items.isEmpty else { return false }
        do {
            try WearTracker.wear(items, reasons: reasons, in: self)
            return true
        } catch {
            assertionFailure("Wear log not saved: \(error)")
            return false
        }
    }

    /// "Eintrag rückgängig machen"
    func undoWear(_ log: WearLog) -> Bool {
        do {
            try WearTracker.undo(log, in: self)
        } catch {
            assertionFailure("Wear log not deleted: \(error)")
            return false
        }
        AccessibilityNotification.Announcement("Eintrag entfernt.").post()
        return true
    }
}

extension [WearLog] {
    /// The latest outfit worn today, if any. A single item marked on Kleidungsdetail (K-07) is no outfit.
    var todaysOutfit: WearLog? {
        let record = WearTracker.latestRecord(
            on: .now, in: filter { !$0.isSingleItemEntry }.map(\.record), calendar: .current
        )
        return record.flatMap { record in first { $0.id == record.id } }
    }

    /// Today's entry for exactly these items.
    func todaysEntry(for itemIDs: Set<UUID>) -> WearLog? {
        let record = WearTracker.record(for: itemIDs, on: .now, in: map(\.record), calendar: .current)
        return record.flatMap { record in first { $0.id == record.id } }
    }
}

extension WearLog {
    /// The worn items in a stable order (SwiftData doesn't keep relationship order).
    var sortedItems: [ClothingItem] {
        let order = Dictionary(uniqueKeysWithValues: ClothingCategory.allCases.enumerated().map { ($1, $0) })
        return (outfit?.items ?? []).sorted {
            (order[$0.category] ?? 0, $0.name) < (order[$1.category] ?? 0, $1.name)
        }
    }
}
