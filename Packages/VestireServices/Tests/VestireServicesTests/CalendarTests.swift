import EventKit
import Foundation
import Testing
@testable import VestireServices

private func freshDefaults() -> UserDefaults {
    let name = "CalendarTests.\(UUID().uuidString)"
    let defaults = UserDefaults(suiteName: name)!
    defaults.removePersistentDomain(forName: name)
    return defaults
}

private let calendars = [
    CalendarInfo(id: "arbeit", title: "Arbeit", isBirthdays: false),
    CalendarInfo(id: "privat", title: "Privat", isBirthdays: false),
    CalendarInfo(id: "geburtstage", title: "Geburtstage", isBirthdays: true),
]

@Suite("Calendar selection (P-04)")
struct CalendarSettingsTests {
    @Test("Nothing is connected or selected at first")
    func initial() {
        let store = CalendarStore(defaults: freshDefaults())
        #expect(store.settings == CalendarSettings())
        #expect(!store.settings.isConnected)
        #expect(store.settings.selectedIDs.isEmpty)
    }

    @Test("The selection survives a relaunch")
    func persists() {
        let defaults = freshDefaults()
        CalendarStore(defaults: defaults).settings = CalendarSettings(isConnected: true, selectedIDs: ["arbeit", "privat"])
        let reloaded = CalendarStore(defaults: defaults).settings
        #expect(reloaded.isConnected)
        #expect(reloaded.selectedIDs == ["arbeit", "privat"])
    }

    @Test("Its key is registered, so \"Alle App-Daten löschen\" removes it")
    func registered() {
        #expect(AppDefaults.allKeys.contains(CalendarStore.settingsKey))
        #expect(!AppDefaults.colorProfileKeys.contains(CalendarStore.settingsKey))
    }

    @Test("Connecting selects every calendar except birthdays, like Flow-24")
    func defaultSelection() {
        var settings = CalendarSettings()
        settings.connect(available: calendars)
        #expect(settings.isConnected)
        #expect(settings.selectedIDs == ["arbeit", "privat"])
    }

    @Test("Connecting again keeps an earlier choice")
    func keepsChoice() {
        var settings = CalendarSettings(isConnected: false, selectedIDs: ["geburtstage"])
        settings.connect(available: calendars)
        #expect(settings.selectedIDs == ["geburtstage"])
    }

    @Test("A choice of calendars that no longer exist counts as none")
    func staleChoice() {
        var settings = CalendarSettings(isConnected: false, selectedIDs: ["gelöscht"])
        settings.connect(available: calendars)
        #expect(settings.selectedIDs == ["arbeit", "privat"])
    }

    @Test("Tapping a calendar selects or deselects it")
    func toggle() {
        var settings = CalendarSettings(isConnected: true, selectedIDs: ["arbeit"])
        settings.toggle("privat")
        settings.toggle("arbeit")
        #expect(settings.selectedIDs == ["privat"])
    }

    @Test("Selected calendars count only while they exist")
    func selectedCount() {
        let settings = CalendarSettings(isConnected: true, selectedIDs: ["arbeit", "gelöscht"])
        #expect(settings.selected(in: calendars).map(\.id) == ["arbeit"])
    }
}

@Suite("Calendar permission (P-04)")
struct CalendarPermissionTests {
    @Test("Only full access counts as allowed; write-only, denied and restricted don't let Vestire read")
    func authorization() {
        #expect(CalendarAuthorization(.fullAccess) == .allowed)
        #expect(CalendarAuthorization(.notDetermined) == .notDetermined)
        #expect(CalendarAuthorization(.denied) == .denied)
        #expect(CalendarAuthorization(.restricted) == .denied)
        #expect(CalendarAuthorization(.writeOnly) == .denied)
    }

    @Test("Profil, Datenschutz and Heute use the same words", arguments: [
        (CalendarAuthorization.notDetermined, false, 0, "Nicht verbunden"),
        (.allowed, false, 2, "Nicht verbunden"),
        (.allowed, true, 1, "1 Kalender"),
        (.allowed, true, 2, "2 Kalender"),
        (.allowed, true, 0, "Kein Kalender ausgewählt"),
        (.denied, false, 0, "Nicht erlaubt"),
        (.denied, true, 2, "Nicht erlaubt"),
    ])
    func labels(authorization: CalendarAuthorization, isConnected: Bool, count: Int, label: String) {
        let state = PermissionStatus.Calendar(authorization: authorization, isConnected: isConnected, selectedCount: count)
        #expect(state.label == label)
    }

    @Test("Events are read only while connected and allowed")
    func readsEvents() {
        #expect(PermissionStatus.Calendar.connected(calendars: 2).readsEvents)
        #expect(!PermissionStatus.Calendar.connected(calendars: 0).readsEvents)
        #expect(!PermissionStatus.Calendar.notConnected.readsEvents)
        #expect(!PermissionStatus.Calendar.denied.readsEvents)
    }
}
