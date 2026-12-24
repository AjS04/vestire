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
        #expect(snapshot.context.isSnowing)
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

    /// Snow, sleet, rain and dry: what the card shows and what the engine gets (P-03).
    /// `current_weather_snow`, `_dry` and `_rain_condition_only` are recorded Bright Sky responses;
    /// `_sleet_condition_only` is the snow response with condition "sleet" and no precipitation values.
    @Test("Snow and sleet are snow, and both still count as rain for the jacket", arguments: [
        ("current_weather_snow", true, true),
        ("current_weather_sleet_condition_only", true, true),
        ("current_weather_rain_condition_only", true, false),
        ("current_weather_dry", false, false),
    ])
    func precipitationKind(file: String, isRaining: Bool, isSnowing: Bool) throws {
        let context = try BrightSkyCurrentWeatherResponse.decode(from: fixture(file)).snapshot().context
        #expect(context.isRaining == isRaining)
        #expect(context.isSnowing == isSnowing)
        #expect(context.precipitationLabel == (isSnowing ? "Schnee" : "Regen"))
    }

    @Test("Condition 'snow' alone is snow and wet, even without precipitation values")
    func snowConditionOnly() throws {
        for condition in BrightSkyCurrentWeatherResponse.snowConditions {
            #expect(BrightSkyCurrentWeatherResponse.wetConditions.contains(condition))
        }
    }

    @Test("A reading cached before snow existed still decodes, as not snowing")
    func oldCache() throws {
        let json = Data(#"{"temperatureC": 3, "isRaining": true}"#.utf8)
        let context = try JSONDecoder().decode(WeatherContext.self, from: json)
        #expect(context == WeatherContext(temperatureC: 3, isRaining: true))
        #expect(!context.isSnowing)
        let roundTrip = try JSONDecoder().decode(WeatherContext.self, from: JSONEncoder().encode(WeatherContext(temperatureC: 0, isRaining: true, isSnowing: true)))
        #expect(roundTrip.isSnowing)
    }

    @Test("A forecast keeps the snow flag")
    func forecastKeepsSnow() {
        let snapshot = WeatherSnapshot(context: WeatherContext(temperatureC: 0, isRaining: true, isSnowing: true), observedAt: .now, stationName: nil)
        #expect(snapshot.withRain(startingAt: nil).context.isSnowing)
    }

    @Test("Missing temperature is an invalid response")
    func missingTemperature() throws {
        let response = try BrightSkyCurrentWeatherResponse.decode(from: fixture("current_weather_no_temperature"))
        #expect(throws: WeatherError.invalidResponse) { try response.snapshot() }
    }
}

@Suite("Bright Sky forecast")
struct BrightSkyForecastTests {
    private static func utc(_ string: String) -> Date { ISO8601DateFormatter().date(from: string)! }

    private static let gmt: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return calendar
    }()

    @Test("Real response: 16 hours, each shifted to the start of the hour it describes")
    func decoding() throws {
        let hours = try BrightSkyForecastResponse.decode(from: fixture("forecast_rain_afternoon")).rainHours
        #expect(hours.count == 16)
        #expect(hours.first == RainHour(start: Self.utc("2026-12-12T05:00:00Z"), precipitation: 0))
    }

    @Test("Real response: the 13:00 record is the first with rain, so it rains from 12:00")
    func firstRain() throws {
        let hours = try BrightSkyForecastResponse.decode(from: fixture("forecast_rain_afternoon")).rainHours
        let first = RainForecast.firstRain(in: hours, now: Self.utc("2026-12-12T07:30:00Z"), calendar: Self.gmt)
        #expect(first == Self.utc("2026-12-12T12:00:00Z"))
    }

    @Test("Hours without a precipitation value are skipped")
    func missingValue() throws {
        let data = Data(#"{"weather":[{"timestamp":"2026-12-12T13:00:00+00:00","precipitation":null}]}"#.utf8)
        #expect(try BrightSkyForecastResponse.decode(from: data).rainHours.isEmpty)
    }
}

@Suite("Bright Sky client")
struct BrightSkyClientTests {
    @Test("Request only contains a coordinate rounded to one decimal")
    func coarseURL() {
        let url = BrightSkyClient().requestURL(for: Coordinate(latitude: 51.15234, longitude: 14.98761))
        #expect(url.absoluteString == "https://api.brightsky.dev/current_weather?lat=51.2&lon=15.0")
    }

    @Test("Forecast request: same coarse coordinate, only the rest of the day")
    func forecastURL() {
        let url = BrightSkyClient().forecastURL(
            for: Coordinate(latitude: 51.15234, longitude: 14.98761),
            from: Date(timeIntervalSince1970: 1_800_000_000),
            to: Date(timeIntervalSince1970: 1_800_000_000 + 12 * 3600)
        )
        #expect(url.absoluteString == "https://api.brightsky.dev/weather?lat=51.2&lon=15.0&date=2027-01-15T08:00:00Z&last_date=2027-01-15T20:00:00Z")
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
    var forecast: Result<[RainHour], WeatherError> = .success([])
    func currentWeather(at coordinate: Coordinate) async throws(WeatherError) -> WeatherSnapshot {
        try result.get()
    }
    func hourlyRain(at coordinate: Coordinate, now: Date) async throws(WeatherError) -> [RainHour] {
        try forecast.get()
    }
}

private struct StubLocation: LocationProviding {
    let result: Result<Coordinate, WeatherError>
    var authorization: LocationAuthorization { .allowed }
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
        forecast: Result<[RainHour], WeatherError> = .success([]),
        location: Result<Coordinate, WeatherError> = .success(goerlitz),
        now: Date = now
    ) -> WeatherService {
        WeatherService(
            fetcher: StubFetcher(result: fetch, forecast: forecast),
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

    /// The running hour, so the test doesn't depend on the machine's time zone.
    static let rain = RainHour(start: now, precipitation: 0.4)

    @Test("The forecast's first rain hour ends up in the reading and in the cache")
    func forecast() async {
        let store = makeStore()
        let status = await makeService(store: store, forecast: .success([Self.rain])).refresh()
        #expect(status.context?.rainStartsAt == Self.rain.start)
        #expect(status.context?.temperatureC == 9)
        let offline = makeService(store: store, fetch: .failure(.offline), forecast: .failure(.offline))
        #expect(await offline.refresh().context?.rainStartsAt == Self.rain.start)
    }

    @Test("Forecast fails: the current weather still shows, without rain hour")
    func forecastFails() async {
        let status = await makeService(store: makeStore(), forecast: .failure(.timedOut)).refresh()
        #expect(status == .current(Self.reading))
    }

    @Test("Forecast fails later on: the last known rain hour is kept")
    func forecastKeepsLastKnown() async {
        let store = makeStore()
        _ = await makeService(store: store, forecast: .success([Self.rain])).refresh()
        let status = await makeService(store: store, forecast: .failure(.offline)).refresh()
        #expect(status == .current(Self.reading.withRain(startingAt: Self.rain.start)))
    }

    @Test("A new forecast without rain clears the old rain hour")
    func forecastClears() async {
        let store = makeStore()
        _ = await makeService(store: store, forecast: .success([Self.rain])).refresh()
        #expect(await makeService(store: store).refresh() == .current(Self.reading))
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

@Suite("Weather freshness (Beleg D3)")
struct WeatherFreshnessTests {
    static let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func reading(ageHours: Double) -> WeatherSnapshot {
        WeatherSnapshot(
            context: WeatherContext(temperatureC: 9, isRaining: false),
            observedAt: Self.now.addingTimeInterval(-ageHours * 3600), stationName: "Goerlitz"
        )
    }

    @Test("Outdated after more than three hours")
    func threeHours() {
        let exactly = Self.now.addingTimeInterval(-3 * 3600)
        #expect(!WeatherFreshness.isOutdated(observedAt: exactly, failure: nil, now: Self.now))
        #expect(WeatherFreshness.isOutdated(observedAt: exactly.addingTimeInterval(-1), failure: nil, now: Self.now))
    }

    @Test("A request that failed offline marks even a recent reading outdated; other failures don't")
    func offline() {
        let recent = Self.now.addingTimeInterval(-600)
        #expect(WeatherFreshness.isOutdated(observedAt: recent, failure: .offline, now: Self.now))
        #expect(!WeatherFreshness.isOutdated(observedAt: recent, failure: .timedOut, now: Self.now))
        #expect(!WeatherFreshness.isOutdated(observedAt: recent, failure: .invalidResponse, now: Self.now))
    }

    @Test("Each status: only shown readings can be outdated")
    func status() {
        #expect(!WeatherStatus.current(reading(ageHours: 1)).isOutdated(now: Self.now))
        #expect(WeatherStatus.current(reading(ageHours: 4)).isOutdated(now: Self.now))
        #expect(WeatherStatus.stale(reading(ageHours: 1), .offline).isOutdated(now: Self.now))
        #expect(!WeatherStatus.stale(reading(ageHours: 1), .timedOut).isOutdated(now: Self.now))
        #expect(!WeatherStatus.loading.isOutdated(now: Self.now))
        #expect(!WeatherStatus.off.isOutdated(now: Self.now))
        #expect(!WeatherStatus.unavailable(.offline).isOutdated(now: Self.now))
        #expect(WeatherStatus.stale(reading(ageHours: 4), .timedOut).observedAt == reading(ageHours: 4).observedAt)
        #expect(WeatherStatus.unavailable(.offline).observedAt == nil)
    }

    @Test("Refresh on launch, then again only after 30 minutes")
    func refreshAfter() {
        #expect(WeatherFreshness.shouldRefresh(lastSuccess: nil, now: Self.now))
        #expect(!WeatherFreshness.shouldRefresh(lastSuccess: Self.now.addingTimeInterval(-29 * 60 - 59), now: Self.now))
        #expect(WeatherFreshness.shouldRefresh(lastSuccess: Self.now.addingTimeInterval(-30 * 60), now: Self.now))
    }

    @Test("The outfit is kept only once the weather request of the same day has ended")
    func answeredToday() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        let morning = calendar.date(from: DateComponents(year: 2026, month: 4, day: 14, hour: 7))!
        func answered(_ last: Date?) -> Bool { WeatherFreshness.isAnswered(lastAnswer: last, now: morning, calendar: calendar) }
        #expect(!answered(nil))
        #expect(!answered(morning.addingTimeInterval(-8 * 3600)))
        #expect(answered(morning.addingTimeInterval(-6 * 3600)))
        #expect(answered(morning))
    }

    @Test("A cached reading from 4 hours ago is shown at launch, marked outdated")
    func cachedAtLaunch() async {
        let store = WeatherStore(defaults: UserDefaults(suiteName: "WeatherFreshnessTests-\(UUID().uuidString)")!)
        let old = reading(ageHours: 0)
        let fetchNow = WeatherService(
            fetcher: StubFetcher(result: .success(old)), location: StubLocation(result: .success(WeatherServiceTests.goerlitz)),
            store: store, now: { Self.now }
        )
        _ = await fetchNow.refresh()
        let later = Self.now.addingTimeInterval(4 * 3600)
        let launch = WeatherService(
            fetcher: StubFetcher(result: .failure(.offline)), location: StubLocation(result: .success(WeatherServiceTests.goerlitz)),
            store: store, now: { later }
        )
        let status = launch.initialStatus()
        #expect(status == .current(old))
        #expect(status.isOutdated(now: later))
        #expect(await launch.refresh() == .stale(old, .offline))
    }

    @Test("The cache is deleted by \"Alle App-Daten löschen\"")
    func cacheRegistered() {
        #expect(AppDefaults.allKeys.contains(WeatherStore.cacheKey))
        #expect(AppDefaults.allKeys.contains(WeatherStore.settingsKey))
    }
}

@Suite("City search input (Beleg P6)")
struct PlaceQueryTests {
    @Test("At least two letters, spaces don't count")
    func minimum() {
        #expect(PlaceQuery.validationError("") == "Gib mindestens 2 Buchstaben ein.")
        #expect(PlaceQuery.validationError(" G ") == "Gib mindestens 2 Buchstaben ein.")
        #expect(PlaceQuery.validationError("Gö") == nil)
    }

    @Test("Nothing found and a failed search say different things")
    func messages() {
        #expect(PlaceQuery.message(for: .found) == nil)
        #expect(PlaceQuery.message(for: .nothingFound)?.contains("Schreibweise") == true)
        #expect(PlaceQuery.message(for: .failed)?.contains("Verbindung") == true)
    }
}
