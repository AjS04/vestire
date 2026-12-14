import Foundation
import VestireCore

/// Combines location, Bright Sky and the on-device cache into a `WeatherStatus` for Heute.
/// Never throws: on any failure it falls back to the last known reading, so the outfit always works.
public struct WeatherService: Sendable {
    /// Older readings are not shown even as "last known", they would mislead the suggestion.
    public static let maxStaleAge: TimeInterval = 24 * 60 * 60

    private let fetcher: any WeatherFetching
    private let location: any LocationProviding
    private let store: WeatherStore
    private let now: @Sendable () -> Date

    public init(
        fetcher: any WeatherFetching = BrightSkyClient(),
        location: any LocationProviding = CoreLocationProvider(),
        store: WeatherStore = WeatherStore(),
        now: @escaping @Sendable () -> Date = { .now }
    ) {
        self.fetcher = fetcher
        self.location = location
        self.store = store
        self.now = now
    }

    public var settings: WeatherSettings { store.settings }

    public var locationAuthorization: LocationAuthorization { location.authorization }

    /// What to show immediately, before any network request.
    public func initialStatus() -> WeatherStatus {
        let settings = store.settings
        guard settings.isEnabled else { return .off }
        if let snapshot = usableCache(for: settings) { return .current(snapshot) }
        return .loading
    }

    /// Loads fresh weather; on failure returns the cached reading with the reason.
    public func refresh() async -> WeatherStatus {
        let settings = store.settings
        guard settings.isEnabled else { return .off }
        do throws(WeatherError) {
            let coordinate: Coordinate
            switch settings.location {
            case .manual(let place): coordinate = place.coordinate
            case .approximate: coordinate = try await location.currentCoordinate()
            }
            // Both at once, so the forecast doesn't make Heute wait longer.
            async let forecast = rainStart(at: coordinate, settings: settings)
            let snapshot = try await fetcher.currentWeather(at: coordinate).withRain(startingAt: forecast)
            // Nothing may be stored any more once the app deletes its data.
            guard !Task.isCancelled else { return .current(snapshot) }
            store.cache(snapshot, for: settings)
            return .current(snapshot)
        } catch {
            if let cached = usableCache(for: settings) { return .stale(cached, error) }
            return .unavailable(error)
        }
    }

    /// First rainy hour of the rest of today. The forecast is optional: if it can't be loaded, the
    /// last known one for this place is kept (`WeatherContext.laterRain` ignores it on other days).
    private func rainStart(at coordinate: Coordinate, settings: WeatherSettings) async -> Date? {
        let now = now()
        do {
            return RainForecast.firstRain(in: try await fetcher.hourlyRain(at: coordinate, now: now), now: now)
        } catch {
            return usableCache(for: settings)?.context.rainStartsAt
        }
    }

    private func usableCache(for settings: WeatherSettings) -> WeatherSnapshot? {
        guard let snapshot = store.cachedSnapshot(for: settings),
              now().timeIntervalSince(snapshot.observedAt) <= Self.maxStaleAge else { return nil }
        return snapshot
    }
}
