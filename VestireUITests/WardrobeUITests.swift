import XCTest

/// Kleiderschrank: add, wear, edit, archive and delete items (K-07 to K-09).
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

    /// K-07 and K-08: details, "Als getragen markieren" with undo, edit and save.
    func testWearAndEditItem() {
        openWardrobe()
        vestire.openItem("Dunkle Jeans, Hose")
        vestire.see("0×")
        vestire.see("Noch nie getragen")
        vestire.tap("Als getragen markieren")
        vestire.see("Heute getragen")
        vestire.see("1×")

        // One item is no outfit, so Heute still suggests one.
        vestire.tap("Heute")
        XCTAssertTrue(vestire.app.buttons["Anziehen"].waitForExistence(timeout: VestireApp.timeout))
        vestire.tap("Kleiderschrank")
        vestire.tap("Eintrag rückgängig machen")
        vestire.see("Noch nie getragen")

        vestire.tap("Mehr")
        vestire.tap("Bearbeiten")
        vestire.see("Teil bearbeiten")
        vestire.dontSee("Automatisch erkannt")
        let name = vestire.app.textFields.firstMatch
        XCTAssertEqual(name.value as? String, "Dunkle Jeans")
        name.tap()
        name.typeText(" kurz\n")
        vestire.tap(row("Kategorie"), name: "Kategorie")
        vestire.tap("Röcke")
        vestire.tap("Änderungen speichern")

        vestire.see("Dunkle Jeans kurz")
        vestire.see("Röcke")
        vestire.goBack()
        XCTAssertTrue(vestire.tile("Dunkle Jeans kurz, Rock").waitForExistence(timeout: VestireApp.timeout))
        XCTAssertFalse(vestire.tile("Dunkle Jeans, Hose").exists)
    }

    /// K-09: asks first; the toast brings the item back.
    func testArchiveAndUndo() {
        openWardrobe()
        vestire.openItem("Weißes Leinenhemd, Oberteil")
        vestire.tap("Mehr")
        vestire.tap("Teil archivieren")
        vestire.see("Weißes Leinenhemd archivieren?")
        vestire.tap("Abbrechen")
        vestire.see("Kleidungsdetail")

        vestire.archiveOpenItem()
        vestire.see("11 Teile")
        XCTAssertFalse(vestire.tile("Weißes Leinenhemd, Oberteil").exists)
        vestire.tap("Rückgängig")
        XCTAssertTrue(vestire.tile("Weißes Leinenhemd, Oberteil").waitForExistence(timeout: VestireApp.timeout))
        vestire.see("12 Teile")
    }

    /// K-09: Archiv → restore.
    func testRestoreFromArchive() {
        openWardrobe()
        vestire.openItem("Weißes Leinenhemd, Oberteil")
        vestire.archiveOpenItem()
        vestire.tap("Mehr")
        vestire.tap("Archiv (1)")
        vestire.see("1 Teil · erscheint nicht in Vorschlägen")
        vestire.see("0× getragen")
        vestire.tap("Weißes Leinenhemd wiederherstellen")
        vestire.see("Das Archiv ist leer.")
        vestire.goBack()
        XCTAssertTrue(vestire.tile("Weißes Leinenhemd, Oberteil").waitForExistence(timeout: VestireApp.timeout))
    }

    /// K-08 and K-09: replace the photo, then delete the item with its photo for good.
    /// In the Simulator the cut-out always fails, so this takes "Ohne Freistellen verwenden".
    func testReplacePhotoAndDeleteFromArchive() {
        openWardrobe()
        vestire.openItem("Weißes Leinenhemd, Oberteil")
        vestire.tap("Mehr")
        vestire.tap("Bearbeiten")
        vestire.tap("Foto hinzufügen")
        vestire.tap(row("Beispielfoto verwenden"), name: "Beispielfoto verwenden")
        vestire.tap("Ohne Freistellen verwenden")
        vestire.see("Neues Foto")
        vestire.tap("Änderungen speichern")
        vestire.see("Foto von Weißes Leinenhemd")

        vestire.archiveOpenItem()
        vestire.tap("Mehr")
        vestire.tap("Archiv (1)")
        vestire.tap("Mehr zu Weißes Leinenhemd")
        vestire.tap("Endgültig löschen")
        vestire.see("Weißes Leinenhemd endgültig löschen?")
        vestire.tap("Endgültig löschen")
        vestire.see("Das Archiv ist leer.")

        vestire.launch()
        vestire.tap("Kleiderschrank")
        vestire.see("11 Teile")
        XCTAssertFalse(vestire.tile("Weißes Leinenhemd, Oberteil").exists)
    }

    /// Q-03: with only archived items Heute starts at zero, and the Archiv stays reachable.
    func testOnlyArchivedItems() {
        vestire.launch(.reset, .samples, .archived)
        vestire.skipOnboarding()
        vestire.see("Dein erstes Outfit ist 3 Teile entfernt.")
        vestire.see("0 von 3")
        XCTAssertFalse(vestire.app.buttons["Anziehen"].exists)
        vestire.tap("Kleiderschrank")
        vestire.see("Hier beginnt dein Kleiderschrank")
        vestire.tap("Mehr")
        vestire.tap("Archiv (12)")
        vestire.see("12 Teile · erscheinen nicht in Vorschlägen")
    }

    private func openWardrobe() {
        vestire.launch(.reset, .samples)
        vestire.skipOnboarding()
        vestire.tap("Kleiderschrank")
        vestire.see("12 Teile")
    }

    private func row(_ title: String) -> XCUIElement {
        vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", title)).firstMatch
    }
}
