import XCTest

/// Kleiderschrank: add an item without a photo.
@MainActor
final class WardrobeUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws { continueAfterFailure = false }

    func testAddItemManually() {
        vestire.launch(.reset)
        vestire.skipOnboarding()
        vestire.tap("Kleiderschrank")
        vestire.see("Hier beginnt dein Kleiderschrank")
        vestire.tap("Teil hinzufügen")
        vestire.tap(vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Manuell hinzufügen'")).firstMatch, name: "Manuell hinzufügen")

        let save = vestire.app.buttons["Teil speichern"]
        XCTAssertTrue(save.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertFalse(save.isEnabled, "Name and category are missing")
        let name = vestire.app.textFields.firstMatch
        name.tap()
        name.typeText("Roter Pulli\n")
        vestire.tap(vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Kategorie'")).firstMatch, name: "Kategorie")
        vestire.tap("Oberteile")
        vestire.tap("Teil speichern")

        vestire.see("Ein Liebling mehr.")
        vestire.tap("Zum Kleiderschrank")
        vestire.see("Roter Pulli, Oberteil")

        // On disk, so it is still there after a relaunch (Q-02).
        vestire.launch()
        vestire.tap("Kleiderschrank")
        vestire.see("Roter Pulli, Oberteil")
    }
}
