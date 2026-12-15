import Testing
@testable import VestireServices

@Suite("Weather after leaving the onboarding early (Beleg D4)")
struct LeavingOnboardingTests {
    private let place = WeatherSettings.LocationSource.manual(
        ManualPlace(name: "Görlitz", coordinate: Coordinate(latitude: 51.15, longitude: 14.99))
    )

    @Test("Only weather that would ask for the location unexplained is switched off")
    func switchesOffOnlyAnUnaskedLocation() {
        #expect(WeatherSettings().wouldAskForLocation(authorization: .notDetermined))
        #expect(!WeatherSettings().wouldAskForLocation(authorization: .allowed))
        #expect(!WeatherSettings().wouldAskForLocation(authorization: .denied))
        #expect(!WeatherSettings(location: place).wouldAskForLocation(authorization: .notDetermined))
        #expect(!WeatherSettings(isEnabled: false).wouldAskForLocation(authorization: .notDetermined))
    }
}
