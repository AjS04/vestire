import Foundation
import VestireCore

/// The part of Bright Sky's `/current_weather` response that Vestire uses.
/// Docs: https://brightsky.dev/docs/#/operations/getCurrentWeather
struct BrightSkyCurrentWeatherResponse: Decodable, Sendable {
    struct Weather: Decodable, Sendable {
        let timestamp: Date
        let condition: String?
        let temperature: Double?
        let precipitation10: Double?
        let precipitation30: Double?
        let precipitation60: Double?

        enum CodingKeys: String, CodingKey {
            case timestamp, condition, temperature
            case precipitation10 = "precipitation_10"
            case precipitation30 = "precipitation_30"
            case precipitation60 = "precipitation_60"
        }
    }

    struct Source: Decodable, Sendable {
        let id: Int
        let stationName: String?

        enum CodingKeys: String, CodingKey {
            case id
            case stationName = "station_name"
        }
    }

    let weather: Weather
    let sources: [Source]

    static func decode(from data: Data) throws -> BrightSkyCurrentWeatherResponse {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(Self.self, from: data)
    }

    /// Conditions that make a rain jacket sensible. Snow counts too: for the outfit it is like rain.
    static let wetConditions: Set<String> = ["rain", "sleet", "snow", "hail", "thunderstorm"]
    /// Conditions shown as "Schnee" (Bright Sky: `snow`, and `sleet` for Schneeregen).
    static let snowConditions: Set<String> = ["snow", "sleet"]

    /// Reduces the response to what the outfit engine needs.
    /// Rain = any precipitation in the last hour, or a wet condition; snow = a snow condition.
    func snapshot() throws(WeatherError) -> WeatherSnapshot {
        guard let temperature = weather.temperature else { throw .invalidResponse }
        let precipitation = [weather.precipitation60, weather.precipitation30, weather.precipitation10]
            .compactMap { $0 }
            .max() ?? 0
        let isWetCondition = weather.condition.map(Self.wetConditions.contains) ?? false
        let isSnowing = weather.condition.map(Self.snowConditions.contains) ?? false
        return WeatherSnapshot(
            context: WeatherContext(
                temperatureC: temperature, isRaining: precipitation > 0 || isWetCondition, isSnowing: isSnowing
            ),
            observedAt: weather.timestamp,
            stationName: sources.first?.stationName
        )
    }
}
