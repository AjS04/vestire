import Foundation
import Testing
@testable import VestireCore

private let berlin: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
    return calendar
}()

private func date(_ month: Int, _ day: Int, hour: Int = 8) -> Date {
    berlin.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
}

private func weather(_ temperature: Double, rain: Bool = false) -> WeatherContext {
    WeatherContext(temperatureC: temperature, isRaining: rain)
}

/// Heute keeps the day's first suggestion when the weather changes; only the jacket comes and goes (#129).
@Suite("OutfitEngine · outfit kept for the day (H-01)")
struct KeptOutfitTests {
    private let samples = EngineAnalysisTests.wardrobe

    private func request(_ weather: WeatherContext?, on date: Date, palette: Set<ColorFamily> = []) -> OutfitRequest {
        OutfitRequest(date: date, weather: weather, palette: palette, calendar: berlin)
    }

    private func withoutJacket(_ outfit: OutfitSuggestion?) -> [UUID]? {
        outfit?.clothes.filter { $0.category != .jacke }.map(\.id)
    }

    private func hasJacket(_ outfit: OutfitSuggestion?) -> Bool {
        outfit?.items.contains { $0.category == .jacke } ?? false
    }

    @Test("Crossing 12 or 20 °C or rain keeps top, bottom and shoes", arguments: [
        (12, 9.0, 13.0), (4, 9.0, 15.0), (10, 10.0, 16.0), (7, 18.0, 25.0), (4, 15.0, 9.0),
    ], [Set<ColorFamily>(), ColorType.winter.colorFamilies])
    func weatherChanges(change: (month: Int, from: Double, to: Double), palette: Set<ColorFamily>) throws {
        for day in 1...28 {
            let morning = try #require(OutfitEngine.suggest(
                from: samples, request: request(weather(change.from), on: date(change.month, day), palette: palette)
            ))
            for new in [weather(change.to), weather(change.to, rain: true), weather(change.from, rain: true), nil] {
                let later = request(new, on: date(change.month, day, hour: 15), palette: palette)
                let kept = OutfitEngine.suggestion(keeping: morning.clothes.map(\.id), from: samples, request: later)
                #expect(withoutJacket(kept) == withoutJacket(morning), "\(change), day \(day)")
                #expect(hasJacket(kept) == later.needsJacket, "\(change), day \(day)")
            }
        }
    }

    @Test("With the same weather it is exactly the suggestion", arguments: [1, 4, 7, 10], [nil, 6.0, 15.0, 25.0])
    func sameWeather(month: Int, temperature: Double?) throws {
        for day in 1...28 {
            let request = request(temperature.map { weather($0) }, on: date(month, day), palette: ColorType.winter.colorFamilies)
            let morning = try #require(OutfitEngine.suggest(from: samples, request: request))
            #expect(OutfitEngine.suggestion(keeping: morning.clothes.map(\.id), from: samples, request: request) == morning)
        }
    }

    @Test("The jacket of the morning comes back when it is needed again")
    func sameJacket() throws {
        for day in 1...28 {
            let morning = try #require(OutfitEngine.suggest(from: samples, request: request(weather(9), on: date(4, day))))
            let rain = request(weather(15, rain: true), on: date(4, day, hour: 17))
            let kept = OutfitEngine.suggestion(keeping: morning.clothes.map(\.id), from: samples, request: rain)
            #expect(kept?.items == morning.items)
        }
    }

    @Test("Reasons, title and sentence describe the weather now, not the one of the morning")
    func currentReasons() throws {
        let morning = try #require(OutfitEngine.suggest(from: samples, request: request(weather(9), on: date(4, 14))))
        let kept = try #require(OutfitEngine.suggestion(
            keeping: morning.clothes.map(\.id), from: samples, request: request(weather(22), on: date(4, 14, hour: 15))
        ))
        #expect(kept.reasons.first == "22 °C")
        #expect(kept.title == "Leicht durch deinen Tag")
        #expect(kept.reasons.contains("Passt zum Frühling") == kept.items.allSatisfy { $0.seasons.contains(.fruehling) })
    }

    @Test("Shoes are added when the kept outfit has none yet")
    func addsShoes() throws {
        let outfit = [samples[1], samples[3]]
        let kept = OutfitEngine.suggestion(keeping: outfit.map(\.id), from: samples, request: request(weather(15), on: date(4, 14)))
        #expect(kept?.items.prefix(2).map(\.id) == outfit.map(\.id))
        #expect(kept?.clothes.map(\.category) == [.oberteil, .hose, .schuhe])
    }

    @Test("Nothing is kept once one of the clothes is gone or the rest is no outfit")
    func gone() throws {
        let request = request(weather(15), on: date(4, 14))
        let morning = try #require(OutfitEngine.suggest(from: samples, request: request))
        for item in morning.clothes {
            let rest = samples.filter { $0.id != item.id }
            #expect(OutfitEngine.suggestion(keeping: morning.clothes.map(\.id), from: rest, request: request) == nil)
        }
        // Without its accessory it is still the same outfit (#152).
        let bag = EngineItem(name: "Tasche", category: .accessoire, seasons: [], colorHex: "#1A1A1A", traits: GarmentTraits(kind: .tasche))
        let clothes = samples.filter { $0.category != .accessoire }
        let withBag = OutfitEngine.suggestion(keeping: morning.clothes.map(\.id), from: clothes + [bag], request: request)
        #expect(withBag?.items == morning.clothes + [bag])
        #expect(OutfitEngine.suggestion(keeping: morning.clothes.map(\.id), from: clothes, request: request)?.items == morning.clothes)
        #expect(OutfitEngine.suggestion(keeping: [samples[1].id], from: samples, request: request) == nil)
        #expect(OutfitEngine.suggestion(keeping: [], from: samples, request: request) == nil)
    }
}
