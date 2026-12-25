import XCTest

/// Kalender (P-04): connecting, refusing and Heute with and without events. The events are fixed test
/// data ("Team-Meeting" and "Abendessen" later today); the iOS permission is real.
@MainActor
final class KalenderUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
        vestire.resetCalendarPermission()
    }

    /// Other tests expect a calendar that iOS hasn't been asked about.
    override func tearDown() async throws {
        vestire.resetCalendarPermission()
    }

    /// Profil → Kalender → connect → the next events on Heute and the appointment in the reasons. Smoke test.
    func testConnectShowsEventsOnHeute() {
        vestire.launch(.reset, .samples)
        vestire.skipOnboardingToHeute()
        vestire.see("Darum passt es heute")
        vestire.dontSee("Team-Meeting")
        vestire.openCalendar()
        vestire.see("Beispiel")

        vestire.connectCalendar(allow: true)
        vestire.see("Fertig")
        XCTAssertEqual(row("Arbeit").value as? String, "Ausgewählt")
        XCTAssertEqual(row("Privat").value as? String, "Ausgewählt")
        // Not selected by default, as in Figma.
        XCTAssertEqual(row("Geburtstage").value as? String, "Nicht ausgewählt")
        vestire.see("Team-Meeting")
        // Only the selected calendars count.
        vestire.tap("Privat")
        XCTAssertEqual(row("Privat").value as? String, "Nicht ausgewählt")
        vestire.dontSee("Abendessen")
        vestire.tap("Privat")
        vestire.see("Abendessen")
        vestire.tap("Fertig")
        XCTAssertEqual(row("Kalender").value as? String, "2 Kalender")

        vestire.tap("Heute")
        vestire.see("Termine: ")
        XCTAssertTrue(vestire.element("Termine: ").label.contains("Team-Meeting"))
        vestire.tap("Alle Gründe anzeigen", inContent: true)
        vestire.see("Heute steht „Team-Meeting“ in deinem Kalender.")
    }

    /// Refused → "Kein Kalenderzugriff." → "Ohne Kalender weiter" → Heute works as before.
    func testRefusedLeadsToNoAccessAndHeuteWorks() {
        vestire.launch(.reset, .samples)
        vestire.skipOnboarding()
        vestire.openCalendar()
        vestire.connectCalendar(allow: false)
        vestire.see("Kein Kalenderzugriff.")
        vestire.see("In Einstellungen erlauben")

        vestire.tap("Ohne Kalender weiter")
        XCTAssertEqual(row("Kalender").value as? String, "Nicht erlaubt")
        vestire.tap(row("Datenschutz"), name: "Datenschutz")
        XCTAssertEqual(row("Kalenderzugriff").value as? String, "Nicht erlaubt")
        vestire.tap(row("Kalenderzugriff"), name: "Kalenderzugriff", inContent: true)
        vestire.see("Kein Kalenderzugriff.")
        vestire.tap("Ohne Kalender weiter")
        vestire.see("Deine Daten bleiben deine.")
        vestire.goBack()

        vestire.tap("Heute")
        vestire.see("Darum passt es heute")
        vestire.dontSee("Termine: ")
        vestire.tap("Anziehen")
        vestire.see("Gut angezogen.")
    }

    /// "Vorerst überspringen" in the onboarding asks for nothing.
    func testSkippingTheOnboardingAsksNothing() {
        vestire.launch(.reset, .samples)
        vestire.tap("Jetzt starten", opens: "Dein Tag. Dein")
        vestire.see("Beispiel")
        vestire.tap("Vorerst überspringen", opens: "Farben, die dich")
        XCTAssertFalse(XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch.waitForExistence(timeout: 2))
    }

    /// Waits for the row, so its value can be read.
    private func row(_ label: String) -> XCUIElement {
        let row = vestire.app.buttons[label].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: VestireApp.timeout), "No row: \(label)")
        return row
    }
}
