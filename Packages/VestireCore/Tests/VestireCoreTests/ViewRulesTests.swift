import Foundation
import Testing
@testable import VestireCore

/// Rules that used to live in views (Beleg: stack deviation, #66).

private let berlin: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
    return calendar
}()

private func day(_ day: Int, _ hour: Int = 8) -> Date {
    berlin.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour))!
}

@Suite("Outfitdetail: worn before")
struct WornBeforeTests {
    let a = UUID(), b = UUID(), c = UUID()

    @Test("Only the same combination on an earlier day counts")
    func earlierDay() {
        let records = [WearRecord(date: day(10), itemIDs: [a, b])]
        #expect(WearTracker.wasWorn([a, b], before: day(14), in: records, calendar: berlin))
        #expect(!WearTracker.wasWorn([a, b, c], before: day(14), in: records, calendar: berlin))
        #expect(!WearTracker.wasWorn([a], before: day(14), in: records, calendar: berlin))
    }

    @Test("Worn earlier today is still a fresh combination")
    func today() {
        let records = [WearRecord(date: day(14, 0), itemIDs: [a, b])]
        #expect(!WearTracker.wasWorn([a, b], before: day(14, 20), in: records, calendar: berlin))
        #expect(WearTracker.wasWorn([a, b], before: day(15, 0), in: records, calendar: berlin))
    }
}

@Suite("Kleidungsdetail: outfits with this item")
struct ChosenTodayFirstTests {
    let shirt = EngineItem(name: "Hemd", category: .oberteil, seasons: Set(Season.allCases), colorHex: "#F5F2EA")
    let jeans = EngineItem(name: "Jeans", category: .hose, seasons: Set(Season.allCases), colorHex: "#2F4F86")
    let chinos = EngineItem(name: "Chino", category: .hose, seasons: Set(Season.allCases), colorHex: "#C8B48A")
    let shoes = EngineItem(name: "Sneaker", category: .schuhe, seasons: Set(Season.allCases), colorHex: "#FFFFFF")
    var wardrobe: [EngineItem] { [shirt, jeans, chinos, shoes] }
    var request: OutfitRequest {
        OutfitRequest(date: day(14), weather: WeatherContext(temperatureC: 18, isRaining: false), calendar: berlin)
    }

    private func ids(_ outfit: OutfitSuggestion) -> Set<UUID> { Set(outfit.items.map(\.id)) }

    @Test("Today's outfit comes first and isn't listed twice")
    func pinned() {
        let plain = OutfitEngine.suggestions(containing: shirt.id, from: wardrobe, request: request)
        let chosen = [shirt, chinos, shoes]
        let result = OutfitEngine.suggestions(containing: shirt.id, from: wardrobe, request: request, chosenToday: chosen)
        #expect(ids(result[0]) == Set(chosen.map(\.id)))
        #expect(result.filter { ids($0) == Set(chosen.map(\.id)) }.count == 1)
        #expect(Set(result.map(ids)) == Set(plain.map(ids)).union([Set(chosen.map(\.id))]))
    }

    @Test("Without a chosen outfit, or one without this item, the ranking stays")
    func unchanged() {
        let plain = OutfitEngine.suggestions(containing: jeans.id, from: wardrobe, request: request).map(ids)
        let none = OutfitEngine.suggestions(containing: jeans.id, from: wardrobe, request: request, chosenToday: nil).map(ids)
        let other = OutfitEngine.suggestions(
            containing: jeans.id, from: wardrobe, request: request, chosenToday: [shirt, chinos, shoes]
        ).map(ids)
        #expect(none == plain)
        #expect(other == plain)
    }
}

@Suite("Kleidungsdetail: colour in the palette")
struct PaletteMatchTests {
    @Test("A palette colour matches, others and unreadable hex don't")
    func includes() throws {
        let profile = ColorProfile(result: .winter, feedback: .fits, source: .questionnaire)
        let inPalette = try #require(profile.type.palette.first)
        #expect(profile.includes(hex: inPalette.hex))
        let outside = try #require(
            ["#C8B48A", "#E07A3F", "#F5F2EA", "#8A8C90", "#B5485D"].first { ColorFamily(hex: $0).map { !profile.palette.contains($0) } ?? false }
        )
        #expect(!profile.includes(hex: outside))
        #expect(!profile.includes(hex: "kein Hex"))
    }
}
