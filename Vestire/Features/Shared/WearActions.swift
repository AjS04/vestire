import Foundation
import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// Wear tracking (H-03) as used by Heute, Outfitdetail and Kleidungsdetail.
extension WardrobeRepository {
    /// "Anziehen" / "Angezogen": records the items as worn today.
    func wearToday(_ items: [ClothingItem], reasons: [String]) -> Bool {
        guard !items.isEmpty else { return false }
        do {
            try wear(items, reasons: reasons)
            return true
        } catch {
            return false
        }
    }

    /// "Eintrag rückgängig machen"
    func removeWearEntry(_ log: WearLog) -> Bool {
        do {
            try undoWear(log)
        } catch {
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

    /// Today's entry for these clothes, whatever the accessory (`OutfitSuggestion.combination`).
    func todaysEntry(for combination: Set<UUID>) -> WearLog? {
        let record = WearTracker.record(for: combination, on: .now, in: map(\.record), calendar: .current)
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

/// Saving or removing a wear entry failed (rare: the database refused). Beleg P5: never fail silently.
enum WearFailure: Identifiable {
    case wear, undo
    var id: Self { self }

    var message: String {
        switch self {
        case .wear: "Der Eintrag konnte nicht gespeichert werden. Versuch es noch einmal."
        case .undo: "Der Eintrag konnte nicht entfernt werden. Versuch es noch einmal."
        }
    }
}

extension View {
    func wearFailureAlert(_ failure: Binding<WearFailure?>) -> some View {
        alert("Das hat nicht geklappt", isPresented: Binding(get: { failure.wrappedValue != nil }, set: { if !$0 { failure.wrappedValue = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(failure.wrappedValue?.message ?? "")
        }
    }
}
