import Foundation
import SwiftData
import Testing
@testable import VestireCore

private let berlin: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
    return calendar
}()

private func day(_ day: Int, _ hour: Int = 8) -> Date {
    berlin.date(from: DateComponents(year: 2026, month: 10, day: day, hour: hour))!
}

// MARK: - K-07 stats

@Suite("ItemStats (K-07)")
struct ItemStatsTests {
    let a = UUID(), b = UUID()

    private func stats(_ records: [WearRecord], on date: Date = day(20, 18)) -> ItemStats {
        WearTracker.stats(for: a, in: records, on: date, calendar: berlin)
    }

    @Test("Never worn")
    func neverWorn() {
        let stats = stats([WearRecord(date: day(20), itemIDs: [b])])
        #expect(stats == ItemStats(wearCount: 0, recentDates: [], today: .notWorn))
    }

    @Test("Count and the three latest days, newest first")
    func recentDates() {
        let records = [12, 19, 3, 15].map { WearRecord(date: day($0), itemIDs: [a, b]) }
        #expect(stats(records).wearCount == 4)
        #expect(stats(records).recentDates == [day(19), day(15), day(12)])
    }

    @Test("A day with two outfits is listed once")
    func sameDayOnce() {
        let records = [WearRecord(date: day(19, 8), itemIDs: [a, b]), WearRecord(date: day(19, 19), itemIDs: [a, UUID()])]
        #expect(stats(records).recentDates == [day(19, 19)])
        #expect(stats(records).wearCount == 2)
    }

    @Test("Today: own entry, part of an outfit, or not worn")
    func today() {
        let own = WearRecord(date: day(20), itemIDs: [a])
        let outfit = WearRecord(date: day(20, 12), itemIDs: [a, b])
        #expect(stats([own]).today == .ownEntry(own.id))
        #expect(stats([outfit]).today == .partOfOutfit)
        #expect(stats([own, outfit]).today == .partOfOutfit)
        #expect(stats([own], on: day(21)).today == .notWorn)
    }

    @Test("Marked alone and then worn in an outfit on the same day counts once")
    func noDoubleCount() {
        let own = WearRecord(date: day(20), itemIDs: [a])
        let outfit = WearRecord(date: day(20, 12), itemIDs: [a, b])
        #expect(WearTracker.wearCounts([own, outfit], calendar: berlin) == [a: 1, b: 1])
        #expect(WearTracker.wearCounts([own, WearRecord(date: day(21), itemIDs: [a, b])], calendar: berlin) == [a: 2, b: 1])
        // Undoing the outfit leaves the item's own entry.
        #expect(WearTracker.wearCounts([own], calendar: berlin) == [a: 1])
    }
}

@Suite("Single-item wear (R3)")
@MainActor
struct SingleItemWearTests {
    let context: ModelContext
    let items: [ClothingItem]

    init() throws {
        let container = try ModelContainer(
            for: Schema(VestireSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        context = ModelContext(container)
        items = ClothingItem.makeSamples(now: day(1))
        items.forEach(context.insert)
        try context.save()
    }

    private func logs() throws -> [WearLog] { try context.fetch(FetchDescriptor<WearLog>()) }

    @Test("At most one entry per item and day; undo removes it")
    func oncePerDay() throws {
        let log = try #require(try WearTracker.wearSingle(items[0], on: day(20), calendar: berlin, in: context))
        #expect(try WearTracker.wearSingle(items[0], on: day(20, 19), calendar: berlin, in: context) == nil)
        #expect(try logs().count == 1)

        try WearTracker.undo(log, in: context)
        #expect(try logs().isEmpty)
        #expect(try WearTracker.wearSingle(items[0], on: day(20), calendar: berlin, in: context) != nil)
        #expect(try WearTracker.wearSingle(items[0], on: day(21), calendar: berlin, in: context) != nil)
    }

    @Test("No extra entry when the item was worn in today's outfit")
    func alreadyInOutfit() throws {
        try WearTracker.wear([items[0], items[3]], on: day(20), calendar: berlin, in: context)
        #expect(try WearTracker.wearSingle(items[0], on: day(20, 19), calendar: berlin, in: context) == nil)
        #expect(try logs().count == 1)
    }

    @Test("Only single items other than a dress are no outfit for Heute")
    func singleItemEntry() throws {
        let shirt = try WearTracker.wear([items[0]], on: day(20), calendar: berlin, in: context)
        let dress = try WearTracker.wear([items[6]], on: day(20), calendar: berlin, in: context)
        let outfit = try WearTracker.wear([items[0], items[3]], on: day(20), calendar: berlin, in: context)
        #expect([shirt, dress, outfit].map(\.isSingleItemEntry) == [true, false, false])
    }
}

// MARK: - R4 matching outfits

@Suite("OutfitEngine · suggestions(containing:)")
struct MatchingOutfitsTests {
    private let allYear = Set(Season.allCases)

    private func item(_ name: String, _ category: ClothingCategory, seasons: Set<Season>? = nil, kind: ClothingKind? = nil) -> EngineItem {
        EngineItem(name: name, category: category, seasons: seasons ?? allYear, colorHex: "#808080", traits: GarmentTraits(kind: kind))
    }

    private func request(_ weather: WeatherContext? = nil, recentlyWorn: Set<UUID> = []) -> OutfitRequest {
        OutfitRequest(date: day(15), weather: weather, recentlyWorn: recentlyWorn, calendar: berlin)
    }

    private func count(_ item: EngineItem, in wardrobe: [EngineItem], _ request: OutfitRequest) -> Int {
        let found = OutfitEngine.suggestions(containing: item.id, from: wardrobe, request: request)
        #expect(found.allSatisfy { $0.items.contains(item) })
        #expect(Set(found.map(\.id)).count == found.count, "Outfits must be distinct")
        return found.count
    }

    @Test("Counts every outfit with the item")
    func counts() {
        let tops = [item("Hemd", .oberteil), item("Pulli", .oberteil)]
        let bottoms = [item("Jeans", .hose), item("Chino", .hose), item("Rock", .rock)]
        let dress = item("Kleid", .kleid)
        let shoes = [item("Sneaker", .schuhe), item("Stiefel", .schuhe)]
        let wardrobe = tops + bottoms + [dress] + shoes
        #expect(count(tops[0], in: wardrobe, request()) == 3)
        #expect(count(bottoms[0], in: wardrobe, request()) == 2)
        #expect(count(dress, in: wardrobe, request()) == 1)
        // Also the pair the engine would not pick itself: 2 tops × 3 bottoms + 1 dress.
        #expect(shoes.map { count($0, in: wardrobe, request()) } == [7, 7])
    }

    @Test("A jacket and a scarf only in the weather for them, a bag always (#152)")
    func jacketAndAccessory() {
        let jacket = item("Jacke", .jacke)
        let scarf = item("Schal", .accessoire, kind: .schal), bag = item("Tasche", .accessoire, kind: .tasche)
        let wardrobe = [item("Hemd", .oberteil), item("Jeans", .hose), jacket, scarf, bag]
        let cold = request(WeatherContext(temperatureC: 5, isRaining: false)), warm = request(WeatherContext(temperatureC: 20, isRaining: false))
        #expect([jacket, scarf, bag].map { count($0, in: wardrobe, cold) } == [1, 1, 1])
        #expect([jacket, scarf, bag].map { count($0, in: wardrobe, warm) } == [0, 0, 1])
    }

    @Test("Without an outfit, one sentence says why")
    func noOutfitHint() {
        let cold = request(WeatherContext(temperatureC: 5, isRaining: false)), warm = request(WeatherContext(temperatureC: 25, isRaining: false))
        func hint(_ item: EngineItem, _ request: OutfitRequest) -> String { OutfitEngine.noOutfitHint(for: item, request: request) }
        let missing = "Dafür fehlen noch passende Teile in deinem Kleiderschrank."
        #expect(hint(item("Jacke", .jacke), warm) == "Jacken schlägt Vestire bei Kälte oder Regen vor.")
        #expect(hint(item("Mütze", .accessoire, kind: .muetze), warm) == "Schals, Mützen und Handschuhe schlägt Vestire bei Kälte vor.")
        #expect(hint(item("Hut", .accessoire, kind: .hut), cold) == "Sonnenbrillen und Hüte schlägt Vestire bei Wärme ohne Regen vor.")
        #expect(hint(item("Etwas", .accessoire, seasons: [.sommer]), cold)
            == "Vestire schlägt es in den Jahreszeiten vor, für die du es markiert hast.")
        // It would suit today, so other pieces are missing.
        for piece in [item("Jacke", .jacke), item("Mütze", .accessoire, kind: .muetze), item("Tasche", .accessoire, kind: .tasche), item("Hemd", .oberteil)] {
            #expect(hint(piece, cold) == missing)
        }
    }

    @Test("An item out of season is matched with all items and gets no season reason")
    func outOfSeason() throws {
        let summerTop = item("Top", .oberteil, seasons: [.sommer])
        let wardrobe = [summerTop, item("Pulli", .oberteil), item("Jeans", .hose)]
        let outfit = try #require(OutfitEngine.suggestions(containing: summerTop.id, from: wardrobe, request: request()).first)
        #expect(!outfit.reasons.contains("Passt zum Herbst"))
    }

    @Test("Nothing for an unknown item or a wardrobe that is too small")
    func nothing() {
        let top = item("Hemd", .oberteil), trousers = item("Jeans", .hose)
        #expect(count(top, in: [top, trousers], request()) == 0)
        #expect(OutfitEngine.suggestions(containing: UUID(), from: [top, trousers, item("Rock", .rock)], request: request()).isEmpty)
    }

    @Test("Same scores as the normal ranking")
    func sameScores() {
        let wardrobe = ClothingItem.makeSamples(now: day(1)).map(\.engineItem)
        let request = request(WeatherContext(temperatureC: 9, isRaining: true), recentlyWorn: [wardrobe[3].id])
        let normal = Dictionary(uniqueKeysWithValues: OutfitEngine.suggestions(from: wardrobe, request: request, limit: 100)
            .map { ($0.id, $0.score) })
        for item in wardrobe {
            for outfit in OutfitEngine.suggestions(containing: item.id, from: wardrobe, request: request) {
                #expect(outfit.score == OutfitEngine.score(outfit.clothes, request: request))
                if let score = normal[outfit.id] { #expect(outfit.score == score) }
            }
        }
    }
}

// MARK: - K-09 archive

@Suite("Archive (K-09)")
@MainActor
struct ArchiveTests {
    private func container() throws -> ModelContainer {
        try ModelContainer(for: Schema(VestireSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    }

    private func active(_ context: ModelContext) throws -> [ClothingItem] {
        try context.fetch(FetchDescriptor(predicate: ClothingItem.activeFilter))
    }

    @Test("Archiving hides the item and keeps its wear history; restoring brings it back")
    func archiveAndRestore() throws {
        let container = try container()
        let context = container.mainContext
        let items = ClothingItem.makeSamples(now: day(1))
        items.forEach(context.insert)
        try WearTracker.wear([items[0], items[3]], on: day(19), calendar: berlin, in: context)

        items[0].archive(on: day(20))
        try context.save()
        #expect(items[0].archivedAt == day(20))
        #expect(try active(context).count == 11)
        #expect(try context.fetch(FetchDescriptor(predicate: ClothingItem.archivedFilter)).map(\.id) == [items[0].id])
        let records = try context.fetch(FetchDescriptor<WearLog>()).map(\.record)
        #expect(WearTracker.wearCounts(records, calendar: berlin)[items[0].id] == 1)

        items[0].restore()
        try context.save()
        #expect(items[0].archivedAt == nil)
        #expect(try active(context).count == 12)
    }

    /// Q-03 "nur archivierte Teile".
    @Test("Only archived items: no suggestion, and the starter checklist begins at zero")
    func onlyArchived() throws {
        let container = try container()
        let context = container.mainContext
        let items = ClothingItem.makeSamples(now: day(1))
        items.forEach(context.insert)
        try context.save()
        let request = OutfitRequest(date: day(20), calendar: berlin)
        #expect(OutfitEngine.suggest(from: try active(context).map(\.engineItem), request: request) != nil)

        items.forEach { $0.archive(on: day(20)) }
        try context.save()
        let wardrobe = try active(context)
        #expect(wardrobe.isEmpty)
        #expect(OutfitEngine.suggest(from: wardrobe.map(\.engineItem), request: request) == nil)
        #expect(StarterChecklist(categories: wardrobe.map(\.category)).doneCount == 0)
    }
}
