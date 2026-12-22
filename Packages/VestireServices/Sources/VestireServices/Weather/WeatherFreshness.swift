import Foundation

/// When a weather reading counts as outdated, and when Heute asks for a new one (Beleg D3).
/// The clock is always passed in, so the rules can be tested.
public enum WeatherFreshness {
    /// A reading older than this is shown with "veraltet".
    public static let outdatedAfter: TimeInterval = 3 * 60 * 60
    /// Coming back to the app (or to Heute) loads new weather only after this long.
    public static let refreshAfter: TimeInterval = 30 * 60

    /// Outdated: older than three hours, or the last request failed because the iPhone is offline.
    public static func isOutdated(observedAt: Date, failure: WeatherError?, now: Date) -> Bool {
        now.timeIntervalSince(observedAt) > outdatedAfter || failure == .offline
    }

    /// Whether Heute should load the weather again without being asked to.
    /// - Parameter lastSuccess: when the last request in this app session succeeded; `nil` if none did yet
    ///   (first launch, or every request failed). Then it always tries again.
    public static func shouldRefresh(lastSuccess: Date?, now: Date) -> Bool {
        guard let lastSuccess else { return true }
        return now.timeIntervalSince(lastSuccess) >= refreshAfter
    }

    /// Whether a request of this app session has ended today, successful or not. Before that, Heute may show an
    /// outfit for yesterday's reading, which must not become the outfit that is kept all day.
    public static func isAnswered(lastAnswer: Date?, now: Date, calendar: Calendar = .current) -> Bool {
        lastAnswer.map { calendar.isDate($0, inSameDayAs: now) } ?? false
    }
}

extension WeatherStatus {
    /// The time of the shown reading, if one is shown.
    public var observedAt: Date? {
        switch self {
        case .current(let snapshot), .stale(let snapshot, _): snapshot.observedAt
        case .off, .loading, .unavailable: nil
        }
    }

    /// Whether the shown reading must be marked "veraltet".
    public func isOutdated(now: Date) -> Bool {
        switch self {
        case .current(let snapshot):
            WeatherFreshness.isOutdated(observedAt: snapshot.observedAt, failure: nil, now: now)
        case .stale(let snapshot, let error):
            WeatherFreshness.isOutdated(observedAt: snapshot.observedAt, failure: error, now: now)
        case .off, .loading, .unavailable:
            false
        }
    }
}
