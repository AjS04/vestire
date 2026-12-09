import Foundation
import SwiftData
import Testing
@testable import VestireCore

private let berlin: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
    return calendar
}()

/// A date in Europe/Berlin local time.
private func date(_ day: Int, _ hour: Int, _ minute: Int = 0, month: Int = 12) -> Date {
    berlin.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour, minute: minute))!
}

@Suite("WearTracker · pure logic")
struct WearTrackerLogicTests {
    let a = UUID(), b = UUID(), c = UUID()

    @Test("Finds today's record only for the same item set")
    func recordForItemSet() {
        let records = [WearRecord(date: date(9, 8), itemIDs: [a, b])]
        #expect(WearTracker.record(for: [b, a], on: date(9, 20), in: records, calendar: berlin) != nil)
        #expect(WearTracker.record(for: [a, b, c], on: date(9, 20), in: records, calendar: berlin) == nil)
        #expect(WearTracker.record(for: [a, b], on: date(10, 8), in: records, calendar: berlin) == nil)
    }

    @Test("Day boundary is midnight in Europe/Berlin, not UTC")
    func berlinMidnight() {
        // 23:30 Berlin on 9 Dec is 22:30 UTC on 9 Dec; 00:30 Berlin on 10 Dec is 23:30 UTC on 9 Dec.
        let lateEvening = WearRecord(date: date(9, 23, 30), itemIDs: [a])
        #expect(WearTracker.record(for: [a], on: date(10, 0, 30), in: [lateEvening], calendar: berlin) == nil)
        #expect(WearTracker.record(for: [a], on: date(9, 0, 0), in: [lateEvening], calendar: berlin) != nil)

        var utc = Calendar(identifier: .gregorian)
        utc.timeZone = TimeZone(identifier: "UTC")!
        #expect(WearTracker.record(for: [a], on: date(10, 0, 30), in: [lateEvening], calendar: utc) != nil)
    }

    @Test("Latest record of the day wins")
    func latestRecord() {
        let morning = WearRecord(date: date(9, 8), itemIDs: [a])
        let evening = WearRecord(date: date(9, 19), itemIDs: [b])
        let tomorrow = WearRecord(date: date(10, 7), itemIDs: [c])
        let latest = WearTracker.latestRecord(on: date(9, 21), in: [evening, morning, tomorrow], calendar: berlin)
        #expect(latest == evening)
        #expect(WearTracker.latestRecord(on: date(11, 9), in: [morning], calendar: berlin) == nil)
    }

    @Test("Wear counts and last-worn dates are derived from records")
    func countsAndLastWorn() {
        let records = [
            WearRecord(date: date(7, 8), itemIDs: [a, b]),
            WearRecord(date: date(9, 8), itemIDs: [a, c]),
        ]
        #expect(WearTracker.wearCounts(records) == [a: 2, b: 1, c: 1])
        #expect(WearTracker.lastWorn(records) == [a: date(9, 8), b: date(7, 8), c: date(9, 8)])
        #expect(WearTracker.wearCounts([]).isEmpty)
    }

    @Test("Recently worn covers the previous days and leaves out today")
    func recentlyWornExcludesToday() {
        let records = [
            WearRecord(date: date(5, 12), itemIDs: [c]),   // 4 days ago → too old
            WearRecord(date: date(6, 0, 10), itemIDs: [b]), // 3 days ago → included
            WearRecord(date: date(9, 7), itemIDs: [a]),    // today → excluded
        ]
        let recent = WearTracker.recentlyWorn(before: date(9, 18), days: 3, in: records, calendar: berlin)
        #expect(recent == [b])
    }

    @Test("Wearing today does not change today's suggestion")
    func suggestionStaysAfterWearing() {
        let wardrobe = ClothingItem.makeSamples(now: date(1, 12)).map(\.engineItem)
        let now = date(9, 8)
        let before = OutfitEngine.suggest(
            from: wardrobe,
            request: OutfitRequest(date: now, recentlyWorn: [], calendar: berlin)
        )
        let worn = WearRecord(date: now, itemIDs: Set(before!.items.map(\.id)))
        let recent = WearTracker.recentlyWorn(before: now.addingTimeInterval(60), days: 3, in: [worn], calendar: berlin)
        let after = OutfitEngine.suggest(
            from: wardrobe,
            request: OutfitRequest(date: now, recentlyWorn: recent, calendar: berlin)
        )
        #expect(after?.id == before?.id)

        // Next day the worn items count as recent and are penalised.
        let tomorrow = date(10, 8)
        let tomorrowRecent = WearTracker.recentlyWorn(before: tomorrow, days: 3, in: [worn], calendar: berlin)
        #expect(tomorrowRecent == worn.itemIDs)
    }

    @Test("Explain describes a fixed outfit without reordering it")
    func explainFixedOutfit() {
        let wardrobe = ClothingItem.makeSamples(now: date(1, 12)).map(\.engineItem)
        let items = Array(wardrobe.prefix(2))
        let request = OutfitRequest(date: date(9, 8), weather: WeatherContext(temperatureC: 9, isRaining: true), calendar: berlin)
        let explained = OutfitEngine.explain(items, request: request)
        #expect(explained.items == items)
        #expect(explained.reasons.contains("9 °C"))
        #expect(explained.sentence.hasPrefix("Für 9 °C und Regen"))
    }
}

@Suite("WearTracker · SwiftData")
@MainActor
struct WearTrackerStoreTests {
    let context: ModelContext
    let items: [ClothingItem]

    init() throws {
        let schema = Schema(VestireSchema.models)
        let container = try ModelContainer(for: schema, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        context = ModelContext(container)
        items = ClothingItem.makeSamples(now: date(1, 12))
        items.forEach(context.insert)
        try context.save()
    }

    private func records() throws -> [WearRecord] {
        try context.fetch(FetchDescriptor<WearLog>()).map(\.record)
    }

    private func counts() throws -> [UUID: Int] {
        WearTracker.wearCounts(try records())
    }

    @Test("Wearing adds one to each item's count and saves the date")
    func wearIncrementsCounts() throws {
        let outfit = [items[0], items[3], items[9]]
        let log = try WearTracker.wear(outfit, reasons: ["9 °C"], on: date(9, 8), calendar: berlin, in: context)
        #expect(log.date == date(9, 8))
        #expect(log.outfit?.reasons == ["9 °C"])
        #expect(try counts() == [items[0].id: 1, items[3].id: 1, items[9].id: 1])
    }

    @Test("Double tap on the same day gives one entry")
    func doubleTapSameDay() throws {
        let outfit = [items[0], items[3]]
        let first = try WearTracker.wear(outfit, on: date(9, 8), calendar: berlin, in: context)
        let second = try WearTracker.wear(outfit.reversed(), on: date(9, 8, 1), calendar: berlin, in: context)
        #expect(first.id == second.id)
        #expect(try context.fetchCount(FetchDescriptor<WearLog>()) == 1)
        #expect(try counts()[items[0].id] == 1)
    }

    @Test("Undo restores every count exactly")
    func undoRestoresCounts() throws {
        try WearTracker.wear([items[0], items[3]], on: date(7, 8), calendar: berlin, in: context)
        let before = try counts()

        let log = try WearTracker.wear([items[0], items[4], items[9]], on: date(9, 8), calendar: berlin, in: context)
        #expect(try counts() != before)

        try WearTracker.undo(log, in: context)
        #expect(try counts() == before)
        #expect(WearTracker.lastWorn(try records())[items[0].id] == date(7, 8))
    }

    @Test("Next day creates a new entry and reuses the outfit")
    func nextDayNewEntry() throws {
        let outfit = [items[0], items[3]]
        let monday = try WearTracker.wear(outfit, on: date(9, 23, 59), calendar: berlin, in: context)
        let tuesday = try WearTracker.wear(outfit, on: date(10, 0, 1), calendar: berlin, in: context)
        #expect(monday.id != tuesday.id)
        #expect(monday.outfit?.id == tuesday.outfit?.id)
        #expect(try context.fetchCount(FetchDescriptor<Outfit>()) == 1)
        #expect(try counts()[items[0].id] == 2)
    }

    @Test("A different outfit on the same day is allowed")
    func differentOutfitSameDay() throws {
        try WearTracker.wear([items[0], items[3]], on: date(9, 8), calendar: berlin, in: context)
        try WearTracker.wear([items[1], items[4]], on: date(9, 18), calendar: berlin, in: context)
        #expect(try context.fetchCount(FetchDescriptor<WearLog>()) == 2)
        #expect(try context.fetchCount(FetchDescriptor<Outfit>()) == 2)
    }

    @Test("Wear → undo → wear again on the same day works")
    func wearUndoWear() throws {
        let outfit = [items[0], items[3]]
        let log = try WearTracker.wear(outfit, on: date(9, 8), calendar: berlin, in: context)
        try WearTracker.undo(log, in: context)
        #expect(try counts().isEmpty)
        try WearTracker.wear(outfit, on: date(9, 8, 5), calendar: berlin, in: context)
        #expect(try counts() == [items[0].id: 1, items[3].id: 1])
        #expect(try context.fetchCount(FetchDescriptor<Outfit>()) == 1)
    }
}
