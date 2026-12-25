import Foundation
import SwiftData

/// Value snapshot of a `WearLog`: when it was worn and which items were in the outfit.
public struct WearRecord: Hashable, Sendable {
    public let id: UUID
    public let date: Date
    /// Everything that was worn. This is what counts for "3× getragen" and the statistics.
    public let itemIDs: Set<UUID>
    /// What makes it the same outfit as another one: the items without the accessory (#152).
    public let combination: Set<UUID>

    /// - Parameter combination: `nil` if there is no accessory among the items.
    public init(id: UUID = UUID(), date: Date, itemIDs: Set<UUID>, combination: Set<UUID>? = nil) {
        self.id = id
        self.date = date
        self.itemIDs = itemIDs
        self.combination = combination ?? itemIDs
    }
}

/// Wear tracking (H-03). There is no stored wear count: counts and last-worn dates are derived
/// from the wear logs, so deleting a log ("Rückgängig") restores every count exactly.
///
/// Rules:
/// - At most one log per outfit (= its clothes, whatever the accessory) per calendar day.
/// - A different outfit on the same day gets its own log.
/// - Days are compared with the injected `Calendar` (its time zone decides where midnight is).
public enum WearTracker {

    // MARK: - Pure logic

    /// Today's log for this combination, if one exists.
    public static func record(
        for combination: Set<UUID>,
        on date: Date,
        in records: [WearRecord],
        calendar: Calendar
    ) -> WearRecord? {
        records.first { $0.combination == combination && calendar.isDate($0.date, inSameDayAs: date) }
    }

    /// Whether exactly this combination was worn on an earlier day ("bewährt" vs. "frisch" on Outfitdetail).
    public static func wasWorn(
        _ combination: Set<UUID>,
        before date: Date,
        in records: [WearRecord],
        calendar: Calendar
    ) -> Bool {
        let startOfDay = calendar.startOfDay(for: date)
        return records.contains { $0.combination == combination && $0.date < startOfDay }
    }

    /// The most recent log on the given day — the outfit Heute shows as "Angezogen".
    public static func latestRecord(on date: Date, in records: [WearRecord], calendar: Calendar) -> WearRecord? {
        records
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .max { $0.date < $1.date }
    }

    /// How often each item was worn (items never worn are absent, i.e. 0).
    /// An item marked on its own ("Als getragen markieren") and then worn in an outfit on the same
    /// day counts once. The entry itself stays, so undoing the outfit is still exact.
    public static func wearCounts(_ records: [WearRecord], calendar: Calendar = .current) -> [UUID: Int] {
        struct Wear: Hashable { let item: UUID, day: Date }
        var counts: [UUID: Int] = [:]
        var wornInOutfit: Set<Wear> = []
        for record in records where record.itemIDs.count > 1 {
            let day = calendar.startOfDay(for: record.date)
            for id in record.itemIDs {
                counts[id, default: 0] += 1
                wornInOutfit.insert(Wear(item: id, day: day))
            }
        }
        for record in records where record.itemIDs.count == 1 {
            let day = calendar.startOfDay(for: record.date)
            for id in record.itemIDs where !wornInOutfit.contains(Wear(item: id, day: day)) {
                counts[id, default: 0] += 1
            }
        }
        return counts
    }

    /// The last day each item was worn.
    public static func lastWorn(_ records: [WearRecord]) -> [UUID: Date] {
        var result: [UUID: Date] = [:]
        for record in records {
            for id in record.itemIDs where result[id].map({ record.date > $0 }) ?? true {
                result[id] = record.date
            }
        }
        return result
    }

    /// Items worn in the `days` calendar days before `date`, for `OutfitRequest.recentlyWorn`.
    /// Logs from `date`'s own day are left out on purpose: after "Anziehen" today's suggestion
    /// must stay the same, and after undo it must be exactly what it was before.
    public static func recentlyWorn(
        before date: Date,
        days: Int,
        in records: [WearRecord],
        calendar: Calendar
    ) -> Set<UUID> {
        Set(recent(records, before: date, days: days, calendar: calendar).flatMap(\.itemIDs))
    }

    /// The combinations worn in the `days` calendar days before `date`, for `OutfitRequest.recentOutfits`.
    /// Leaves out `date`'s own day, like `recentlyWorn`.
    public static func recentOutfits(
        before date: Date,
        days: Int,
        in records: [WearRecord],
        calendar: Calendar
    ) -> Set<Set<UUID>> {
        Set(recent(records, before: date, days: days, calendar: calendar).map(\.combination))
    }

    private static func recent(_ records: [WearRecord], before date: Date, days: Int, calendar: Calendar) -> [WearRecord] {
        let startOfToday = calendar.startOfDay(for: date)
        guard let cutoff = calendar.date(byAdding: .day, value: -days, to: startOfToday) else { return [] }
        return records.filter { $0.date >= cutoff && $0.date < startOfToday }
    }

    // MARK: - SwiftData

    /// Records the items as worn on `date`. Reuses an existing `Outfit` with exactly the same items,
    /// and returns the existing log if these clothes were already worn together that day (double tap).
    @discardableResult
    public static func wear(
        _ items: [ClothingItem],
        reasons: [String] = [],
        on date: Date = .now,
        calendar: Calendar = .current,
        in context: ModelContext
    ) throws -> WearLog {
        let itemIDs = Set(items.map(\.id))
        let logs = try context.fetch(FetchDescriptor<WearLog>())
        if let existing = logs.first(where: {
            calendar.isDate($0.date, inSameDayAs: date) && $0.outfit?.items.combination == items.combination
        }) {
            return existing
        }

        let stored = try context.fetch(FetchDescriptor<Outfit>()).first { Set($0.items.map(\.id)) == itemIDs }
        let outfit = stored ?? {
            let new = Outfit(items: items, reasons: reasons, createdAt: date)
            context.insert(new)
            return new
        }()

        let log = WearLog(date: date, outfit: outfit)
        context.insert(log)
        try save(context) {
            // On macOS 26 (CI) a rollback removes the new outfit and entry, but not the links to them:
            // the items would keep the new outfit, and a stored outfit the new entry.
            log.outfit = nil
            if stored == nil { outfit.items = [] }
        }
        return log
    }

    /// Deletes the log. The `Outfit` stays (it may be a favourite or have other logs).
    public static func undo(_ log: WearLog, in context: ModelContext) throws {
        context.delete(log)
        try save(context)
    }

    /// If saving fails, nothing of the change stays behind for the next save.
    /// - Parameter unlink: takes new objects out of the stored ones before the rollback.
    private static func save(_ context: ModelContext, unlink: () -> Void = {}) throws {
        do {
            try context.save()
        } catch {
            unlink()
            context.rollback()
            throw error
        }
    }
}

extension WearLog {
    /// Value copy for `WearTracker`.
    public var record: WearRecord {
        let items = outfit?.items ?? []
        return WearRecord(id: id, date: date, itemIDs: Set(items.map(\.id)), combination: items.combination)
    }
}
