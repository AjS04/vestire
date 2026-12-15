import Foundation
import Observation
import VestireCore
import VestireServices

/// Shared calendar state for Heute, Profil, Datenschutz and the onboarding (P-04). Injected via
/// `.environment`. Events are read only while the calendar is connected, kept in memory for today and
/// never stored or logged.
@MainActor
@Observable
final class CalendarModel {
    private(set) var authorization: CalendarAuthorization
    private(set) var settings: CalendarSettings
    /// The device's calendars; empty without access.
    private(set) var calendars: [CalendarInfo] = []
    /// Today's events from the selected calendars, sorted. Empty unless connected.
    private(set) var todayEvents: [DayEvent] = []

    private let source: any CalendarSource
    private let store: CalendarStore

    init(source: any CalendarSource = EventKitCalendarSource(), store: CalendarStore = CalendarStore()) {
        self.source = source
        self.store = store
        authorization = source.authorization
        settings = store.settings
        refresh()
    }

    #if DEBUG
    static func preview(
        _ source: any CalendarSource = PreviewCalendarSource(), settings: CalendarSettings = CalendarSettings()
    ) -> CalendarModel {
        let store = CalendarStore(defaults: UserDefaults(suiteName: "CalendarModel.preview.\(UUID().uuidString)")!)
        store.settings = settings
        return CalendarModel(source: source, store: store)
    }

    /// Connected to "Arbeit" and "Privat", with two events later today.
    static func previewConnected() -> CalendarModel {
        preview(settings: CalendarSettings(isConnected: true, selectedIDs: ["arbeit", "privat"]))
    }
    #endif

    /// What Profil, Datenschutz and Heute say about the calendar (P-02).
    var permission: PermissionStatus.Calendar {
        PermissionStatus.Calendar(
            authorization: authorization, isConnected: settings.isConnected,
            selectedCount: settings.selected(in: calendars).count
        )
    }

    /// The next two events for the "Dein Tag" card.
    func upcoming(now: Date = .now) -> [DayEvent] { DayEvents.upcoming(todayEvents, now: now) }

    /// The event that explains today's outfit (`OutfitRequest.occasion`).
    func occasion(now: Date = .now) -> String? { DayEvents.occasion(in: todayEvents, now: now) }

    /// The event behind `occasion`.
    func occasionEvent(now: Date = .now) -> DayEvent? { DayEvents.occasionEvent(in: todayEvents, now: now) }

    // MARK: - Actions

    /// "Ausgewählte Kalender verbinden": asks iOS for read access the first time. Returns `false` when
    /// access is refused, so the caller can show "Kein Kalenderzugriff" (Flow-24a).
    @discardableResult
    func connect() async -> Bool {
        authorization = await source.requestAccess()
        guard authorization == .allowed else {
            refresh()
            return false
        }
        calendars = source.calendars()
        update { $0.connect(available: calendars) }
        return true
    }

    /// "Ohne Kalender fortfahren" / "Ohne Kalender weiter". Keeps the choice of calendars for later.
    func disconnect() {
        update { $0.isConnected = false }
    }

    func toggle(_ calendar: CalendarInfo) {
        update { $0.toggle(calendar.id) }
    }

    /// Reads the permission, the calendars and today's events again. Call when the app becomes active.
    func refresh(now: Date = .now) {
        authorization = source.authorization
        calendars = source.calendars()
        guard permission.readsEvents else {
            todayEvents = []
            return
        }
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: now)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? now
        let events = source.events(from: start, to: end, in: settings.selectedIDs)
        todayEvents = DayEvents.today(events, selectedCalendars: settings.selectedIDs, on: now, calendar: calendar)
    }

    private func update(_ change: (inout CalendarSettings) -> Void) {
        var new = settings
        change(&new)
        guard new != settings else { return }
        settings = new
        store.settings = new
        refresh()
    }
}

#if DEBUG
/// Fixed calendars and events for previews and UI tests: "Arbeit", "Privat" and "Geburtstage" with two
/// events later today. Uses the real permission unless `authorization` is given, so UI tests go through
/// the iOS prompt.
struct PreviewCalendarSource: CalendarSource {
    var fixedAuthorization: CalendarAuthorization? = .allowed
    private let system = EventKitCalendarSource()

    init(authorization: CalendarAuthorization? = .allowed) {
        fixedAuthorization = authorization
    }

    var authorization: CalendarAuthorization { fixedAuthorization ?? system.authorization }

    func requestAccess() async -> CalendarAuthorization {
        if let fixedAuthorization { return fixedAuthorization }
        return await system.requestAccess()
    }

    func calendars() -> [CalendarInfo] {
        guard authorization == .allowed else { return [] }
        return [
            CalendarInfo(id: "arbeit", title: "Arbeit", isBirthdays: false),
            CalendarInfo(id: "privat", title: "Privat", isBirthdays: false),
            CalendarInfo(id: "geburtstage", title: "Geburtstage", isBirthdays: true),
        ]
    }

    func events(from start: Date, to end: Date, in calendarIDs: Set<String>) -> [DayEvent] {
        guard authorization == .allowed else { return [] }
        let calendar = Calendar.current
        // Later today, so they are still upcoming whenever the tests run; at night they move closer to midnight.
        let now = Date.now
        let latest = calendar.date(byAdding: .minute, value: -50, to: end) ?? end
        let first = min(calendar.date(byAdding: .minute, value: 30, to: now) ?? now, latest)
        let second = min(calendar.date(byAdding: .minute, value: 40, to: first) ?? first, latest.addingTimeInterval(20 * 60))
        let all = [
            DayEvent(title: "Team-Meeting", start: first, end: first.addingTimeInterval(30 * 60),
                     calendarID: "arbeit", calendarTitle: "Arbeit", isAllDay: false),
            DayEvent(title: "Abendessen", start: second, end: second.addingTimeInterval(30 * 60),
                     calendarID: "privat", calendarTitle: "Privat", isAllDay: false),
            DayEvent(title: "Geburtstag Ana", start: start, end: end,
                     calendarID: "geburtstage", calendarTitle: "Geburtstage", isAllDay: true),
        ]
        return all.filter { calendarIDs.contains($0.calendarID) }
    }
}
#endif
