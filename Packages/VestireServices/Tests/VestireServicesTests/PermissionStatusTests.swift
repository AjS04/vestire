import Foundation
import Testing
import VestireCore
@testable import VestireServices

@Suite("PermissionStatus (P-02)")
struct PermissionStatusTests {
    static let reading = WeatherSnapshot(
        context: WeatherContext(temperatureC: 9, isRaining: false), observedAt: .now, stationName: "Görlitz"
    )
    static let berlin = ManualPlace(name: "Berlin", coordinate: Coordinate(latitude: 52.5, longitude: 13.4))

    private func location(
        isEnabled: Bool = true, _ source: WeatherSettings.LocationSource = .approximate,
        weather: WeatherStatus = .current(reading), authorization: LocationAuthorization = .allowed
    ) -> PermissionStatus.Location {
        PermissionStatus(
            settings: WeatherSettings(isEnabled: isEnabled, location: source), weather: weather, authorization: authorization
        ).location
    }

    @Test("Switched off wins over everything else")
    func off() {
        #expect(location(isEnabled: false, .manual(Self.berlin), authorization: .denied) == .off)
        #expect(location(isEnabled: false).label == "Aus")
        #expect(location(isEnabled: false).place == nil)
    }

    @Test("A chosen place doesn't need the location permission")
    func manual() {
        let status = location(.manual(Self.berlin), authorization: .denied)
        #expect(status == .manual(place: "Berlin"))
        #expect(status.label == "Berlin")
        #expect(status.detailLabel == "Berlin · manuell")
    }

    @Test("Automatic shows the station as soon as it is known", arguments: [LocationAuthorization.allowed, .notDetermined])
    func automatic(authorization: LocationAuthorization) {
        #expect(location(authorization: authorization).detailLabel == "Görlitz · automatisch")
        #expect(location(weather: .loading, authorization: authorization).detailLabel == "Automatisch")
        #expect(location(weather: .stale(Self.reading, .offline), authorization: authorization).label == "Görlitz")
    }

    @Test("A refused location is shown as refused, even while an old reading is known")
    func denied() {
        #expect(location(authorization: .denied) == .denied)
        #expect(location(authorization: .denied).detailLabel == "Nicht erlaubt")
        #expect(location(authorization: .denied).place == nil)
    }

    @Test("The calendar state is passed on unchanged; without one the calendar is not connected")
    func calendar() {
        let status = PermissionStatus(settings: WeatherSettings(), weather: .loading, authorization: .allowed)
        #expect(status.calendar == .notConnected)
        let connected = PermissionStatus(
            settings: WeatherSettings(), weather: .loading, authorization: .allowed, calendar: .connected(calendars: 2)
        )
        #expect(connected.calendar.label == "2 Kalender")
    }

    @Test("Heute never contradicts the rows, also before the weather is loaded again")
    func weatherMatches() {
        let current = WeatherStatus.current(Self.reading)
        #expect(current.matching(.off) == .off)
        #expect(current.matching(.denied) == .stale(Self.reading, .locationDenied))
        #expect(WeatherStatus.loading.matching(.denied) == .unavailable(.locationDenied))
        // Allowed again in the iOS settings.
        #expect(WeatherStatus.stale(Self.reading, .locationDenied).matching(.automatic(place: nil)) == current)
        #expect(WeatherStatus.unavailable(.locationDenied).matching(.manual(place: "Berlin")) == .loading)
        // Other errors stay visible.
        #expect(WeatherStatus.unavailable(.offline).matching(.automatic(place: nil)) == .unavailable(.offline))
        #expect(current.matching(.automatic(place: "Görlitz")) == current)
    }
}
