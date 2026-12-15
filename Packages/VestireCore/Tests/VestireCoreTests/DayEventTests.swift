import Foundation
import Testing
@testable import VestireCore

private let berlin: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
    return calendar
}()

/// 14 Dec 2026 in Berlin.
private func time(_ hour: Int, _ minute: Int = 0, day: Int = 14) -> Date {
    berlin.date(from: DateComponents(year: 2026, month: 12, day: day, hour: hour, minute: minute))!
}

private func event(
    _ title: String, _ start: Date, hours: Double = 1, calendar: String = "arbeit", allDay: Bool = false
) -> DayEvent {
    DayEvent(
        title: title, start: start, end: start.addingTimeInterval(hours * 3600),
        calendarID: calendar, calendarTitle: calendar.capitalized, isAllDay: allDay
    )
}

@Suite("Calendar events of the day (P-04)")
struct DayEventTests {
    @Test("Only events from the selected calendars")
    func selectedCalendars() {
        let events = [
            event("Team-Meeting", time(9, 30), calendar: "arbeit"),
            event("Abendessen", time(18), calendar: "privat"),
            event("Geburtstag Ana", time(0), hours: 24, calendar: "geburtstage", allDay: true),
        ]
        let today = DayEvents.today(events, selectedCalendars: ["arbeit", "privat"], on: time(8), calendar: berlin)
        #expect(today.map(\.title) == ["Team-Meeting", "Abendessen"])
        #expect(DayEvents.today(events, selectedCalendars: [], on: time(8), calendar: berlin).isEmpty)
    }

    @Test("Today ends at midnight in Berlin, not in UTC")
    func berlinDayBoundary() {
        // 00:30 in Berlin is still 23:30 of the day before in UTC.
        let late = event("Spätschicht", time(23, 30), hours: 0.5)
        let early = event("Frühsport", time(0, 30, day: 15))
        let yesterday = event("Gestern", time(22, day: 13))
        let events = [late, early, yesterday]
        #expect(DayEvents.today(events, selectedCalendars: ["arbeit"], on: time(8), calendar: berlin).map(\.title) == ["Spätschicht"])
        #expect(DayEvents.today(events, selectedCalendars: ["arbeit"], on: time(8, day: 15), calendar: berlin).map(\.title) == ["Frühsport"])
    }

    @Test("An event that started yesterday and runs into today counts for today")
    func overlapsMidnight() {
        let night = event("Nachtzug", time(22, day: 13), hours: 4)
        #expect(DayEvents.today([night], selectedCalendars: ["arbeit"], on: time(8), calendar: berlin).map(\.title) == ["Nachtzug"])
    }

    @Test("Sorted by start, all-day events after the timed ones")
    func order() {
        let events = [
            event("Abendessen", time(18)),
            event("Urlaub", time(0), hours: 24, allDay: true),
            event("Team-Meeting", time(9, 30)),
        ]
        let today = DayEvents.today(events, selectedCalendars: ["arbeit"], on: time(8), calendar: berlin)
        #expect(today.map(\.title) == ["Team-Meeting", "Abendessen", "Urlaub"])
    }

    @Test("Heute shows the next two events that haven't ended yet")
    func upcoming() {
        let events = [
            event("Frühstück", time(7)),
            event("Team-Meeting", time(9, 30)),
            event("Mittag", time(12)),
            event("Abendessen", time(18)),
        ]
        #expect(DayEvents.upcoming(events, now: time(9, 45)).map(\.title) == ["Team-Meeting", "Mittag"])
        #expect(DayEvents.upcoming(events, now: time(20)).isEmpty)
    }

    @Test("The occasion is the next event that hasn't started yet")
    func occasionUpcoming() {
        let events = [event("Team-Meeting", time(9, 30)), event("Abendessen", time(18))]
        #expect(DayEvents.occasion(in: events, now: time(8)) == "Team-Meeting")
        #expect(DayEvents.occasion(in: events, now: time(10)) == "Abendessen")
    }

    @Test("When everything has started, the occasion is the first event of the day")
    func occasionFirst() {
        let events = [event("Team-Meeting", time(9, 30)), event("Abendessen", time(18))]
        #expect(DayEvents.occasion(in: events, now: time(21)) == "Team-Meeting")
    }

    @Test("All-day events are an occasion only when there is no timed event")
    func occasionAllDay() {
        let holiday = event("Urlaub", time(0), hours: 24, allDay: true)
        #expect(DayEvents.occasion(in: [holiday, event("Abendessen", time(18))], now: time(8)) == "Abendessen")
        #expect(DayEvents.occasion(in: [holiday], now: time(8)) == "Urlaub")
    }

    @Test("No events, or only untitled ones, means no occasion")
    func noOccasion() {
        #expect(DayEvents.occasion(in: [], now: time(8)) == nil)
        #expect(DayEvents.occasion(in: [event("  ", time(9))], now: time(8)) == nil)
    }

    @Test("Time label is 24-hour, all-day events say so")
    func timeLabel() {
        #expect(event("Team-Meeting", time(9, 30)).timeLabel(calendar: berlin) == "09:30")
        #expect(event("Urlaub", time(0), hours: 24, allDay: true).timeLabel(calendar: berlin) == "Ganztägig")
    }
}
