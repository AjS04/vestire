import Foundation
import SwiftData

/// What Kleidungsdetail shows about one item (K-07). Derived from the wear records, never stored.
public struct ItemStats: Hashable, Sendable {
    /// Whether and how the item was worn today.
    public enum Today: Hashable, Sendable {
        case notWorn
        /// Marked on Kleidungsdetail; can be undone there.
        case ownEntry(UUID)
        /// Worn as part of an outfit; undone on Heute, because the entry belongs to the whole outfit.
        case partOfOutfit
    }

    public let wearCount: Int
    /// The latest days it was worn, newest first, at most `WearTracker.recentDateLimit`.
    public let recentDates: [Date]
    public let today: Today
}

extension WearTracker {
    public static let recentDateLimit = 3

    public static func stats(
        for itemID: UUID,
        in records: [WearRecord],
        on date: Date = .now,
        calendar: Calendar = .current
    ) -> ItemStats {
        let worn = records.filter { $0.itemIDs.contains(itemID) }
        let today = worn.filter { calendar.isDate($0.date, inSameDayAs: date) }

        var recentDates: [Date] = []
        for wornDate in worn.map(\.date).sorted(by: >) where recentDates.count < recentDateLimit {
            if !recentDates.contains(where: { calendar.isDate($0, inSameDayAs: wornDate) }) { recentDates.append(wornDate) }
        }

        let status: ItemStats.Today = if today.contains(where: { $0.itemIDs.count > 1 }) {
            .partOfOutfit
        } else if let entry = today.first {
            .ownEntry(entry.id)
        } else {
            .notWorn
        }
        return ItemStats(
            wearCount: wearCounts(records, calendar: calendar)[itemID] ?? 0,
            recentDates: recentDates,
            today: status
        )
    }

    /// "Als getragen markieren" (R3): records this single item, at most once per day.
    /// - Returns: `nil` when the item was already worn that day, alone or as part of an outfit.
    @discardableResult
    public static func wearSingle(
        _ item: ClothingItem,
        on date: Date = .now,
        calendar: Calendar = .current,
        in context: ModelContext
    ) throws -> WearLog? {
        let records = try context.fetch(FetchDescriptor<WearLog>()).map(\.record)
        guard stats(for: item.id, in: records, on: date, calendar: calendar).today == .notWorn else { return nil }
        return try wear([item], on: date, calendar: calendar, in: context)
    }
}

extension WearLog {
    /// An entry from "Als getragen markieren", which is not an outfit: Heute must not show it as
    /// today's outfit. A dress on its own does count as one, like in `OutfitEngine`.
    public var isSingleItemEntry: Bool {
        guard let items = outfit?.items, items.count == 1 else { return false }
        return items[0].category != .kleid
    }
}
