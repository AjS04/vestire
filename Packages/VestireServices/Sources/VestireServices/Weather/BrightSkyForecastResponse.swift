import Foundation
import VestireCore

/// The part of Bright Sky's `/weather` response that Vestire uses: one record per hour,
/// observed or forecast.
struct BrightSkyForecastResponse: Decodable, Sendable {
    struct Record: Decodable, Sendable {
        let timestamp: Date
        /// Total precipitation of the 60 minutes *before* `timestamp`, in mm.
        let precipitation: Double?
    }

    let weather: [Record]

    static func decode(from data: Data) throws -> BrightSkyForecastResponse {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode(Self.self, from: data)
    }

    /// Shifts each record to the start of the hour it describes: the 16:00 record is the rain
    /// between 15:00 and 16:00, so it reads "ab 15 Uhr". Records without a value are skipped.
    var rainHours: [RainHour] {
        weather.compactMap { record in
            record.precipitation.map {
                RainHour(start: record.timestamp.addingTimeInterval(-RainHour.duration), precipitation: $0)
            }
        }
    }
}
