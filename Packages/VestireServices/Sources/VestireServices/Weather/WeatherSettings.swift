import Foundation

/// A place the user typed in Profil instead of sharing their location.
public struct ManualPlace: Codable, Hashable, Sendable {
    public let name: String
    public let coordinate: Coordinate

    public init(name: String, coordinate: Coordinate) {
        self.name = name
        self.coordinate = coordinate
    }
}

/// User choices for P-03. Stored on the device only.
public struct WeatherSettings: Codable, Hashable, Sendable {
    public enum LocationSource: Codable, Hashable, Sendable {
        /// Approximate location via CoreLocation (when in use).
        case approximate
        case manual(ManualPlace)
    }

    public var isEnabled: Bool
    public var location: LocationSource

    public init(isEnabled: Bool = true, location: LocationSource = .approximate) {
        self.isEnabled = isEnabled
        self.location = location
    }

    /// Identifies the place, so a cached reading for another place is never shown.
    var placeKey: String {
        switch location {
        case .approximate: "approximate"
        case .manual(let place): "manual:\(place.coordinate.coarsened.latitude),\(place.coordinate.coarsened.longitude)"
        }
    }
}

/// Persists `WeatherSettings` and the last good reading in `UserDefaults`.
public struct WeatherStore: @unchecked Sendable {
    // UserDefaults is thread-safe; it is just not annotated as Sendable.
    private let defaults: UserDefaults

    static let settingsKey = "weather.settings"
    static let cacheKey = "weather.lastSnapshot"
    static let keys = [settingsKey, cacheKey]

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var settings: WeatherSettings {
        get { read(WeatherSettings.self, forKey: Self.settingsKey) ?? WeatherSettings() }
        nonmutating set { write(newValue, forKey: Self.settingsKey) }
    }

    struct CachedSnapshot: Codable {
        let placeKey: String
        let snapshot: WeatherSnapshot
    }

    func cachedSnapshot(for settings: WeatherSettings) -> WeatherSnapshot? {
        guard let cached = read(CachedSnapshot.self, forKey: Self.cacheKey),
              cached.placeKey == settings.placeKey else { return nil }
        return cached.snapshot
    }

    func cache(_ snapshot: WeatherSnapshot, for settings: WeatherSettings) {
        write(CachedSnapshot(placeKey: settings.placeKey, snapshot: snapshot), forKey: Self.cacheKey)
    }

    private func read<T: Decodable>(_ type: T.Type, forKey key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }

    private func write<T: Encodable>(_ value: T, forKey key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        defaults.set(data, forKey: key)
    }
}

public extension WeatherSettings {
    /// True when the next weather request would show the iOS location prompt: weather is on, it uses
    /// the approximate location, and iOS has never asked. Leaving the onboarding before step 02 then
    /// switches weather off, so Heute never asks without the explanation of step 02 (Beleg D4).
    func wouldAskForLocation(authorization: LocationAuthorization) -> Bool {
        isEnabled && location == .approximate && authorization == .notDetermined
    }
}
