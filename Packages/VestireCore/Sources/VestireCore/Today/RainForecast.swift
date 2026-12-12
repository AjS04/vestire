import Foundation

/// Expected precipitation for one hour.
public struct RainHour: Hashable, Sendable {
    public static let duration: TimeInterval = 60 * 60

    public let start: Date
    /// Amount in mm within this hour.
    public let precipitation: Double

    public init(start: Date, precipitation: Double) {
        self.start = start
        self.precipitation = precipitation
    }
}

/// Finds the first rainy hour that still matters for today's outfit.
public enum RainForecast {
    /// Less than this is not worth a jacket (mm per hour).
    public static let minimumPrecipitation = 0.1
    /// Rain that starts at or after this hour no longer changes the outfit.
    public static let endHour = 22

    /// 22:00 on the day of `date`.
    public static func end(of date: Date, calendar: Calendar = .current) -> Date? {
        calendar.date(bySettingHour: endHour, minute: 0, second: 0, of: date)
    }

    /// Start of the first hour with rain between `now` and 22:00. The running hour counts,
    /// so at 14:20 rain between 14 and 15 o'clock gives 14:00.
    public static func firstRain(in hours: [RainHour], now: Date, calendar: Calendar = .current) -> Date? {
        guard let end = end(of: now, calendar: calendar) else { return nil }
        return hours
            .filter { $0.precipitation >= minimumPrecipitation }
            .map(\.start)
            .filter { $0.addingTimeInterval(RainHour.duration) > now && $0 < end }
            .min()
    }
}
