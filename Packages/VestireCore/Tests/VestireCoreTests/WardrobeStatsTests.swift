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
private func date(_ day: Int, _ hour: Int = 12, _ minute: Int = 0, month: Int = 12, year: Int = 2026) -> Date {
    berlin.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
}

private func item(_ name: String, _ category: ClothingCategory = .oberteil, _ seasons: Set<Season> = Set(Season.allCases)) -> EngineItem {
    EngineItem(name: name, category: category, seasons: seasons, colorHex: "#1F2A44")
}

/// Statistics of the last 30 days (E-02). "Today" is Monday, 14 December 2026, so day 1 is 15 November.
@Suite("WardrobeStats")
struct WardrobeStatsTests {
    let pullover = item("Pullover"), jeans = item("Jeans", .hose), boots = item("Stiefel", .schuhe), shirt = item("Hemd")
    let today = date(14, 18)

    private func stats(_ records: [WearRecord], items: [EngineItem]? = nil, on day: Date? = nil) -> WardrobeStats {
        WardrobeStats(
            records: records, activeItems: items ?? [pullover, jeans, boots, shirt], on: day ?? today, calendar: berlin
        )
    }

    private func worn(_ items: EngineItem..., on day: Date) -> WearRecord {
        WearRecord(date: day, itemIDs: Set(items.map(\.id)))
    }

    // MARK: - Period and entries

    @Test("No data: nothing is divided by zero")
    func empty() {
        let stats = stats([], items: [])
        #expect(stats.entries == 0)
        #expect(!stats.hasEnoughEntries)
        #expect(stats.sharePercent == 0)
        #expect(stats.averageWears == 0)
        #expect(stats.mostWorn == nil)
        #expect(stats.rediscovered == 0)
        #expect(stats.weeks.map(\.entries) == [0, 0, 0, 0])
    }

    @Test("Statistics start with the third entry")
    func minimum() {
        let records = [worn(pullover, jeans, on: date(12)), worn(shirt, jeans, on: date(13)), worn(boots, on: date(14))]
        #expect(!stats(Array(records.prefix(1))).hasEnoughEntries)
        #expect(!stats(Array(records.prefix(2))).hasEnoughEntries)
        #expect(stats(records).hasEnoughEntries)
    }

    @Test("30 days including today, from midnight to midnight in Europe/Berlin")
    func period() {
        let result = stats([
            worn(pullover, on: date(14, 23, 59, month: 11)),
            worn(pullover, on: date(15, 0, 0, month: 11)),
            worn(jeans, on: date(14, 23, 59)),
            // Clock was wrong: not yet.
            worn(boots, on: date(15, 0, 0)),
        ])
        #expect(result.entries == 2)
        #expect(result.firstDay == date(15, 0, month: 11))
        #expect(result.lastDay == date(14, 0))
    }

    @Test("The end of summer time doesn't move the period")
    func summerTime() {
        // Clocks go back on 25 October 2026.
        let result = stats([
            worn(pullover, on: date(10, 23, 59, month: 10)), worn(pullover, on: date(11, 0, 0, month: 10)),
        ], on: date(9, month: 11))
        #expect(result.firstDay == date(11, 0, month: 10))
        #expect(result.entries == 1)
    }

    @Test("Single items and several outfits a day are entries of their own")
    func singleItems() {
        let result = stats([worn(pullover, jeans, on: date(14, 8)), worn(shirt, jeans, on: date(14, 20)), worn(boots, on: date(14, 9))])
        #expect(result.entries == 3)
    }

    // MARK: - Weeks

    @Test("Four blocks of seven days, the last one ends today")
    func weeks() {
        let result = stats([
            worn(pullover, on: date(14, 8)), worn(pullover, on: date(8, 0, 0)), // last 7 days: 8–14 December
            worn(pullover, on: date(7, 23, 59)), // the week before
            worn(pullover, on: date(17, 0, 0, month: 11)), // first day of week 1
            worn(pullover, on: date(16, 23, 59, month: 11)), // in the 30 days, but before the four weeks
        ])
        #expect(result.weeks.map(\.entries) == [1, 0, 1, 2])
        #expect(result.weeks.map(\.number) == [1, 2, 3, 4])
        #expect(result.weeks.map(\.isCurrent) == [false, false, false, true])
        #expect(result.weeks[0].firstDay == date(17, 0, month: 11))
        #expect(result.weeks[3].firstDay == date(8, 0))
        #expect(result.entries == 5)
    }

    // MARK: - Share of the wardrobe

    @Test("Share of active items; archived ones only count as entries")
    func share() {
        let archived = item("Altes Hemd")
        let result = stats([worn(pullover, jeans, on: date(10)), worn(archived, jeans, on: date(11)), worn(archived, on: date(12))])
        #expect(result.entries == 3)
        #expect(result.wornCount == 2)
        #expect(result.activeCount == 4)
        #expect(result.sharePercent == 50)
        // Not the archived one, although it was worn just as often.
        #expect(result.mostWorn == .init(id: jeans.id, count: 2))
    }

    @Test("0 % and 100 % only when it is nothing or everything")
    func rounding() {
        let many = (0..<250).map { item("\($0)") }
        #expect(stats([worn(many[0], on: today)], items: many).sharePercent == 1)
        let allButOne = WearRecord(date: today, itemIDs: Set(many.dropFirst().map(\.id)))
        #expect(stats([allButOne], items: many).sharePercent == 99)
        #expect(stats([WearRecord(date: today, itemIDs: Set(many.map(\.id)))], items: many).sharePercent == 100)
    }

    // MARK: - Items

    @Test("Average per worn item; an item marked alone and in an outfit counts once that day")
    func average() {
        let result = stats([worn(pullover, jeans, on: date(10)), worn(jeans, on: date(10, 8)), worn(shirt, jeans, on: date(11))])
        // Pullover 1, jeans 2, shirt 1
        #expect(abs(result.averageWears - 4.0 / 3) < 0.001)
    }

    @Test("Most worn: on a tie the one worn last")
    func mostWornTie() {
        let records = [worn(pullover, on: date(10)), worn(shirt, on: date(12)), worn(pullover, on: date(9)), worn(shirt, on: date(8))]
        #expect(stats(records).mostWorn == .init(id: shirt.id, count: 2))
        #expect(stats(records.reversed()).mostWorn == .init(id: shirt.id, count: 2))
    }

    @Test("Rediscovered: worn again after 30 days or more, also right at the start of the period")
    func rediscovered() {
        let result = stats([
            worn(pullover, on: date(1, month: 11)), worn(pullover, on: date(1)), // 30 days later
            worn(jeans, on: date(2, month: 11)), worn(jeans, on: date(1)), // 29 days later
            worn(boots, on: date(1, month: 6)), worn(boots, on: date(15, month: 11)), worn(boots, on: date(16, month: 11)),
            worn(shirt, on: date(1)), // first time ever
        ])
        #expect(result.rediscovered == 2)
    }

    // MARK: - Rarely worn

    @Test("Rarely worn: fewest entries first; on a tie known items before ones without any entry, longest unworn first")
    func rarelyWorn() {
        let records = [
            worn(pullover, on: date(10)), worn(pullover, on: date(11)),
            worn(jeans, on: date(1, month: 6)), worn(boots, on: date(1, month: 3)),
        ]
        let result = stats(records)
        #expect(result.rarelyWorn.map(\.id) == [boots.id, jeans.id, shirt.id])
        #expect(result.rarelyWorn.map(\.count) == [0, 0, 0])
        #expect(result.wasWornBefore(boots.id))
        #expect(!result.wasWornBefore(shirt.id))
    }

    @Test("The most worn item is never the rarely worn one")
    func notBoth() {
        #expect(stats([worn(pullover, on: date(10))], items: [pullover]).rarelyWorn.isEmpty)
    }

    @Test("Suggests the first rarely worn item that fits the season and gives an outfit")
    func rediscovery() {
        let summerDress = item("Sommerkleid", .kleid, [.sommer]), scarf = item("Schal", .accessoire)
        let request = OutfitRequest(date: today, calendar: berlin)
        let wardrobe = [summerDress, scarf, pullover, jeans, boots, shirt]
        let records = [
            worn(summerDress, on: date(1, month: 1)), worn(scarf, on: date(2, month: 1)),
            worn(pullover, jeans, boots, on: date(10)), worn(pullover, jeans, boots, on: date(11)), worn(shirt, on: date(12)),
        ]
        // An accessory can be part of an outfit, too (#152).
        #expect(stats(records, items: wardrobe).rediscovery(in: wardrobe, request: request) == .init(id: scarf.id, count: 0))
        // But not a scarf on a warm day.
        var warm = request
        warm.weather = WeatherContext(temperatureC: 18, isRaining: false)
        let woolScarf = EngineItem(id: scarf.id, name: "Wollschal", category: .accessoire, seasons: Set(Season.allCases),
                                   colorHex: scarf.colorHex, traits: GarmentTraits(kind: .schal))
        let withWool = wardrobe.map { $0.id == scarf.id ? woolScarf : $0 }
        #expect(stats(records, items: withWool).rediscovery(in: withWool, request: warm) == .init(id: shirt.id, count: 1))
        // Without trousers there is nothing to combine.
        let tops = [pullover, shirt, boots]
        #expect(stats(records, items: tops).rediscovery(in: tops, request: request) == nil)
    }

    @Test("An item worn today needs no reunion")
    func rediscoverySkipsToday() {
        let wardrobe = [pullover, jeans, boots, shirt]
        let request = OutfitRequest(date: today, calendar: berlin)
        let before = [
            worn(pullover, jeans, boots, on: date(10)), worn(pullover, jeans, boots, on: date(11)),
            worn(pullover, jeans, on: date(12)),
        ]
        #expect(stats(before).rediscovery(in: wardrobe, request: request)?.id == shirt.id)
        let after = before + [worn(shirt, jeans, boots, on: date(14, 0, 0))]
        // Not the shirt and the boots, although they have fewer entries.
        #expect(stats(after).rediscovery(in: wardrobe, request: request)?.id == pullover.id)
    }

    /// Also reads the records back from SwiftData.
    @Test("Sample history for previews and UI tests")
    @MainActor func sampleHistory() throws {
        let container = try ModelContainer(
            for: Schema(VestireSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let samples = ClothingItem.makeSamples(now: today)
        samples.forEach(container.mainContext.insert)
        try WearTracker.wearSampleHistory(samples, now: today, calendar: berlin, in: container.mainContext)
        let records = try container.mainContext.fetch(FetchDescriptor<WearLog>()).map(\.record)
        let result = stats(records, items: samples.map(\.engineItem))
        #expect(result.entries == 14)
        #expect(result.weeks.map(\.entries) == [3, 4, 3, 4])
        #expect(result.rediscovered == 2)
        #expect(result.mostWorn?.id == samples[3].id)
        #expect(result.sharePercent == 58)
    }
}
