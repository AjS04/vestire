import Foundation
import Testing
@testable import VestireCore

@Suite("OutfitEngine")
struct OutfitEngineTests {
    private let allYear = Set(Season.allCases)
    private let mild = WeatherContext(temperatureC: 18, isRaining: false)

    @Test("Returns nil when no complete outfit is possible")
    func nilWithoutBottom() {
        let wardrobe = [EngineItem(category: .oberteil, seasons: allYear, colorHex: "#FFFFFF")]
        #expect(OutfitEngine.suggest(from: wardrobe, weather: mild, season: .herbst) == nil)
    }

    @Test("Combines top and bottom, no jacket when mild")
    func topAndBottom() throws {
        let wardrobe = [
            EngineItem(category: .oberteil, seasons: allYear, colorHex: "#FFFFFF"),
            EngineItem(category: .hose, seasons: allYear, colorHex: "#2F4F86"),
            EngineItem(category: .jacke, seasons: allYear, colorHex: "#000000"),
        ]
        let result = try #require(OutfitEngine.suggest(from: wardrobe, weather: mild, season: .herbst))
        #expect(result.items.map(\.category) == [.oberteil, .hose])
    }

    @Test("Adds a jacket when it is cold or raining", arguments: [
        WeatherContext(temperatureC: 5, isRaining: false),
        WeatherContext(temperatureC: 20, isRaining: true),
    ])
    func jacketWhenColdOrRain(weather: WeatherContext) throws {
        let wardrobe = [
            EngineItem(category: .kleid, seasons: allYear, colorHex: "#C08552"),
            EngineItem(category: .jacke, seasons: allYear, colorHex: "#000000"),
        ]
        let result = try #require(OutfitEngine.suggest(from: wardrobe, weather: weather, season: .herbst))
        #expect(result.items.contains { $0.category == .jacke })
        #expect(result.reasons.count == 2)
    }

    @Test("Ignores items from another season")
    func respectsSeason() {
        let wardrobe = [
            EngineItem(category: .kleid, seasons: [.sommer], colorHex: "#FFFFFF"),
        ]
        #expect(OutfitEngine.suggest(from: wardrobe, weather: mild, season: .winter) == nil)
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
