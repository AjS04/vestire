import Foundation
import Testing
@testable import VestireCore

private let berlin: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
    return calendar
}()

private func day(_ day: Int, _ hour: Int = 8, _ minute: Int = 0) -> Date {
    berlin.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
}

private func item(
    _ name: String, _ category: ClothingCategory, _ hex: String = "#8A8C90", _ seasons: Set<Season> = Set(Season.allCases)
) -> EngineItem {
    EngineItem(name: name, category: category, seasons: seasons, colorHex: hex)
}

private func ids(_ items: [EngineItem]) -> Set<UUID> { Set(items.map(\.id)) }

private let cold = WeatherContext(temperatureC: 3, isRaining: false)
private let mild = WeatherContext(temperatureC: 18, isRaining: false)

// MARK: - H-02

@Suite("Andere Outfits (H-02)")
struct AlternativesTests {
    private func request(_ weather: WeatherContext? = mild, palette: Set<ColorFamily> = []) -> OutfitRequest {
        OutfitRequest(date: day(14), weather: weather, palette: palette, calendar: berlin)
    }

    private func alternatives(_ wardrobe: [EngineItem], _ request: OutfitRequest) -> [OutfitSuggestion] {
        let current = OutfitEngine.suggest(from: wardrobe, request: request)
        return OutfitEngine.alternatives(to: ids(current?.items ?? []), from: wardrobe, request: request)
    }

    @Test("Same order and scores as the ranking, without the current outfit")
    func followsRanking() {
        let wardrobe = ["A", "B", "C", "D", "E"].map { item($0, .oberteil) } + [item("Jeans", .hose), item("Schuhe", .schuhe)]
        let ranked = OutfitEngine.suggestions(from: wardrobe, request: request(), limit: 4)
        #expect(alternatives(wardrobe, request()) == Array(ranked.dropFirst()))
    }

    @Test("The outfit the engine prefers comes back after another one was chosen")
    func originalReturns() {
        let wardrobe = ["A", "B", "C"].map { item($0, .oberteil) } + [item("Jeans", .hose)]
        let ranked = OutfitEngine.suggestions(from: wardrobe, request: request(), limit: 3)
        let others = OutfitEngine.alternatives(to: ids(ranked[2].items), from: wardrobe, request: request())
        #expect(others.map(\.id) == ranked.prefix(2).map(\.id))
    }

    @Test("The sample wardrobe has two alternatives in every season, with and without jacket weather",
          arguments: [3, 7, 10, 12], [cold, mild])
    func samples(month: Int, weather: WeatherContext) {
        let date = berlin.date(from: DateComponents(year: 2026, month: month, day: 14, hour: 8))!
        let request = OutfitRequest(date: date, weather: weather, calendar: berlin)
        let wardrobe = ClothingItem.makeSamples().map(\.engineItem)
        let current = OutfitEngine.suggest(from: wardrobe, request: request)!
        let others = OutfitEngine.alternatives(to: ids(current.items), from: wardrobe, request: request)
        #expect(others.count >= 2)
        #expect(Set(others.map { ids($0.items) } + [ids(current.items)]).count == others.count + 1)
    }

    @Test("Other shoes that suit the weather come before items that are too light for it")
    func fillsUpInOrder() {
        let wardrobe = [
            item("Pullover", .oberteil), item("Jeans", .hose), item("Sneaker", .schuhe), item("Stiefel", .schuhe),
            item("Leinenhemd", .oberteil, "#F5F2EA", [.sommer]),
        ]
        let others = alternatives(wardrobe, request(cold))
        #expect(others.count == 2)
        #expect(others[0].items.first?.name == "Pullover")
        #expect(others[1].items.first?.name == "Leinenhemd")
        #expect(!others[1].reasons.contains("Passt zum Winter"))
    }

    @Test("Enough outfits for the weather: nothing too light is added")
    func noFillUp() {
        let wardrobe = ["A", "B", "C"].map { item($0, .oberteil) }
            + [item("Jeans", .hose), item("Leinenhemd", .oberteil, "#F5F2EA", [.sommer])]
        #expect(alternatives(wardrobe, request(cold)).allSatisfy { !$0.items.contains { $0.name == "Leinenhemd" } })
    }

    @Test("A small wardrobe gives what there is")
    func few() {
        let single = [item("Pullover", .oberteil), item("Jeans", .hose), item("Sneaker", .schuhe)]
        #expect(alternatives(single, request()).isEmpty)
        #expect(alternatives(single + [item("Stiefel", .schuhe)], request()).count == 1)
        #expect(alternatives(Array(single.prefix(2)), request()).isEmpty)
    }

    @Test("Titles name the main piece and what is new, and differ from each other")
    func titles() {
        let pullover = item("Pullover", .oberteil), jeans = item("Jeans", .hose), chino = item("Chino", .hose)
        let sneaker = item("Sneaker", .schuhe), boots = item("Stiefel", .schuhe), dress = item("Kleid", .kleid)
        let titles = OutfitEngine.alternativeTitles(
            for: [[pullover, jeans, boots], [pullover, chino, sneaker], [dress, boots], [dress]],
            comparedTo: ids([pullover, jeans, sneaker])
        )
        #expect(Array(titles.prefix(2)) == ["Pullover und Stiefel", "Pullover und Chino"])
        #expect(titles[2] == "Kleid und Stiefel")
        #expect(titles[3] == "Kleid")
        // The new piece is the same for both, so the second one names another piece.
        #expect(OutfitEngine.alternativeTitles(
            for: [[pullover, chino, sneaker], [pullover, chino, boots]], comparedTo: ids([pullover, jeans, sneaker])
        ) == ["Pullover und Chino", "Pullover und Stiefel"])
    }

    @Test("Short reason: the most specific one that applies")
    func shortReason() {
        let blue = item("Pullover", .oberteil, "#1F2A44"), green = item("Hose", .hose, "#9CAF88")
        let coat = item("Mantel", .jacke, "#6B4E3D"), summer = item("Hemd", .oberteil, "#F5F2EA", [.sommer])
        let rain = WeatherContext(temperatureC: 9, isRaining: true)
        let later = WeatherContext(temperatureC: 9, isRaining: false, rainStartsAt: day(14, 15))
        func reason(_ items: [EngineItem], _ request: OutfitRequest, _ unworn: UnwornItem? = nil) -> String {
            OutfitEngine.shortReason(for: items, request: request, unworn: unworn)
        }
        #expect(reason([summer, green], request()) == "Nicht alles für den Winter markiert")
        #expect(reason([blue, green], request(palette: [.blau]), UnwornItem(item: blue, days: 12)) == "Pullover seit 12 Tagen nicht getragen")
        #expect(reason([blue, green], request(palette: [.blau])) == "In deinen Farben")
        #expect(reason([blue, green, coat], request(rain)) == "Mit Jacke bei Regen")
        #expect(reason([blue, green, coat], request(later)) == "Mit Jacke bei Regen")
        #expect(reason([blue, green, coat], request(cold)) == "Mit Jacke gegen die Kälte")
        #expect(reason([blue, coat], request()) == "Ruhige Farben")
        #expect(reason([blue, green], request()) == "Passt zum Winter")
    }

    @Test("Fits the weather only with a jacket when one is needed")
    func suitsWeather() {
        let top = item("Pullover", .oberteil), coat = item("Mantel", .jacke)
        #expect(OutfitEngine.suitsWeather([top], request: request(nil)) == nil)
        #expect(OutfitEngine.suitsWeather([top], request: request(mild)) == true)
        #expect(OutfitEngine.suitsWeather([top], request: request(cold)) == false)
        #expect(OutfitEngine.suitsWeather([top, coat], request: request(cold)) == true)
    }
}

// MARK: - Options on the screen

@Suite("Andere Outfits: options (H-02)")
struct OutfitOptionsTests {
    let pullover = item("Pullover", .oberteil), shirt = item("Hemd", .oberteil)
    let jeans = item("Jeans", .hose), sneaker = item("Sneaker", .schuhe)
    private let request = OutfitRequest(date: day(20), weather: mild, calendar: berlin)

    private var wardrobe: [EngineItem] { [pullover, shirt, jeans, sneaker] }

    private func worn(_ item: EngineItem, _ date: Int) -> WearRecord {
        WearRecord(date: day(date), itemIDs: [item.id])
    }

    @Test("The current outfit comes first with today's title, then the alternatives")
    func currentFirst() {
        let options = OutfitEngine.options(
            alternativesTo: [shirt.id, jeans.id, sneaker.id], from: wardrobe, records: [], request: request
        )
        #expect(options.map { ids($0.outfit.items) } == [ids([shirt, jeans, sneaker]), ids([pullover, jeans, sneaker])])
        #expect(options.map(\.title) == [OutfitEngine.title(for: request), "Pullover und Jeans"])
        #expect(options.map(\.reason) == ["Ruhige Farben", "Ruhige Farben"])
    }

    @Test("Starts from the suggestion when an item is gone or no outfit is given")
    func missingItem() {
        let suggested = OutfitEngine.suggest(from: wardrobe, request: request)
        for current in [[shirt.id, UUID()], []] {
            let options = OutfitEngine.options(alternativesTo: current, from: wardrobe, records: [], request: request)
            #expect(options.first?.outfit == suggested)
            #expect(options.count == 2)
        }
    }

    @Test("A long unworn item counts for an alternative only if the current outfit doesn't have it")
    func unwornInAlternatives() {
        func reasons(_ records: [WearRecord]) -> [String] {
            OutfitEngine.options(
                alternativesTo: [shirt.id, jeans.id, sneaker.id], from: wardrobe, records: records, request: request
            ).map(\.reason)
        }
        #expect(reasons([worn(jeans, 8)]) == ["Jeans seit 12 Tagen nicht getragen", "Ruhige Farben"])
        #expect(reasons([worn(jeans, 8), worn(pullover, 10)])
            == ["Jeans seit 12 Tagen nicht getragen", "Pullover seit 10 Tagen nicht getragen"])
    }

    @Test("Neu kombinieren: at most four outfits, all with the item, named by the other piece")
    func forItem() {
        let tops = ["A", "B", "C", "D", "E"].map { item($0, .oberteil) }
        let options = OutfitEngine.options(with: jeans.id, from: tops + [jeans], records: [], request: request)
        let ranked = OutfitEngine.suggestions(containing: jeans.id, from: tops + [jeans], request: request)
        #expect(options.map(\.outfit) == Array(ranked.prefix(4)))
        #expect(options.map(\.title) == ranked.prefix(4).map { "\($0.items[0].name) und Jeans" })
    }

    @Test("Neu kombinieren: the item itself is never the long unworn one")
    func unwornForItem() {
        func reasons(_ records: [WearRecord]) -> Set<String> {
            Set(OutfitEngine.options(with: jeans.id, from: [pullover, jeans, sneaker], records: records, request: request).map(\.reason))
        }
        #expect(reasons([worn(jeans, 8)]) == ["Ruhige Farben"])
        #expect(reasons([worn(jeans, 8), worn(sneaker, 10)]) == ["Sneaker seit 10 Tagen nicht getragen"])
    }

    @Test("No options without enough items or for an item that is gone")
    func none() {
        #expect(OutfitEngine.options(alternativesTo: [], from: [pullover, jeans], records: [], request: request).isEmpty)
        #expect(OutfitEngine.options(with: UUID(), from: wardrobe, records: [], request: request).isEmpty)
    }
}

// MARK: - Today's choice

@Suite("Today's choice (H-02)")
struct TodayChoiceTests {
    let wardrobe = [item("Pullover", .oberteil), item("Jeans", .hose), item("Sneaker", .schuhe)]

    @Test("Applies on the same day until midnight, in the calendar's time zone")
    func dayBoundary() {
        let choice = TodayChoice(date: day(14, 0, 1), itemIDs: [wardrobe[1].id, wardrobe[0].id])
        #expect(choice.items(in: wardrobe, on: day(14, 23, 59), calendar: berlin) == [wardrobe[1], wardrobe[0]])
        #expect(choice.items(in: wardrobe, on: day(15, 0, 0), calendar: berlin) == nil)
        #expect(choice.items(in: wardrobe, on: day(13, 23, 59), calendar: berlin) == nil)

        // 23:30 UTC is already the next day in Berlin.
        var utc = berlin
        utc.timeZone = .gmt
        #expect(choice.items(in: wardrobe, on: day(14, 0, 30), calendar: utc) != nil)
        #expect(choice.items(in: wardrobe, on: day(14, 1, 30), calendar: utc) == nil)
        #expect(choice.items(in: wardrobe, on: day(14, 1, 30), calendar: berlin) != nil)
    }

    @Test("Ends when an item is archived or deleted")
    func missingItem() {
        let choice = TodayChoice(date: day(14), itemIDs: wardrobe.map(\.id))
        #expect(choice.items(in: Array(wardrobe.dropLast()), on: day(14), calendar: berlin) == nil)
        #expect(TodayChoice(date: day(14), itemIDs: []).items(in: wardrobe, on: day(14), calendar: berlin) == nil)
    }
}

// MARK: - Variety

@Suite("Long unworn items (Flow-07.1)")
struct LongestUnwornTests {
    let coat = item("Mantel", .jacke), jeans = item("Jeans", .hose), new = item("Pullover", .oberteil)

    private func unworn(_ records: [WearRecord], on date: Date = day(20, 6)) -> UnwornItem? {
        WearTracker.longestUnworn(of: [new, jeans, coat], in: records, before: date, calendar: berlin)
    }

    @Test("The item with the oldest last day, counted in calendar days")
    func longest() {
        let records = [
            WearRecord(date: day(2), itemIDs: [coat.id]), WearRecord(date: day(8, 23), itemIDs: [coat.id]),
            WearRecord(date: day(12), itemIDs: [jeans.id]),
        ]
        #expect(unworn(records) == UnwornItem(item: coat, days: 12))
        #expect(unworn(records)?.text == "Mantel seit 12 Tagen nicht getragen")
    }

    @Test("Seven days is the limit")
    func limit() {
        #expect(unworn([WearRecord(date: day(13), itemIDs: [coat.id])])?.days == 7)
        #expect(unworn([WearRecord(date: day(14), itemIDs: [coat.id])]) == nil)
    }

    @Test("Nothing for items without an entry")
    func neverWorn() {
        #expect(unworn([]) == nil)
    }

    @Test("Wearing the outfit today doesn't change the reason")
    func todayIgnored() {
        let records = [WearRecord(date: day(8), itemIDs: [coat.id]), WearRecord(date: day(20, 5), itemIDs: [coat.id])]
        #expect(unworn(records)?.days == 12)
    }
}

// MARK: - H-05

@Suite("Colour harmony (H-05)")
struct ColorHarmonyTests {
    let creme = item("Pullover", .oberteil, "#E8DECA"), camel = item("Mantel", .jacke, "#BE9972")
    let black = item("Hose", .hose, "#1A1A1A"), red = item("Schal", .accessoire, "#B8352B")
    let blue = item("Jeans", .hose, "#2F4F86"), green = item("Shirt", .oberteil, "#5E8B5A")

    @Test("Most items in the palette")
    func harmonious() {
        let harmony = ColorHarmony(items: [creme, black, camel, red], type: .fruehling)
        #expect(harmony.title == "Harmonisch für deinen warmen Frühling")
        #expect(harmony.text == "Beige und Braun gehören zu deiner Palette und passen zu deinem warmen Unterton. Schwarz sorgt für Ruhe. Rot setzt einen Akzent.")
        #expect(harmony.paletteReason == "Beige und Braun aus deiner Palette, Schwarz als ruhiger Kontrast, Rot als Akzent.")
    }

    @Test("One item in the palette doesn't claim harmony")
    func few() {
        let harmony = ColorHarmony(items: [creme, black, red], type: .fruehling)
        #expect(harmony.title == "Mit einer Farbe aus deiner Palette")
        #expect(harmony.text.hasPrefix("Beige gehört zu deiner Palette und passt zu deinem warmen Unterton."))
    }

    @Test("No item in the palette")
    func outside() {
        let harmony = ColorHarmony(items: [creme, red], type: .winter)
        #expect(harmony.title == "Dein eigener Mix")
        #expect(harmony.text == "Beige sorgt für Ruhe. Rot setzt einen Akzent.")
        #expect(harmony.paletteReason == nil)
    }

    @Test("Without a profile: neutral text with the number of accent colours")
    func noProfile() {
        func title(_ items: EngineItem...) -> String { ColorHarmony(items: items, type: nil).title }
        #expect(title(creme, black) == "Ruhige Kombination ohne Akzentfarbe")
        #expect(title(creme, red) == "Ruhige Kombination mit 1 Akzentfarbe")
        #expect(title(creme, red, blue) == "Ruhige Kombination mit 2 Akzentfarben")
        #expect(title(green, red, blue) == "Lebendige Kombination mit 3 Akzentfarben")
        #expect(ColorHarmony(items: [creme, red, blue], type: nil).text == "Beige sorgt für Ruhe. Rot und Blau setzen Akzente.")
        #expect(ColorHarmony(items: [creme], type: nil).paletteReason == nil)
    }

    /// Otherwise an outfit with a scarf could say "Lebendige Kombination mit 3 Akzentfarben", which the engine rules out (#152).
    @Test("Accent colours are counted like in the engine: dark jeans are calm")
    func jeans() {
        let jeans = item("Jeans", .hose, "#2E3A59"), shirt = item("Hemd", .oberteil, "#5B84B1")
        let outfit = ColorHarmony(items: [green, jeans, red], type: nil)
        #expect(outfit.title == "Ruhige Kombination mit 2 Akzentfarben")
        #expect(outfit.text == "Blau sorgt für Ruhe. Grün und Rot setzen Akzente.")
        #expect(ColorHarmony(items: [creme, jeans], type: nil).title == "Ruhige Kombination ohne Akzentfarbe")
        // A blue shirt is an accent, also with jeans.
        #expect(ColorHarmony(items: [shirt, jeans], type: nil).accents == [.blau])
    }

    @Test("Title agrees with the engine's reason 'In deinen Farben'", arguments: ColorType.allCases)
    func matchesEngine(type: ColorType) {
        let request = OutfitRequest(date: day(14), palette: type.colorFamilies, calendar: berlin)
        for items in [[creme, black], [green, blue, red], [red, black, camel], [creme, camel, blue, red]] {
            let isHarmonious = ColorHarmony(items: items, type: type).title.hasPrefix("Harmonisch")
            #expect(isHarmonious == OutfitEngine.isInPalette(items, request: request))
        }
    }
}
