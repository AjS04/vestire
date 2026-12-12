import Foundation
import VestireCore

/// Fetches current weather and today's rain forecast for a coordinate.
public protocol WeatherFetching: Sendable {
    func currentWeather(at coordinate: Coordinate) async throws(WeatherError) -> WeatherSnapshot
    /// Hourly precipitation from `now` until the end of the forecast day (`RainForecast.endHour`).
    func hourlyRain(at coordinate: Coordinate, now: Date) async throws(WeatherError) -> [RainHour]
}

/// Bright Sky (DWD open data) client. No API key, no personal data — only a coarse coordinate.
public struct BrightSkyClient: WeatherFetching {
    public static let baseURL = URL(string: "https://api.brightsky.dev")!

    private let session: URLSession
    private let baseURL: URL

    /// - Parameter timeout: kept short so a slow network never holds up Heute for long.
    public init(baseURL: URL = BrightSkyClient.baseURL, timeout: TimeInterval = 8, session: URLSession? = nil) {
        self.baseURL = baseURL
        if let session {
            self.session = session
        } else {
            let configuration = URLSessionConfiguration.ephemeral
            configuration.timeoutIntervalForRequest = timeout
            configuration.timeoutIntervalForResource = timeout
            configuration.waitsForConnectivity = false
            self.session = URLSession(configuration: configuration)
        }
    }

    func requestURL(for coordinate: Coordinate) -> URL {
        let coarse = coordinate.coarsened
        return baseURL
            .appending(path: "current_weather")
            .appending(queryItems: [
                URLQueryItem(name: "lat", value: String(coarse.latitude)),
                URLQueryItem(name: "lon", value: String(coarse.longitude)),
            ])
    }

    /// Hourly values for the rest of today. Same coarse coordinate as the current weather.
    func forecastURL(for coordinate: Coordinate, from start: Date, to end: Date) -> URL {
        let coarse = coordinate.coarsened
        return baseURL
            .appending(path: "weather")
            .appending(queryItems: [
                URLQueryItem(name: "lat", value: String(coarse.latitude)),
                URLQueryItem(name: "lon", value: String(coarse.longitude)),
                URLQueryItem(name: "date", value: start.formatted(.iso8601)),
                URLQueryItem(name: "last_date", value: end.formatted(.iso8601)),
            ])
    }

    public func currentWeather(at coordinate: Coordinate) async throws(WeatherError) -> WeatherSnapshot {
        let data = try await load(requestURL(for: coordinate))
        do {
            return try BrightSkyCurrentWeatherResponse.decode(from: data).snapshot()
        } catch {
            throw .invalidResponse
        }
    }

    public func hourlyRain(at coordinate: Coordinate, now: Date) async throws(WeatherError) -> [RainHour] {
        // After the last hour of interest there is nothing left to ask for.
        guard let end = RainForecast.end(of: now), now < end else { return [] }
        let data = try await load(forecastURL(for: coordinate, from: now, to: end))
        do {
            return try BrightSkyForecastResponse.decode(from: data).rainHours
        } catch {
            throw .invalidResponse
        }
    }

    private func load(_ url: URL) async throws(WeatherError) -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch let error as URLError {
            throw Self.map(error)
        } catch {
            throw .offline
        }
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw .invalidResponse
        }
        return data
    }

    static func map(_ error: URLError) -> WeatherError {
        switch error.code {
        case .timedOut: .timedOut
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed,
             .internationalRoamingOff, .cannotFindHost, .cannotConnectToHost, .dnsLookupFailed:
            .offline
        default: .invalidResponse
        }
    }
}
