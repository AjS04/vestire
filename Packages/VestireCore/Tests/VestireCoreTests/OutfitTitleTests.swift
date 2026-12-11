import Foundation
import Testing
@testable import VestireCore

@Suite("OutfitEngine · title")
struct OutfitTitleTests {
    private func request(_ weather: WeatherContext? = nil, occasion: String? = nil, month: Int = 10) -> OutfitRequest {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let date = calendar.date(from: DateComponents(year: 2026, month: month, day: 15))!
        return OutfitRequest(date: date, weather: weather, occasion: occasion, calendar: calendar)
    }

    private func weather(_ temperature: Double, rain: Bool = false) -> WeatherContext {
        WeatherContext(temperatureC: temperature, isRaining: rain)
    }

    @Test("Temperature bands", arguments: [
        (-3.0, "Warm eingepackt"),
        (4.9, "Warm eingepackt"),
        (5.0, "Gut geschichtet"),
        (11.9, "Gut geschichtet"),
        (12.0, "Angenehm durch deinen Tag"),
        (17.9, "Angenehm durch deinen Tag"),
        (18.0, "Leicht durch deinen Tag"),
        (24.9, "Leicht durch deinen Tag"),
        (25.0, "Luftig durch die Hitze"),
    ])
    func temperature(celsius: Double, expected: String) {
        #expect(OutfitEngine.title(for: request(weather(celsius))) == expected)
    }

    @Test("Rain wins over temperature")
    func rain() {
        #expect(OutfitEngine.title(for: request(weather(22, rain: true))) == "Bereit für den Regen")
    }

    @Test("An appointment wins over weather")
    func occasion() {
        #expect(OutfitEngine.title(for: request(weather(9, rain: true), occasion: "Meeting")) == "Bereit für deinen Termin")
        #expect(OutfitEngine.title(for: request(weather(9), occasion: "")) == "Gut geschichtet")
    }

    @Test("Without weather the season decides", arguments: [
        (4, "Frisch in den Frühling"),
        (7, "Leicht durch den Sommer"),
        (10, "Bereit für den Herbst"),
        (1, "Warm durch den Winter"),
    ])
    func season(month: Int, expected: String) {
        #expect(OutfitEngine.title(for: request(month: month)) == expected)
    }

    @Test("Suggestions and explanations carry the title")
    func carried() throws {
        let wardrobe = [
            EngineItem(name: "Pullover", category: .oberteil, seasons: Set(Season.allCases), colorHex: "#2F4F86"),
            EngineItem(name: "Jeans", category: .hose, seasons: Set(Season.allCases), colorHex: "#1A1A1A"),
            EngineItem(name: "Jacke", category: .jacke, seasons: Set(Season.allCases), colorHex: "#7A5235"),
        ]
        let req = request(weather(9, rain: true))
        let suggestion = try #require(OutfitEngine.suggest(from: wardrobe, request: req))
        #expect(suggestion.title == "Bereit für den Regen")
        #expect(OutfitEngine.explain(suggestion.items, request: req).title == suggestion.title)
    }
}
