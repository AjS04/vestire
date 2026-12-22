import Foundation
import Testing
@testable import VestireCore

@Suite("OutfitEngine")
struct OutfitEngineTests {
    private let allYear = Set(Season.allCases)
    private let mild = WeatherContext(temperatureC: 18, isRaining: false)

    /// A fixed autumn day, so tests don't depend on today's date.
    private func request(
        weather: WeatherContext? = nil,
        occasion: String? = nil,
        palette: Set<ColorFamily> = [],
        recentlyWorn: Set<UUID> = [],
        day: Int = 15,
        month: Int = 10
    ) -> OutfitRequest {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let date = calendar.date(from: DateComponents(year: 2026, month: month, day: day))!
        return OutfitRequest(
            date: date, weather: weather, occasion: occasion,
            palette: palette, recentlyWorn: recentlyWorn, calendar: calendar
        )
    }

    private func item(_ name: String, _ category: ClothingCategory, _ hex: String, seasons: Set<Season>? = nil) -> EngineItem {
        EngineItem(name: name, category: category, seasons: seasons ?? allYear, colorHex: hex)
    }

    // MARK: Basics

    @Test("No suggestion below the minimum wardrobe size")
    func minimumSize() {
        let wardrobe = [item("Shirt", .oberteil, "#FFFFFF"), item("Jeans", .hose, "#2E3A59")]
        #expect(OutfitEngine.suggest(from: wardrobe, request: request()) == nil)
    }

    @Test("No suggestion without a dress or a top-plus-bottom pair")
    func needsCompleteOutfit() {
        let wardrobe = [item("A", .oberteil, "#FFFFFF"), item("B", .oberteil, "#000000"), item("C", .schuhe, "#000000")]
        #expect(OutfitEngine.suggest(from: wardrobe, request: request()) == nil)
    }

    @Test("Same input gives the same outfit")
    func deterministic() {
        let wardrobe = ClothingItem.makeSamples().map(\.engineItem)
        let first = OutfitEngine.suggest(from: wardrobe, request: request(weather: mild))
        let second = OutfitEngine.suggest(from: wardrobe, request: request(weather: mild))
        #expect(first != nil)
        #expect(first == second)
    }

    /// P-04: items have no formality in v1, so an appointment explains the outfit but never chooses it.
    @Test("An appointment changes the explanation, not the choice")
    func occasionExplainsOnly() throws {
        let wardrobe = ClothingItem.makeSamples().map(\.engineItem)
        let plain = try #require(OutfitEngine.suggest(from: wardrobe, request: request(weather: mild)))
        let withEvent = try #require(OutfitEngine.suggest(from: wardrobe, request: request(weather: mild, occasion: "Team-Meeting")))
        #expect(withEvent.items.map(\.id) == plain.items.map(\.id))
        #expect(
            OutfitEngine.suggestions(from: wardrobe, request: request(weather: mild, occasion: "Team-Meeting"), limit: 5).map(\.id)
                == OutfitEngine.suggestions(from: wardrobe, request: request(weather: mild), limit: 5).map(\.id)
        )
        #expect(withEvent.sentence.contains("deinen Termin „Team-Meeting“"))
        #expect(!plain.sentence.contains("Termin"))
    }

    @Test("Alternatives are distinct and respect the limit")
    func alternatives() {
        let wardrobe = ClothingItem.makeSamples().map(\.engineItem)
        let list = OutfitEngine.suggestions(from: wardrobe, request: request(weather: mild), limit: 3)
        #expect(list.count == 3)
        #expect(Set(list.map(\.id)).count == 3)
    }

    // MARK: Weather

    @Test("Adds a jacket when cold or raining", arguments: [
        WeatherContext(temperatureC: 5, isRaining: false),
        WeatherContext(temperatureC: 20, isRaining: true),
    ])
    func jacketWhenColdOrRain(weather: WeatherContext) throws {
        let wardrobe = [item("Kleid", .kleid, "#C4663B"), item("Mantel", .jacke, "#6B4E3D"), item("Shirt", .oberteil, "#FFFFFF")]
        let result = try #require(OutfitEngine.suggest(from: wardrobe, request: request(weather: weather)))
        #expect(result.items.contains { $0.category == .jacke })
    }

    @Test("No jacket when mild or when weather is unknown", arguments: [Optional(WeatherContext(temperatureC: 18, isRaining: false)), nil])
    func noJacket(weather: WeatherContext?) throws {
        let wardrobe = [item("Kleid", .kleid, "#C4663B"), item("Mantel", .jacke, "#6B4E3D"), item("Shirt", .oberteil, "#FFFFFF")]
        let result = try #require(OutfitEngine.suggest(from: wardrobe, request: request(weather: weather)))
        #expect(!result.items.contains { $0.category == .jacke })
    }

    // MARK: Scoring

    /// One palette item more (2 points) is a near-tie, two decide.
    @Test("Prefers outfits in the colours of the profile")
    func palette() throws {
        let wardrobe = [
            item("Grau", .oberteil, "#808080"), item("Salbei", .oberteil, "#5E8B5A"),
            item("Graue Hose", .hose, "#808080"), item("Chino", .hose, "#C19A6B"),
        ]
        for day in 1...28 {
            let result = try #require(OutfitEngine.suggest(from: wardrobe, request: request(palette: [.gruen, .braun], day: day)))
            #expect(result.items.map(\.name) != ["Grau", "Graue Hose"])
            #expect(result.reasons.contains("In deinen Farben"))
        }
    }

    @Test("H-04: without a colour profile there is still an outfit, and no reason claims your colours")
    func withoutProfile() throws {
        let wardrobe = [
            item("Shirt", .oberteil, "#FFFFFF"),
            item("Jeans", .hose, "#2E3A59"),
            item("Sneaker", .schuhe, "#F5F2EA"),
        ]
        let result = try #require(OutfitEngine.suggest(from: wardrobe, request: request(weather: mild, palette: [])))
        #expect(Set(result.items.map(\.name)) == ["Shirt", "Jeans", "Sneaker"])
        #expect(!result.reasons.isEmpty)
        #expect(!result.reasons.contains("In deinen Farben"))
    }

    @Test("Avoids recently worn items when an alternative exists")
    func recentlyWorn() throws {
        let worn = item("Getragen", .oberteil, "#FFFFFF")
        let fresh = item("Frisch", .oberteil, "#F5F2EA")
        let wardrobe = [worn, fresh, item("Jeans", .hose, "#2E3A59")]
        let result = try #require(OutfitEngine.suggest(from: wardrobe, request: request(recentlyWorn: [worn.id])))
        #expect(result.items.map(\.name).contains("Frisch"))
    }

    @Test("Three accent colours are never suggested while there is a calm combination")
    func harmony() throws {
        let wardrobe = [
            item("Rot", .oberteil, "#C0392B"), item("Weiß", .oberteil, "#FFFFFF"),
            item("Gelber Rock", .rock, "#F4C430"), item("Graue Hose", .hose, "#808080"),
            item("Lila Schuh", .schuhe, "#8E44AD"),
        ]
        for day in 1...28 {
            let result = try #require(OutfitEngine.suggest(from: wardrobe, request: request(day: day)))
            #expect(result.items.map(\.name) != ["Rot", "Gelber Rock", "Lila Schuh"])
        }
    }

    // MARK: Season

    @Test("Uses in-season items first")
    func seasonFirst() throws {
        let wardrobe = [
            item("Sommerkleid", .kleid, "#C4663B", seasons: [.sommer]),
            item("Pullover", .oberteil, "#1F2A44", seasons: [.herbst, .winter]),
            item("Jeans", .hose, "#2E3A59"),
        ]
        let result = try #require(OutfitEngine.suggest(from: wardrobe, request: request()))
        #expect(result.items.map(\.name) == ["Pullover", "Jeans"])
        #expect(result.reasons.contains("Passt zum Herbst"))
    }

    @Test("Falls back to all items if nothing fits the season")
    func seasonFallback() throws {
        let wardrobe = [
            item("Sommerkleid", .kleid, "#C4663B", seasons: [.sommer]),
            item("Top", .oberteil, "#FFFFFF", seasons: [.sommer]),
            item("Shorts", .hose, "#2E3A59", seasons: [.sommer]),
        ]
        let result = try #require(OutfitEngine.suggest(from: wardrobe, request: request()))
        #expect(!result.reasons.contains { $0.hasPrefix("Passt zum") })
    }

    // MARK: Explanation

    @Test("Sentence names weather, occasion and every item")
    func sentence() throws {
        let wardrobe = [item("Kleid", .kleid, "#C4663B"), item("Regenjacke", .jacke, "#3E5C76"), item("Stiefel", .schuhe, "#4A3326")]
        let result = try #require(OutfitEngine.suggest(
            from: wardrobe,
            request: request(weather: WeatherContext(temperatureC: 9.4, isRaining: true), occasion: "Meeting")
        ))
        #expect(result.sentence == "Für 9 °C und Regen und deinen Termin „Meeting“: Kleid, Regenjacke und Stiefel.")
        #expect(result.reasons.prefix(2) == ["9 °C", "Regen erwartet"])
    }

    @Test("Snow picks exactly the outfit rain picks; only the words say Schnee (P-03)")
    func snowLikeRain() throws {
        let wardrobe = [
            item("Kleid", .kleid, "#C4663B"), item("Regenjacke", .jacke, "#3E5C76"), item("Stiefel", .schuhe, "#4A3326"),
            item("Shirt", .oberteil, "#FFFFFF"), item("Jeans", .hose, "#2E3A59"),
        ]
        for temperature in [-3.0, 0.7, 4.0] {
            let rain = try #require(OutfitEngine.suggest(from: wardrobe, request: request(weather: WeatherContext(temperatureC: temperature, isRaining: true))))
            let snow = try #require(OutfitEngine.suggest(from: wardrobe, request: request(weather: WeatherContext(temperatureC: temperature, isRaining: false, isSnowing: true))))
            #expect(snow.items.map(\.name) == rain.items.map(\.name))
            #expect(snow.reasons.contains("Schnee erwartet"))
            #expect(!snow.reasons.contains("Regen erwartet"))
        }
        let snowing = request(weather: WeatherContext(temperatureC: 0, isRaining: false, isSnowing: true))
        #expect(snowing.weather?.isRaining == true, "snow always counts as rain for the jacket rule")
        #expect(OutfitEngine.title(for: snowing) == "Bereit für den Schnee")
    }

    @Test("Sentence without context starts with 'Für heute'")
    func sentenceWithoutContext() throws {
        let wardrobe = [item("Shirt", .oberteil, "#FFFFFF"), item("Jeans", .hose, "#2E3A59"), item("Mantel", .jacke, "#000000")]
        let result = try #require(OutfitEngine.suggest(from: wardrobe, request: request()))
        #expect(result.sentence == "Für heute: Shirt und Jeans.")
    }

    @Test("German list formatting", arguments: [
        ([String](), ""), (["A"], "A"), (["A", "B"], "A und B"), (["A", "B", "C"], "A, B und C"),
    ])
    func germanList(parts: [String], expected: String) {
        #expect(OutfitEngine.germanList(parts) == expected)
    }
}

@Suite("Season")
struct SeasonTests {
    @Test("Maps months to meteorological seasons", arguments: [
        (1, Season.winter), (4, .fruehling), (7, .sommer), (10, .herbst), (12, .winter),
    ])
    func mapping(month: Int, expected: Season) throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: month, day: 15)))
        #expect(Season.current(for: date, calendar: calendar) == expected)
    }
}
