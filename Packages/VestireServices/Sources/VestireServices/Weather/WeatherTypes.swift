import Foundation
import VestireCore

/// One weather reading, with where and when it was observed.
public struct WeatherSnapshot: Codable, Hashable, Sendable {
    public let context: WeatherContext
    /// When the station measured it (from Bright Sky).
    public let observedAt: Date
    /// DWD station name, e.g. "Goerlitz". Shown so the user can see which place is used.
    public let stationName: String?

    public init(context: WeatherContext, observedAt: Date, stationName: String?) {
        self.context = context
        self.observedAt = observedAt
        self.stationName = stationName
    }
}

extension WeatherSnapshot {
    /// The same reading with a forecast added.
    func withRain(startingAt date: Date?) -> WeatherSnapshot {
        WeatherSnapshot(
            context: WeatherContext(
                temperatureC: context.temperatureC,
                isRaining: context.isRaining,
                rainStartsAt: date,
                isSnowing: context.isSnowing
            ),
            observedAt: observedAt,
            stationName: stationName
        )
    }
}

/// Why fresh weather could not be loaded.
public enum WeatherError: Error, Hashable, Sendable {
    case locationDenied
    case locationUnavailable
    case offline
    case timedOut
    case invalidResponse
}

/// A coordinate, already coarsened before it leaves the device.
public struct Coordinate: Codable, Hashable, Sendable {
    public let latitude: Double
    public let longitude: Double

    public init(latitude: Double, longitude: Double) {
        self.latitude = latitude
        self.longitude = longitude
    }

    /// Rounded to one decimal (≈ 10 km) so the weather request only reveals the city (P-02).
    public var coarsened: Coordinate {
        Coordinate(
            latitude: (latitude * 10).rounded() / 10,
            longitude: (longitude * 10).rounded() / 10
        )
    }
}

/// What Heute shows in the weather card and feeds into the engine.
public enum WeatherStatus: Hashable, Sendable {
    /// The user switched weather off in Profil.
    case off
    /// Nothing known yet; a request is running ("Wetter folgt").
    case loading
    case current(WeatherSnapshot)
    /// Last known reading, shown with a hint because refreshing failed.
    case stale(WeatherSnapshot, WeatherError)
    /// Nothing cached and refreshing failed.
    case unavailable(WeatherError)

    /// The weather the outfit engine should use, if any.
    public var context: WeatherContext? {
        switch self {
        case .current(let snapshot), .stale(let snapshot, _): snapshot.context
        case .off, .loading, .unavailable: nil
        }
    }
}
