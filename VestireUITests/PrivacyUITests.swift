import XCTest

/// Profil → Datenschutz: deleting data (P-01) and the same state everywhere (P-02).
@MainActor
final class PrivacyUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

    /// Only the colour profile goes; the wardrobe stays.
    func testDeleteColorProfile() {
        vestire.launch(.reset, .samples)
        vestire.goToQuestionnaire()
        vestire.answer()
        vestire.tap("Meinen Kleiderschrank entdecken")
        vestire.tap("Bestätigen")
        vestire.see("12 Teile")
        vestire.tap("Profil")
        XCTAssertEqual(row("Farbprofil").value as? String, "Klarer Winter")
        openPrivacy()

        vestire.tap("Selfies und Farbprofil löschen", inContent: true)
        vestire.see("Selfies und Farbprofil löschen?")
        vestire.tap("Abbrechen")
        vestire.tap("Selfies und Farbprofil löschen", inContent: true)
        vestire.tap("Löschen")
        vestire.see("Farbprofil gelöscht")
        // The message must not cover the other button.
        vestire.tap("Alle App-Daten löschen")
        vestire.see("Das lässt sich nicht rückgängig machen.")
        vestire.tap("Abbrechen")
        vestire.goBack()
        XCTAssertEqual(row("Farbprofil").value as? String, "Noch keins")

        vestire.launch()
        vestire.see("12 Teile")
        vestire.tap("Heute")
        vestire.see("Farbprofil erstellen")
    }

    /// Everything goes, and the app starts again without a relaunch. Smoke test.
    func testDeleteAllData() {
        vestire.launch(.reset, .samples)
        vestire.skipOnboarding()
        vestire.tap("Profil")
        openPrivacy()
        vestire.tap("Alle App-Daten löschen", inContent: true)
        vestire.see("Das lässt sich nicht rückgängig machen.")
        vestire.tap("Alles löschen")

        vestire.see("Weniger Grübeln")
        vestire.skipOnboarding()
        vestire.see("Hier beginnt dein Kleiderschrank")
        vestire.tap("Heute")
        vestire.see("Dein erstes Outfit")

        // The new, empty store works and is on disk.
        vestire.launch()
        vestire.see("Hier beginnt dein Kleiderschrank")
    }

    /// A damaged database shows the recovery screen instead of stopping the app. "Erneut versuchen"
    /// keeps everything; only "Alle App-Daten löschen" after the confirmation starts over.
    func testDamagedStoreCanBeRecovered() {
        vestire.launch(.reset, .brokenStore)
        vestire.see("Deine Daten lassen sich nicht öffnen")
        vestire.tap("Erneut versuchen")
        vestire.see("Hat wieder nicht geklappt. Es wurde nichts gelöscht.")

        vestire.tap("Alle App-Daten löschen")
        vestire.see("Das lässt sich nicht rückgängig machen.")
        vestire.tap("Alles löschen")
        vestire.see("Weniger Grübeln")
        vestire.skipOnboarding()
        vestire.see("Hier beginnt dein Kleiderschrank")
    }

    /// P-02: Heute, Profil and Datenschutz agree about the weather location.
    func testSameStatusEverywhere() {
        vestire.launch(.reset, .samples)
        vestire.skipOnboardingToHeute()
        vestire.see("Görlitz")
        vestire.tap("Profil")
        XCTAssertEqual(row("Wetter").value as? String, "Görlitz")
        vestire.see("Nicht verbunden")
        openPrivacy()
        XCTAssertEqual(row("Wetterstandort").value as? String, "Görlitz · automatisch")
        vestire.see("Nicht verbunden")

        vestire.tap(row("Wetterstandort"), name: "Wetterstandort", inContent: true)
        vestire.app.switches.firstMatch.switches.firstMatch.tap()
        vestire.goBack()
        XCTAssertEqual(row("Wetterstandort").value as? String, "Aus")
        vestire.goBack()
        XCTAssertEqual(row("Wetter").value as? String, "Aus")
        vestire.tap("Heute")
        vestire.see("Wetter aus")
    }

    private func openPrivacy() {
        vestire.tap(row("Datenschutz"), name: "Datenschutz")
        vestire.see("Deine Daten bleiben deine.")
    }

    /// Waits for the row, so its value can be read.
    private func row(_ label: String) -> XCUIElement {
        let row = vestire.app.buttons[label].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: VestireApp.timeout), "No row: \(label)")
        return row
    }
}
