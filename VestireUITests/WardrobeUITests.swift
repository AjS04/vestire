import XCTest

/// Kleiderschrank: add, wear, edit, archive and delete items (K-07 to K-09).
@MainActor
final class WardrobeUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

    func testAddItemManually() {
        vestire.forbidSecondTap()
        vestire.launch(.reset)
        vestire.skipOnboarding()
        vestire.tap("Kleiderschrank")
        vestire.see("Hier beginnt dein Kleiderschrank")
        vestire.see("Ab 3 Teilen schlägt Vestire dir Outfits vor.")
        vestire.tap("Teil hinzufügen")
        vestire.tap(vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Manuell hinzufügen'")).firstMatch, name: "Manuell hinzufügen")

        let save = vestire.app.buttons["Teil speichern"]
        XCTAssertTrue(save.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertFalse(save.isEnabled, "Name and category are missing")
        let name = vestire.nameField
        name.tap()
        vestire.type("Roter Pulli\n", into: name)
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

    /// K-03 and K-05: the name fills in category and details, the user adds one, and search and filter find it (#151).
    func testAddItemWithDetails() {
        openWardrobe()
        vestire.tap("Teil hinzufügen")
        vestire.tap(row("Manuell hinzufügen"), name: "Manuell hinzufügen")
        let details = vestire.app.buttons["Details"]
        XCTAssertTrue(details.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertEqual(details.value as? String, "Optional")
        let name = vestire.nameField
        name.tap()
        vestire.type("Rollkragenpullover\n", into: name)
        XCTAssertEqual(vestire.app.buttons["Kategorie"].value as? String, "Oberteile")
        XCTAssertEqual(details.value as? String, "Pullover · Rollkragen")

        vestire.tap("Details")
        vestire.see("Alles freiwillig.")
        vestire.see("vorgeschlagen")
        XCTAssertTrue(vestire.app.buttons["Pullover"].isSelected)
        // Tapping a selected chip clears it.
        vestire.tap("Rollkragen")
        XCTAssertFalse(vestire.app.buttons["Rollkragen"].isSelected)
        vestire.tap("Rollkragen")
        vestire.scrollDown(to: "Langarm")
        vestire.tap("Langarm")
        XCTAssertTrue(vestire.app.buttons["Langarm"].isSelected)
        vestire.tap("Fertig")
        XCTAssertEqual(details.value as? String, "Pullover · Rollkragen · Langarm")
        vestire.tap("Teil speichern")
        vestire.see("Ein Liebling mehr.")
        vestire.tap("Zum Kleiderschrank")
        vestire.see("13 Teile")

        let search = vestire.app.textFields["Teile suchen"]
        search.tap()
        vestire.type("langarm\n", into: search)
        vestire.see("1 von 13 Teilen")
        vestire.openItem("Rollkragenpullover, Oberteil")
        vestire.see("Pullover · Rollkragen · Langarm")
        vestire.goBack()
        vestire.tap("Suche löschen")
        vestire.see("13 Teile")

        // "Art" is there once a category is selected.
        XCTAssertFalse(vestire.app.buttons["Art"].exists)
        vestire.tap("Oberteile")
        vestire.see("4 von 13 Teilen")
        vestire.tap("Art")
        vestire.tap("Pullover")
        vestire.see("1 von 13 Teilen")
        XCTAssertTrue(vestire.tile("Rollkragenpullover, Oberteil").exists)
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
        let name = vestire.nameField
        XCTAssertEqual(name.value as? String, "Dunkle Jeans")
        vestire.tapEnd(of: name)
        vestire.type(" kurz\n", into: name)
        vestire.tap(row("Kategorie"), name: "Kategorie")
        vestire.tap("Röcke")
        vestire.tap("Änderungen speichern")

        vestire.see("Dunkle Jeans kurz")
        vestire.see("Röcke")
        vestire.goBack()
        XCTAssertTrue(vestire.tile("Dunkle Jeans kurz, Rock").waitForExistence(timeout: VestireApp.timeout))
        XCTAssertFalse(vestire.tile("Dunkle Jeans, Hose").exists)
    }

    /// K-07 with a colour profile: an item outside the palette gets an idea what goes with it, never a judgement (#150).
    func testColoursOfAnItem() {
        vestire.launch(.reset, .samples, .profile)
        vestire.skipOnboarding()
        vestire.tap("Kleiderschrank")
        vestire.openItem("Marine Strickpullover, Oberteil")
        vestire.see("Passt zu deinen Farben")
        vestire.goBack()
        vestire.openItem("Terracotta-Kleid, Kleid")
        vestire.see("So kombinierst du Braun")
        vestire.see("Besonders schön mit Reinweiß und Schwarz aus deiner Palette.")
        vestire.dontSee("Passt zu deinen Farben")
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

    /// K-09: the open menu keeps a tap while the toast disappears (#159).
    func testMenuKeepsTapWhileToastGoes() {
        vestire.forbidSecondTap()
        for _ in 1...3 {
            openWardrobe()
            vestire.openItem("Weißes Leinenhemd, Oberteil")
            vestire.archiveOpenItem()
            guard vestire.touchMenuRowWhileToastGoes("Archiv (1)") else { continue }
            return vestire.see("1 Teil · erscheint nicht in Vorschlägen")
        }
        XCTFail("The menu was never open before the toast went")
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

    /// K-08: remove the photo of an item. It keeps its details and shows its colour like items without a photo.
    func testRemovePhoto() {
        openWardrobe()
        XCTAssertEqual(vestire.tile("Weißes Leinenhemd, Oberteil").identifier, "tile.colour")
        vestire.openItem("Weißes Leinenhemd, Oberteil")
        vestire.tap("Mehr")
        vestire.tap("Bearbeiten")
        vestire.dontSee("Foto entfernen")
        vestire.tap("Foto hinzufügen")
        vestire.tap(row("Beispielfoto verwenden"), name: "Beispielfoto verwenden")
        vestire.tap("Ohne Freistellen verwenden")
        vestire.tap("Änderungen speichern")
        vestire.see("Foto von Weißes Leinenhemd")
        vestire.tap("Zurück")
        XCTAssertEqual(vestire.tile("Weißes Leinenhemd, Oberteil").identifier, "tile.photo")

        vestire.openItem("Weißes Leinenhemd, Oberteil")
        vestire.tap("Mehr")
        vestire.tap("Bearbeiten")
        vestire.tap("Foto entfernen")
        vestire.see("Foto entfernen?")
        vestire.tap("Abbrechen")
        vestire.see("Aktuelles Foto")
        vestire.tap("Foto entfernen")
        vestire.see("Foto entfernen?")
        vestire.tap("Foto entfernen")
        vestire.see("Foto hinzufügen")
        vestire.dontSee("Aktuelles Foto")
        vestire.tap("Änderungen speichern")
        vestire.see("Noch kein Foto")
        vestire.see("Weißes Leinenhemd")
        vestire.tap("Zurück")
        vestire.see("12 Teile")
        XCTAssertEqual(vestire.tile("Weißes Leinenhemd, Oberteil").identifier, "tile.colour")
    }

    /// Fast typing must not lose letters (#125). Binding the cursor position of the text field did:
    /// about every third fast entry arrived as "Nordwol" or "Norolle".
    func testFastTypingKeepsEveryLetter() {
        vestire.forbidSecondTap()
        vestire.launch(.reset, .samples)
        vestire.skipOnboarding()
        vestire.tap("Kleiderschrank")
        vestire.tap("Teil hinzufügen")
        vestire.tap(row("Manuell hinzufügen"), name: "Manuell hinzufügen")
        typeRepeatedly(in: vestire.nameField)
        vestire.tap(row("Marke"), name: "Marke", inContent: true)
        typeRepeatedly(in: vestire.app.textFields["Marke (optional)"].firstMatch)
    }

    private func typeRepeatedly(in field: XCUIElement) {
        XCTAssertTrue(field.waitForExistence(timeout: VestireApp.timeout))
        field.tap()
        let word = "Nordwolle"
        for _ in 1...10 {
            vestire.type(word, into: field, expecting: word)
            field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: word.count))
        }
        // Closes the keyboard, which covers the next row.
        field.typeText("\n")
    }

    /// P2, the whole life of one item: create → show → edit every field → worn and shown on Heute and in
    /// Statistik → archive → restore → delete.
    func testFullItemCycle() {
        vestire.launch(.reset, .samples, .month)
        vestire.skipOnboarding()
        seeInStatistics("7 von 12 Teilen")

        // Create
        vestire.tap("Kleiderschrank")
        vestire.tap("Teil hinzufügen")
        vestire.tap(row("Manuell hinzufügen"), name: "Manuell hinzufügen")
        enter("Testteil\n")
        choose("Kategorie", "Röcke")
        vestire.tap("Teil speichern")
        vestire.see("Ein Liebling mehr.")
        vestire.tap("Zum Kleiderschrank")

        // Show
        vestire.see("13 Teile")
        vestire.openItem("Testteil, Rock")
        vestire.see("0×")

        // Edit every field
        vestire.tap("Mehr")
        vestire.tap("Bearbeiten")
        vestire.see("Teil bearbeiten")
        enter(" Pulli\n")
        choose("Kategorie", "Oberteile")
        choose("Hauptfarbe", "Rot", closesWith: "Fertig")
        vestire.tap(row("Marke"), name: "Marke", inContent: true)
        enter("Nordwolle\n", into: "Marke (optional)")
        vestire.tap(row("Größe"), name: "Größe", inContent: true)
        enter("38\n", into: "Größe (optional)")
        choose("Saison", "Sommer", closesWith: "Fertig")
        vestire.tap("Foto hinzufügen")
        vestire.tap(row("Beispielfoto verwenden"), name: "Beispielfoto verwenden")
        vestire.tap("Ohne Freistellen verwenden")
        vestire.see("Neues Foto")
        vestire.tap("Änderungen speichern")
        vestire.see("Foto von Testteil Pulli")
        vestire.see("Nordwolle · 38 · Oberteile")
        vestire.see("Rot · Frühling / Herbst / Winter")

        // The new values in Outfitdetail, on Heute and in Statistik
        let outfit = vestire.app.buttons.matching(NSPredicate(format: "label CONTAINS ': ' AND label CONTAINS 'Testteil Pulli'")).firstMatch
        vestire.tap(outfit, name: "matching outfit", inContent: true)
        vestire.see("Testteil Pulli, Oberteil")
        vestire.tap("Angezogen")
        vestire.see("Gut angezogen.")
        vestire.app.buttons.matching(identifier: "Zurück zu Heute").element(boundBy: 1).tap()
        vestire.see("Outfit heute angezogen")
        XCTAssertTrue(vestire.outfitCard.label.contains("Testteil Pulli"), vestire.outfitCard.label)
        seeInStatistics("von 13 Teilen")

        // Archive, restore, delete
        vestire.tap("Kleiderschrank")
        openFromWardrobe("Testteil Pulli, Oberteil")
        vestire.archiveOpenItem()
        vestire.see("12 Teile")
        seeInStatistics("von 12 Teilen")
        vestire.tap("Kleiderschrank")
        vestire.tap("Mehr")
        vestire.tap("Archiv (1)")
        vestire.tap("Testteil Pulli wiederherstellen")
        vestire.goBack()
        vestire.see("13 Teile")
        openFromWardrobe("Testteil Pulli, Oberteil")
        vestire.archiveOpenItem()
        deleteFromArchive("Testteil Pulli")
        vestire.tap("Heute")
        vestire.see("Outfit heute angezogen")
        vestire.dontSee("Testteil Pulli")
    }

    /// The details of an item are open on Heute while it is deleted in the Archiv.
    func testDeleteItemThatIsOpenOnHeute() {
        vestire.launch(.reset, .samples)
        vestire.skipOnboardingToHeute()
        vestire.openOutfit()
        let item = vestire.app.buttons.matching(NSPredicate(format: "label ENDSWITH ', Schuhe'")).firstMatch
        XCTAssertTrue(item.waitForExistence(timeout: VestireApp.timeout))
        let label = item.label
        let name = label.replacingOccurrences(of: ", Schuhe", with: "")
        vestire.tap(item, name: label, inContent: true)
        vestire.see("Kleidungsdetail")

        vestire.tap("Kleiderschrank")
        // The grid only builds the tiles on the screen, so search for it.
        let search = vestire.app.textFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: VestireApp.timeout))
        search.tap()
        vestire.type("\(name)\n", into: search)
        vestire.openItem(label)
        vestire.archiveOpenItem()
        deleteFromArchive(name)

        vestire.tap("Heute")
        vestire.see("Dieses Teil gibt es nicht mehr.")
        vestire.goBack()
        vestire.see("Outfitdetail")
        vestire.goBack()
        vestire.see("Darum passt es heute")
        XCTAssertFalse(vestire.outfitCard.label.contains(name), vestire.outfitCard.label)
    }

    /// Q-03: with only archived items Heute starts at zero, and the Archiv stays reachable.
    func testOnlyArchivedItems() {
        vestire.launch(.reset, .samples, .archived)
        vestire.skipOnboardingToHeute()
        vestire.see("Dein erstes Outfit ist 3 Teile entfernt.")
        vestire.see("0 von 3")
        XCTAssertFalse(vestire.app.buttons["Anziehen"].exists)
        vestire.tap("Kleiderschrank")
        vestire.see("Hier beginnt dein Kleiderschrank")
        vestire.tap("Mehr")
        vestire.tap("Archiv (12)")
        vestire.see("12 Teile · erscheinen nicht in Vorschlägen")
    }

    /// Appends `text` to the name, or to the field with this label.
    private func enter(_ text: String, into label: String? = nil) {
        let field = label.map { vestire.app.textFields[$0].firstMatch } ?? vestire.nameField
        XCTAssertTrue(field.waitForExistence(timeout: VestireApp.timeout))
        vestire.tapEnd(of: field)
        let focused = XCTNSPredicateExpectation(predicate: NSPredicate(format: "hasKeyboardFocus == true"), object: field)
        XCTAssertEqual(XCTWaiter.wait(for: [focused], timeout: VestireApp.timeout), .completed, "No keyboard focus")
        vestire.type(text, into: field)
    }

    /// Opens the picker of a form row and taps a value in it.
    private func choose(_ title: String, _ value: String, closesWith done: String? = nil) {
        vestire.tap(row(title), name: title, inContent: true)
        vestire.tap(value)
        guard let done else { return }
        vestire.tap(done)
        // The row behind the sheet has no valid position until the sheet is gone.
        XCTAssertTrue(vestire.app.buttons[done].firstMatch.waitForNonExistence(timeout: VestireApp.timeout), "Sheet still open: \(title)")
    }

    /// Entdecken → Statistik → back.
    private func seeInStatistics(_ text: String) {
        vestire.tap("Entdecken")
        vestire.tap("Deine Statistik", inContent: true)
        vestire.see(text)
        vestire.goBack()
    }

    /// The tab may still show the details of an item.
    private func openFromWardrobe(_ label: String) {
        let tile = vestire.tile(label), details = vestire.element("Kleidungsdetail")
        let deadline = Date.now.addingTimeInterval(VestireApp.timeout)
        while Date.now < deadline, !tile.exists, !details.exists { Thread.sleep(forTimeInterval: 0.2) }
        if details.exists { vestire.goBack() }
        vestire.openItem(label)
    }

    private func deleteFromArchive(_ name: String) {
        // The menu is at the top. Another tab can have a "Mehr" button, too; only one is on the screen.
        let more = vestire.app.buttons.matching(identifier: "Mehr")
        var visible: XCUIElement? { more.allElementsBoundByIndex.first { vestire.canTap($0) } }
        for _ in 0..<3 where visible == nil { vestire.app.swipeDown(velocity: .fast) }
        vestire.tap(visible ?? more.firstMatch, name: "Mehr")
        vestire.tap("Archiv (1)")
        vestire.tap("Mehr zu \(name)")
        vestire.tap("Endgültig löschen")
        vestire.see("\(name) endgültig löschen?")
        vestire.tap("Endgültig löschen")
        vestire.see("Das Archiv ist leer.")
    }

    /// K-01 (and undo, K-04): an item with a photo. The Simulator has no camera and Vision doesn't cut out there, so the test
    /// takes the sample photo and accepts either screen; the cut-out itself is a device test (PR #41).
    func testAddItemWithPhoto() {
        openWardrobe()
        vestire.tap("Teil hinzufügen")
        XCTAssertTrue(row("Aus Fotos wählen").waitForExistence(timeout: VestireApp.timeout), "Photo library as a source")
        vestire.tap(row("Beispielfoto verwenden"), name: "Beispielfoto verwenden")
        savePhoto(as: "Fotohemd")
        XCTAssertTrue(vestire.app.buttons["Noch ein Teil hinzufügen"].exists)
        // K-04: undo removes the item and its photo and returns to the filled-in form.
        vestire.tap("Rückgängig")
        vestire.tap("Teil speichern")
        vestire.see("Ein Liebling mehr.")
        vestire.tap("Zum Kleiderschrank")
        vestire.see("13 Teile")
        vestire.openItem("Fotohemd, Oberteil")
        vestire.see("Foto von Fotohemd")
    }

    /// Several photos at once (#153) go through the same screens one after the other: undo works for each, one
    /// can't be loaded, one is skipped, and closing early asks first. The picker of iOS isn't part of the app,
    /// so the test takes three sample photos, of which the second can't be loaded.
    func testAddSeveralPhotos() {
        openWardrobe()
        vestire.tap("Teil hinzufügen")
        vestire.tap(row("Drei Beispielfotos verwenden"), name: "Drei Beispielfotos verwenden")
        vestire.see("Freistellen · 1 von 3")
        savePhoto(as: "Fotohemd")
        vestire.see("Nächstes Foto (2 von 3)")
        vestire.tap("Rückgängig")
        vestire.see("Angaben · 1 von 3")
        XCTAssertTrue(vestire.app.buttons["Überspringen"].exists)
        vestire.tap("Teil speichern")

        vestire.tap("Nächstes Foto (2 von 3)")
        vestire.see("Das Foto lässt sich nicht laden.")
        vestire.tap("Erneut versuchen")
        vestire.see("Das Foto lässt sich nicht laden.")
        vestire.tap("Nächstes Foto (3 von 3)")

        vestire.see("Freistellen · 3 von 3")
        XCTAssertTrue(vestire.app.buttons["Erneut fotografieren"].waitForExistence(timeout: 60))
        vestire.tap("Teil hinzufügen abbrechen")
        vestire.see("Noch 1 Foto offen")
        vestire.see("Die Fotos bleiben in deiner Mediathek.")
        vestire.tap("Weitermachen")
        vestire.dontSee("Noch 1 Foto offen")
        // Nothing comes after the last photo, so the Kleiderschrank is back.
        vestire.tap("Überspringen")
        vestire.see("13 Teile")
        vestire.see("Fotohemd, Oberteil")
    }

    /// Accepts the photo, replaces the suggested name, chooses "Oberteile" and saves.
    private func savePhoto(as text: String) {
        let cutout = vestire.app.staticTexts["Nur dein Lieblingsstück."]
        let failed = vestire.app.staticTexts["Das hat nicht geklappt."]
        let appeared = NSPredicate { _, _ in cutout.exists || failed.exists }
        XCTAssertEqual(XCTWaiter().wait(for: [XCTNSPredicateExpectation(predicate: appeared, object: nil)], timeout: 60), .completed)
        XCTAssertTrue(vestire.app.buttons["Erneut fotografieren"].exists)
        vestire.tap(cutout.exists ? "Sieht gut aus · Weiter" : "Ohne Freistellen speichern")

        let name = vestire.nameField
        XCTAssertTrue(name.waitForExistence(timeout: VestireApp.timeout))
        vestire.tapEnd(of: name)
        let suggested = (name.value as? String) ?? ""
        name.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: suggested.count))
        vestire.type("\(text)\n", into: name, expecting: text)
        vestire.tap(row("Kategorie"), name: "Kategorie")
        vestire.tap("Oberteile")
        vestire.tap("Teil speichern")
        vestire.see("Ein Liebling mehr.")
    }

    /// K-05: search, category chips, colour and season filters, the count, and no results with reset.
    func testSearchAndFilter() {
        openWardrobe()
        let search = vestire.app.textFields["Teile suchen"]
        search.tap()
        vestire.type("Leinen", into: search)
        vestire.see("1 von 12 Teilen")
        XCTAssertTrue(vestire.tile("Weißes Leinenhemd, Oberteil").exists)
        vestire.tap("Suche löschen")
        vestire.see("12 Teile")
        // The field keeps the focus after clearing; Return closes the keyboard, which would cover the results.
        search.typeText("\n")
        XCTAssertTrue(vestire.app.keyboards.firstMatch.waitForNonExistence(timeout: VestireApp.timeout))

        vestire.tap("Schuhe")
        vestire.see("2 von 12 Teilen")
        vestire.tap("Saison")
        vestire.tap("Sommer")
        vestire.see("1 von 12 Teilen")
        XCTAssertTrue(vestire.tile("Weiße Sneaker, Schuhe").exists)
        vestire.tap("Farbe")
        vestire.tap("Rot")
        vestire.see("Keine Teile gefunden.")
        vestire.tap("Filter zurücksetzen")
        vestire.see("12 Teile")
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
