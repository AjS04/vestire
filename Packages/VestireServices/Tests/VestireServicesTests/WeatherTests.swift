import Foundation
import Testing
import VestireCore
@testable import VestireServices

private func fixture(_ name: String) throws -> Data {
    let url = try #require(Bundle.module.url(forResource: name, withExtension: "json", subdirectory: "Fixtures"))
    return try Data(contentsOf: url)
}

@Suite("Bright Sky decoding")
struct BrightSkyDecodingTests {
    @Test("Real response: temperature, station, time, precipitation counts as rain")
    func realResponse() throws {
        let snapshot = try BrightSkyCurrentWeatherResponse.decode(from: fixture("current_weather_snow")).snapshot()
        #expect(snapshot.context.temperatureC == 0.7)
        #expect(snapshot.context.isRaining)
        #expect(snapshot.stationName == "Goerlitz")
        #expect(snapshot.observedAt == ISO8601DateFormatter().date(from: "2026-12-09T13:00:00Z"))
    }

    @Test("Dry weather without precipitation is not rain")
    func dry() throws {
        let snapshot = try BrightSkyCurrentWeatherResponse.decode(from: fixture("current_weather_dry")).snapshot()
        #expect(snapshot.context == WeatherContext(temperatureC: 14.2, isRaining: false))
    }

    @Test("Condition 'rain' counts as rain even without precipitation values")
    func rainCondition() throws {
        let snapshot = try BrightSkyCurrentWeatherResponse.decode(from: fixture("current_weather_rain_condition_only")).snapshot()
        #expect(snapshot.context == WeatherContext(temperatureC: 8.6, isRaining: true))
    }

    @Test("Missing temperature is an invalid response")
    func missingTemperature() throws {
        let response = try BrightSkyCurrentWeatherResponse.decode(from: fixture("current_weather_no_temperature"))
        #expect(throws: WeatherError.invalidResponse) { try response.snapshot() }
    }
}

@Suite("Bright Sky client")
struct BrightSkyClientTests {
    @Test("Request only contains a coordinate rounded to one decimal")
    func coarseURL() {
        let url = BrightSkyClient().requestURL(for: Coordinate(latitude: 51.15234, longitude: 14.98761))
        #expect(url.absoluteString == "https://api.brightsky.dev/current_weather?lat=51.2&lon=15.0")
    }

    @Test("Network errors map to offline and timed out")
    func errorMapping() {
        #expect(BrightSkyClient.map(URLError(.notConnectedToInternet)) == .offline)
        #expect(BrightSkyClient.map(URLError(.timedOut)) == .timedOut)
        #expect(BrightSkyClient.map(URLError(.badServerResponse)) == .invalidResponse)
    }
}

// MARK: - WeatherService

private struct StubFetcher: WeatherFetching {
    let result: Result<WeatherSnapshot, WeatherError>
    func currentWeather(at coordinate: Coordinate) async throws(WeatherError) -> WeatherSnapshot {
        try result.get()
    }
}

private struct StubLocation: LocationProviding {
    let result: Result<Coordinate, WeatherError>
    func currentCoordinate() async throws(WeatherError) -> Coordinate { try result.get() }
}

@Suite("WeatherService")
struct WeatherServiceTests {
    static let now = Date(timeIntervalSince1970: 1_800_000_000)
    static let reading = WeatherSnapshot(
        context: WeatherContext(temperatureC: 9, isRaining: true),
        observedAt: now.addingTimeInterval(-600),
        stationName: "Goerlitz"
    )
    static let goerlitz = Coordinate(latitude: 51.15, longitude: 14.99)

    private func makeStore() -> WeatherStore {
        WeatherStore(defaults: UserDefaults(suiteName: "WeatherServiceTests-\(UUID().uuidString)")!)
    }

    private func makeService(
        store: WeatherStore,
        fetch: Result<WeatherSnapshot, WeatherError> = .success(reading),
        location: Result<Coordinate, WeatherError> = .success(goerlitz),
        now: Date = now
    ) -> WeatherService {
        WeatherService(
            fetcher: StubFetcher(result: fetch),
            location: StubLocation(result: location),
            store: store,
            now: { now }
        )
    }

    @Test("Switched off: no request, status off")
    func off() async {
        let store = makeStore()
        store.settings = WeatherSettings(isEnabled: false)
        let service = makeService(store: store)
        #expect(service.initialStatus() == .off)
        #expect(await service.refresh() == .off)
    }

    @Test("Success returns current weather and caches it")
    func success() async {
        let store = makeStore()
        let service = makeService(store: store)
        #expect(service.initialStatus() == .loading)
        #expect(await service.refresh() == .current(Self.reading))
        #expect(service.initialStatus() == .current(Self.reading))
    }

    @Test("Offline with a cached reading shows it as stale")
    func offlineWithCache() async {
        let store = makeStore()
        _ = await makeService(store: store).refresh()
        let offline = makeService(store: store, fetch: .failure(.offline))
        #expect(await offline.refresh() == .stale(Self.reading, .offline))
    }

    @Test("Location denied without cache is unavailable, engine gets no weather")
    func deniedNoCache() async {
        let status = await makeService(store: makeStore(), location: .failure(.locationDenied)).refresh()
        #expect(status == .unavailable(.locationDenied))
        #expect(status.context == nil)
    }

    @Test("Manual place skips CoreLocation")
    func manualPlace() async {
        let store = makeStore()
        store.settings = WeatherSettings(location: .manual(ManualPlace(name: "Zittau", coordinate: Self.goerlitz)))
        let service = makeService(store: store, location: .failure(.locationDenied))
        #expect(await service.refresh() == .current(Self.reading))
    }

    @Test("A cached reading for another place is not reused")
    func cacheIsPerPlace() async {
        let store = makeStore()
        _ = await makeService(store: store).refresh()
        store.settings = WeatherSettings(location: .manual(ManualPlace(name: "Berlin", coordinate: Coordinate(latitude: 52.52, longitude: 13.4))))
        let service = makeService(store: store, fetch: .failure(.offline))
        #expect(await service.refresh() == .unavailable(.offline))
    }

    @Test("Readings older than a day are not shown")
    func tooOld() async {
        let store = makeStore()
        _ = await makeService(store: store).refresh()
        let tomorrow = makeService(store: store, fetch: .failure(.offline), now: Self.now.addingTimeInterval(2 * 24 * 3600))
        #expect(tomorrow.initialStatus() == .loading)
        #expect(await tomorrow.refresh() == .unavailable(.offline))
    }
}

@Suite("PausableDeadline")
struct PausableDeadlineTests {
    @Test("Expires after the timeout when not paused")
    func expires() async throws {
        let deadline = PausableDeadline(timeout: .milliseconds(30), tick: .milliseconds(10))
        try await deadline.wait()
    }

    @Test("Does not expire while paused (permission prompt open)")
    func paused() async throws {
        let deadline = PausableDeadline(timeout: .milliseconds(30), tick: .milliseconds(10))
        deadline.setPaused(true)
        let waiter = Task { try await deadline.wait() }
        try await Task.sleep(for: .milliseconds(150))
        // Still waiting after 5× the timeout, so cancelling ends it with CancellationError.
        waiter.cancel()
        await #expect(throws: CancellationError.self) { try await waiter.value }
    }

    @Test("Resumes counting after the pause")
    func resumes() async throws {
        let deadline = PausableDeadline(timeout: .milliseconds(30), tick: .milliseconds(10))
        deadline.setPaused(true)
        let waiter = Task { try await deadline.wait() }
        try await Task.sleep(for: .milliseconds(50))
        deadline.setPaused(false)
        try await waiter.value
    }
}
