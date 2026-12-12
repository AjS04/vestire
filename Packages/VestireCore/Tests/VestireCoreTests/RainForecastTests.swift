import Foundation
import Testing
@testable import VestireCore

private let gmt: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = .gmt
    return calendar
}()

private func time(_ hour: Int, _ minute: Int = 0, day: Int = 15) -> Date {
    gmt.date(from: DateComponents(year: 2026, month: 10, day: day, hour: hour, minute: minute))!
}

@Suite("RainForecast")
struct RainForecastTests {
    /// Rain (0.5 mm) in exactly these hours, all other hours of the day are dry.
    private func hours(rainAt rainy: Set<Int>) -> [RainHour] {
        (0..<24).map { RainHour(start: time($0), precipitation: rainy.contains($0) ? 0.5 : 0) }
    }

    private func firstRain(_ rainy: Set<Int>, now: Date) -> Date? {
        RainForecast.firstRain(in: hours(rainAt: rainy), now: now, calendar: gmt)
    }

    @Test("No rain, no hour")
    func none() {
        #expect(firstRain([], now: time(8)) == nil)
        #expect(RainForecast.firstRain(in: [], now: time(8), calendar: gmt) == nil)
    }

    @Test("Rain in the running hour counts from the start of that hour")
    func now() {
        #expect(firstRain([14, 15], now: time(14, 20)) == time(14))
    }

    @Test("Rain later today gives its first hour")
    func later() {
        #expect(firstRain([15, 16, 19], now: time(8, 30)) == time(15))
    }

    @Test("Rain that is already over is ignored")
    func past() {
        #expect(firstRain([6, 7], now: time(8)) == nil)
        #expect(firstRain([6, 7, 18], now: time(8)) == time(18))
    }

    @Test("21 o'clock still counts, 22 o'clock and later doesn't")
    func evening() {
        #expect(firstRain([21], now: time(8)) == time(21))
        #expect(firstRain([22, 23], now: time(8)) == nil)
        #expect(firstRain([22, 23], now: time(22, 30)) == nil)
    }

    @Test("Only 0.1 mm or more is rain", arguments: [(0.05, false), (0.1, true)])
    func threshold(amount: Double, isRain: Bool) {
        let hour = RainHour(start: time(15), precipitation: amount)
        #expect((RainForecast.firstRain(in: [hour], now: time(8), calendar: gmt) != nil) == isRain)
    }

    @Test("Order of the hours doesn't matter")
    func unordered() {
        let shuffled = Array(hours(rainAt: [15, 19]).reversed())
        #expect(RainForecast.firstRain(in: shuffled, now: time(8), calendar: gmt) == time(15))
    }
}

@Suite("WeatherContext · rain later")
struct LaterRainTests {
    private let weather = WeatherContext(temperatureC: 17, isRaining: false, rainStartsAt: time(15))

    @Test("Label names the hour")
    func label() {
        #expect(weather.laterRainLabel(on: time(8), calendar: gmt) == "Regen ab 15 Uhr")
    }

    @Test("Yesterday's forecast says nothing about today")
    func otherDay() {
        #expect(weather.laterRainLabel(on: time(8, day: 16), calendar: gmt) == nil)
    }

    @Test("No 'later' while it already rains or without a forecast")
    func rainingOrUnknown() {
        let raining = WeatherContext(temperatureC: 17, isRaining: true, rainStartsAt: time(15))
        #expect(raining.laterRain(on: time(8), calendar: gmt) == nil)
        #expect(WeatherContext(temperatureC: 17, isRaining: false).laterRain(on: time(8), calendar: gmt) == nil)
    }

    @Test("Readings cached before the forecast existed still decode")
    func oldCache() throws {
        let old = Data(#"{"temperatureC":9,"isRaining":true}"#.utf8)
        #expect(try JSONDecoder().decode(WeatherContext.self, from: old) == WeatherContext(temperatureC: 9, isRaining: true))
    }

    @Test("Survives an encode/decode round trip")
    func roundTrip() throws {
        let data = try JSONEncoder().encode(weather)
        #expect(try JSONDecoder().decode(WeatherContext.self, from: data) == weather)
    }
}

@Suite("OutfitEngine · rain forecast")
struct RainForecastEngineTests {
    private let wardrobe = [
        EngineItem(name: "Kleid", category: .kleid, seasons: Set(Season.allCases), colorHex: "#C4663B"),
        EngineItem(name: "Trench", category: .jacke, seasons: Set(Season.allCases), colorHex: "#BE9972"),
        EngineItem(name: "Shirt", category: .oberteil, seasons: Set(Season.allCases), colorHex: "#FFFFFF"),
    ]

    private func suggestion(rainStartsAt: Date?) throws -> OutfitSuggestion {
        let weather = WeatherContext(temperatureC: 17, isRaining: false, rainStartsAt: rainStartsAt)
        let request = OutfitRequest(date: time(8), weather: weather, calendar: gmt)
        return try #require(OutfitEngine.suggest(from: wardrobe, request: request))
    }

    @Test("Dry and mild now, rain later: jacket, chip and sentence")
    func rainLater() throws {
        let result = try suggestion(rainStartsAt: time(15))
        #expect(result.items.map(\.name) == ["Kleid", "Trench"])
        #expect(result.reasons == ["17 °C", "Regen ab 15 Uhr", "Passt zum Herbst"])
        #expect(result.sentence == "Für 17 °C und Regen ab 15 Uhr: Kleid und Trench.")
    }

    @Test("No forecast rain, or only an outdated forecast: no jacket", arguments: [nil, time(15, day: 14)])
    func noRainLater(rainStartsAt: Date?) throws {
        let result = try suggestion(rainStartsAt: rainStartsAt)
        #expect(result.items.map(\.name) == ["Kleid"])
        #expect(result.reasons == ["17 °C", "Passt zum Herbst"])
    }

    @Test("The forecast changes the jacket, not the score of the same outfit")
    func scoreUnchanged() throws {
        let items = Array(wardrobe.prefix(2))
        func score(_ rain: Date?) -> Int {
            OutfitEngine.explain(items, request: OutfitRequest(
                date: time(8), weather: WeatherContext(temperatureC: 17, isRaining: false, rainStartsAt: rain), calendar: gmt
            )).score
        }
        #expect(score(nil) == score(time(15)))
    }
}
