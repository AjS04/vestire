import Foundation

/// Statistics of the last 30 days for Flow-20 (E-02). Derived from the wear records, never stored.
///
/// Rules:
/// - The period is 30 calendar days including today; days start at midnight in `calendar`'s time zone.
/// - Every record is one entry: outfits, single items (R3), and ones with items that were archived since.
/// - Everything about items (share, average, most and rarely worn, rediscovered) only looks at active items.
public struct WardrobeStats: Hashable, Sendable {
    public struct ItemWear: Hashable, Sendable {
        public let id: UUID
        /// Days worn in the period, counted like `WearTracker.wearCounts`.
        public let count: Int
    }

    /// Seven days. The last week ends today, so the bars are comparable on every day of the week.
    public struct Week: Hashable, Sendable, Identifiable {
        /// 1 is the oldest.
        public let number: Int
        public let firstDay: Date
        public let entries: Int
        public let isCurrent: Bool
        public var id: Int { number }
    }

    public static let days = 30
    public static let weekCount = 4
    /// Below this number there is nothing to evaluate yet (E-03).
    public static let minimumEntries = 3
    /// An item counts as rediscovered when it was not worn for this many days.
    public static let rediscoveryDays = 30

    /// Start of the first day.
    public let firstDay: Date
    /// Start of today.
    public let lastDay: Date
    public let entries: Int
    public let weeks: [Week]
    public let activeCount: Int
    /// Active items worn at least once.
    public let wornCount: Int
    /// Per worn item; 0 while there is none.
    public let averageWears: Double
    /// Items worn again after `rediscoveryDays` or more.
    public let rediscovered: Int
    public let mostWorn: ItemWear?
    /// Fewest entries first, without `mostWorn`. On a tie, items that were worn at some time come before
    /// items without any entry, and the longest unworn first.
    public let rarelyWorn: [ItemWear]
    private let lastWorn: [UUID: Date]

    public init(records: [WearRecord], activeItems: [EngineItem], on date: Date = .now, calendar: Calendar = .current) {
        func day(_ offset: Int, from start: Date) -> Date {
            calendar.date(byAdding: .day, value: offset, to: start) ?? start
        }
        let today = calendar.startOfDay(for: date)
        let tomorrow = day(1, from: today)
        let start = day(1 - Self.days, from: today)
        let past = records.filter { $0.date < tomorrow }
        let period = past.filter { $0.date >= start }

        firstDay = start
        lastDay = today
        entries = period.count
        weeks = (1...Self.weekCount).map { number in
            let first = day(1 - 7 * (Self.weekCount - number + 1), from: today)
            let end = day(7, from: first)
            return Week(
                number: number, firstDay: first,
                entries: period.count { $0.date >= first && $0.date < end }, isCurrent: number == Self.weekCount
            )
        }

        let counts = WearTracker.wearCounts(period, calendar: calendar)
        let lastWorn = WearTracker.lastWorn(past)
        let worn = activeItems.filter { counts[$0.id] != nil }
        activeCount = activeItems.count
        wornCount = worn.count
        averageWears = worn.isEmpty ? 0 : Double(worn.compactMap { counts[$0.id] }.reduce(0, +)) / Double(worn.count)
        self.lastWorn = lastWorn

        func lastDate(_ item: EngineItem) -> Date { lastWorn[item.id] ?? .distantFuture }
        /// Same order on every launch, whatever order the items come in.
        func isFirst(_ a: EngineItem, _ b: EngineItem) -> Bool { (a.name, a.id.uuidString) < (b.name, b.id.uuidString) }

        let most = worn.min { a, b in
            let (countA, countB) = (counts[a.id] ?? 0, counts[b.id] ?? 0)
            if countA != countB { return countA > countB }
            return lastDate(a) != lastDate(b) ? lastDate(a) > lastDate(b) : isFirst(a, b)
        }
        mostWorn = most.map { ItemWear(id: $0.id, count: counts[$0.id] ?? 0) }
        rarelyWorn = activeItems
            .filter { $0.id != most?.id }
            .sorted { a, b in
                let (countA, countB) = (counts[a.id] ?? 0, counts[b.id] ?? 0)
                if countA != countB { return countA < countB }
                return lastDate(a) != lastDate(b) ? lastDate(a) < lastDate(b) : isFirst(a, b)
            }
            .map { ItemWear(id: $0.id, count: counts[$0.id] ?? 0) }

        var wornDays: [UUID: Set<Date>] = [:]
        for record in past {
            for id in record.itemIDs { wornDays[id, default: []].insert(calendar.startOfDay(for: record.date)) }
        }
        rediscovered = activeItems.count { item in
            let days = (wornDays[item.id] ?? []).sorted()
            return zip(days, days.dropFirst()).contains { previous, next in
                next >= start && (calendar.dateComponents([.day], from: previous, to: next).day ?? 0) >= Self.rediscoveryDays
            }
        }
    }

    public var hasEnoughEntries: Bool { entries >= Self.minimumEntries }

    /// 0 and 100 only when it is really nothing or everything.
    public var sharePercent: Int {
        guard activeCount > 0, wornCount > 0 else { return 0 }
        guard wornCount < activeCount else { return 100 }
        return min(99, max(1, Int((Double(wornCount) / Double(activeCount) * 100).rounded())))
    }

    /// Whether there is any entry with this item, also before the period.
    public func wasWornBefore(_ id: UUID) -> Bool { lastWorn[id] != nil }

    /// The item for "Lust auf ein Wiedersehen?": the first rarely worn one that fits the season and that
    /// the engine can build an outfit with. So no scarf, no summer dress in winter, and no jacket on a warm day.
    /// Nothing that was already worn today either: its only outfit may be the one just worn.
    public func rediscovery(in wardrobe: [EngineItem], request: OutfitRequest) -> ItemWear? {
        rarelyWorn.first { wear in
            if let last = lastWorn[wear.id], last >= lastDay { return false }
            guard let item = wardrobe.first(where: { $0.id == wear.id }), item.seasons.contains(request.season) else { return false }
            return !OutfitEngine.suggestions(containing: item.id, from: wardrobe, request: request).isEmpty
        }
    }
}
