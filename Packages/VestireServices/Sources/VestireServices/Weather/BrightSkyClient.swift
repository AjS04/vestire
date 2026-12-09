import Foundation

/// Fetches current weather for a coordinate.
public protocol WeatherFetching: Sendable {
    func currentWeather(at coordinate: Coordinate) async throws(WeatherError) -> WeatherSnapshot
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

    public func currentWeather(at coordinate: Coordinate) async throws(WeatherError) -> WeatherSnapshot {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: requestURL(for: coordinate))
        } catch let error as URLError {
            throw Self.map(error)
        } catch {
            throw .offline
        }
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw .invalidResponse
        }
        do {
            return try BrightSkyCurrentWeatherResponse.decode(from: data).snapshot()
        } catch {
            throw .invalidResponse
        }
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
