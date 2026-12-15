import Foundation

/// A calendar event of today, as far as Vestire needs it (P-04): when it starts and ends, its title and
/// its calendar. Nothing else is read from the calendar. Stays in memory and is never stored.
public struct DayEvent: Hashable, Sendable {
    public let title: String
    public let start: Date
    public let end: Date
    public let calendarID: String
    public let calendarTitle: String
    public let isAllDay: Bool

    public init(title: String, start: Date, end: Date, calendarID: String, calendarTitle: String, isAllDay: Bool) {
        self.title = title
        self.start = start
        self.end = end
        self.calendarID = calendarID
        self.calendarTitle = calendarTitle
        self.isAllDay = isAllDay
    }

    /// "09:30", or "Ganztägig".
    public func timeLabel(calendar: Calendar = .current) -> String {
        if isAllDay { return "Ganztägig" }
        let parts = calendar.dateComponents([.hour, .minute], from: start)
        return String(format: "%02d:%02d", parts.hour ?? 0, parts.minute ?? 0)
    }
}

/// Picks the events Vestire shows and uses. Pure functions, so the day boundary and the choice are testable.
public enum DayEvents {
    /// Events of the selected calendars that take place on the day of `date` in `calendar`'s time zone,
    /// sorted by start; all-day events last.
    public static func today(
        _ events: [DayEvent], selectedCalendars: Set<String>, on date: Date, calendar: Calendar = .current
    ) -> [DayEvent] {
        let start = calendar.startOfDay(for: date)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return [] }
        return events
            .filter { selectedCalendars.contains($0.calendarID) && $0.start < end && $0.end > start }
            .sorted { ($0.isAllDay ? 1 : 0, $0.start, $0.title) < ($1.isAllDay ? 1 : 0, $1.start, $1.title) }
    }

    /// The next events for the "Dein Tag" card: those that haven't ended yet, in the order of `today`.
    public static func upcoming(_ today: [DayEvent], now: Date, limit: Int = 2) -> [DayEvent] {
        Array(today.filter { $0.end > now }.prefix(limit))
    }

    /// Title of the most relevant event for the outfit: the next timed event that hasn't started yet,
    /// otherwise the first timed event of the day, otherwise the first all-day event.
    /// Only explains the outfit; items have no formality in v1, so it never changes the choice.
    public static func occasion(in today: [DayEvent], now: Date) -> String? {
        occasionEvent(in: today, now: now)?.title.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// The event behind `occasion`, for the event card on Outfitdetail.
    public static func occasionEvent(in today: [DayEvent], now: Date) -> DayEvent? {
        let titled = today.filter { !$0.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
        let timed = titled.filter { !$0.isAllDay }
        return timed.first { $0.start >= now } ?? timed.first ?? titled.first
    }
}
