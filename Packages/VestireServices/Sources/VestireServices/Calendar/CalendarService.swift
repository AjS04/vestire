import EventKit
import Foundation
import VestireCore

/// Whether Vestire may read the calendar, as iOS reports it.
public enum CalendarAuthorization: Hashable, Sendable {
    case notDetermined, allowed, denied

    /// Only full access lets Vestire read events. Write-only access (iOS 17+), a refusal and a
    /// restriction (e.g. Screen Time) all mean: no events.
    public init(_ status: EKAuthorizationStatus) {
        switch status {
        case .fullAccess: self = .allowed
        case .notDetermined: self = .notDetermined
        case .denied, .restricted, .writeOnly: self = .denied
        @unknown default: self = .denied
        }
    }
}

/// Where calendars and events come from. EventKit in the app; fixed data in previews and UI tests.
public protocol CalendarSource: Sendable {
    var authorization: CalendarAuthorization { get }
    /// Shows the iOS prompt the first time; afterwards returns the current answer.
    func requestAccess() async -> CalendarAuthorization
    func calendars() -> [CalendarInfo]
    /// Events between `start` and `end` from the given calendars only.
    func events(from start: Date, to end: Date, in calendarIDs: Set<String>) -> [DayEvent]
}

/// Reads the device's calendars with EventKit (P-04). Read-only: nothing here saves, changes or
/// removes an event or a calendar, and only start, end, title and calendar of an event are read.
/// `PrivacyAuditTests` checks that no other file uses EventKit and that nothing is written.
public final class EventKitCalendarSource: CalendarSource, @unchecked Sendable {
    // EKEventStore is thread-safe for reading; it is just not annotated as Sendable.
    private let store = EKEventStore()

    public init() {}

    public var authorization: CalendarAuthorization {
        CalendarAuthorization(EKEventStore.authorizationStatus(for: .event))
    }

    public func requestAccess() async -> CalendarAuthorization {
        if authorization == .notDetermined {
            _ = try? await store.requestFullAccessToEvents()
        }
        return authorization
    }

    public func calendars() -> [CalendarInfo] {
        guard authorization == .allowed else { return [] }
        return store.calendars(for: .event)
            .map { CalendarInfo(id: $0.calendarIdentifier, title: $0.title, isBirthdays: $0.type == .birthday) }
            .sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending }
    }

    public func events(from start: Date, to end: Date, in calendarIDs: Set<String>) -> [DayEvent] {
        guard authorization == .allowed, !calendarIDs.isEmpty else { return [] }
        let calendars = store.calendars(for: .event).filter { calendarIDs.contains($0.calendarIdentifier) }
        guard !calendars.isEmpty else { return [] }
        let predicate = store.predicateForEvents(withStart: start, end: end, calendars: calendars)
        return store.events(matching: predicate).map { event in
            DayEvent(
                title: event.title ?? "",
                start: event.startDate,
                end: event.endDate,
                calendarID: event.calendar.calendarIdentifier,
                calendarTitle: event.calendar.title,
                isAllDay: event.isAllDay
            )
        }
    }
}
