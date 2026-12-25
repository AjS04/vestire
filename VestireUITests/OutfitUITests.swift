import XCTest

/// Andere Outfits (H-02), Outfitdetail (H-05) and "Warum dieses Outfit?".
@MainActor
final class OutfitUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

    /// H-02: choose an alternative; Heute keeps it after a relaunch, and it can be worn.
    func testChooseOtherOutfit() {
        openHeute()
        XCTAssertTrue(vestire.outfitCard.waitForExistence(timeout: VestireApp.timeout))
        let suggested = itemNames(vestire.outfitCard)

        vestire.tap("Anderes Outfit")
        vestire.see("Heute auch schön.")
        XCTAssertGreaterThanOrEqual(alternatives.count, 2)
        XCTAssertEqual(selectedCard.label.components(separatedBy: ". ").last, suggested)

        let alternative = alternatives.firstMatch
        let chosen = alternative.label.components(separatedBy: ". ").last ?? ""
        XCTAssertNotEqual(chosen, suggested)
        vestire.tap(alternative, name: "alternative", inContent: true)
        let isSelected = NSPredicate(format: "label CONTAINS 'Ausgewählt' AND label ENDSWITH %@", chosen)
        XCTAssertTrue(vestire.app.buttons.matching(isSelected).firstMatch.waitForExistence(timeout: VestireApp.timeout))
        vestire.tap("Dieses Outfit wählen")
        vestire.see("Darum passt es heute")
        XCTAssertEqual(itemNames(vestire.outfitCard), chosen)

        vestire.launch()
        vestire.tap("Heute")
        vestire.see("Darum passt es heute")
        XCTAssertEqual(itemNames(vestire.outfitCard), chosen)

        vestire.tap("Anziehen")
        vestire.see("Gut angezogen.")
        vestire.tap("Eintrag rückgängig machen")
        vestire.see("Anderes Outfit")
        XCTAssertEqual(itemNames(vestire.outfitCard), chosen)
    }

    /// H-05: Heute → Outfitdetail → item → back → Andere Outfits.
    func testOutfitDetailFromHeute() {
        openHeute()
        vestire.openOutfit()
        vestire.see("Teile sind dabei")
        vestire.see("Ruhige Kombination")
        vestire.see("Passt zu: 18° ohne Regen")
        vestire.dontSee("Palette:")

        // Which items are in the outfit depends on the season, so take any bottom or dress.
        let item = vestire.app.buttons.matching(NSPredicate(format: "label ENDSWITH ', Hose' OR label ENDSWITH ', Kleid' OR label ENDSWITH ', Rock'")).firstMatch
        vestire.tap(item, name: "item", inContent: true)
        vestire.see("Kleidungsdetail")
        vestire.goBack()
        vestire.see("Outfitdetail")
        vestire.tap("Anderes Outfit")
        vestire.see("Heute auch schön.")
        vestire.goBack()
        vestire.goBack()
        vestire.see("Darum passt es heute")
    }

    /// H-05: Kleidungsdetail → Outfitdetail → "Angezogen" ends on Heute.
    func testWearFromItemDetail() {
        openHeute()
        vestire.tap("Kleiderschrank")
        vestire.openItem("Dunkle Jeans, Hose")
        let link = vestire.app.buttons.matching(NSPredicate(format: "label CONTAINS ': ' AND label CONTAINS 'Dunkle Jeans'")).firstMatch
        vestire.tap(link, name: "matching outfit", inContent: true)
        vestire.see("Outfitdetail")
        vestire.tap("Angezogen")
        vestire.see("Gut angezogen.")
        vestire.app.buttons.matching(identifier: "Zurück zu Heute").element(boundBy: 1).tap()
        vestire.see("Outfit heute angezogen")

        // The worn outfit can be undone in its details, too.
        vestire.openOutfit()
        vestire.dontSee("Anderes Outfit")
        vestire.tap("Eintrag rückgängig machen")
        XCTAssertTrue(vestire.app.buttons["Angezogen"].waitForExistence(timeout: VestireApp.timeout))
    }

    /// Flow-07.1: only rows that apply; the answer is kept.
    func testWhySheet() {
        openHeute()
        openWhySheet()
        vestire.see("Wetter: 18°, trocken")
        for row in ["Deine Farben:", "Abwechslung:", "Termine:"] { XCTAssertFalse(vestire.element(row).exists, row) }
        vestire.tap("Verstanden")

        vestire.launch(.reset, .samples, .history)
        vestire.goToQuestionnaire()
        vestire.answer()
        vestire.tap("Meinen Kleiderschrank entdecken")
        vestire.tap("Bestätigen")
        vestire.tap("Heute")
        openWhySheet()
        vestire.see("Wetter: 18°, trocken")
        vestire.see("Deine Farben: Klarer Winter")
        vestire.see("seit 12 Tagen nicht getragen")
        XCTAssertFalse(vestire.element("Termine:").exists)
        vestire.tap("Eher nicht", inContent: true)
        vestire.see("Danke, ist notiert.")

        vestire.launch()
        vestire.tap("Heute")
        openWhySheet()
        XCTAssertTrue(vestire.app.buttons["Eher nicht"].isSelected)
        XCTAssertFalse(vestire.app.buttons["Ja, passt"].isSelected)
    }

    /// The outfit has an accessory (#152). Taken off, it is off on every screen, and only what was worn counts.
    func testOutfitWithoutAccessory() {
        vestire.launch(.reset, .samples, .accessory)
        vestire.skipOnboardingToHeute()
        XCTAssertTrue(vestire.outfitCard.waitForExistence(timeout: VestireApp.timeout))
        let outfit = itemNames(vestire.outfitCard).components(separatedBy: ", ")
        // Which one it is depends on the day.
        let accessory = outfit.last ?? ""
        XCTAssertTrue(["Seidenschal", "Ledergürtel"].contains(accessory), "\(outfit)")
        let piece = vestire.app.buttons["\(accessory), Accessoire"]

        vestire.openOutfit()
        XCTAssertTrue(piece.exists)
        vestire.tap("Ohne Accessoire", inContent: true)
        vestire.see("Mit Accessoire")
        XCTAssertFalse(piece.exists)
        vestire.tap("Mit Accessoire", inContent: true)
        XCTAssertTrue(piece.waitForExistence(timeout: VestireApp.timeout))
        vestire.tap("Ohne Accessoire", inContent: true)
        vestire.see("Mit Accessoire")

        vestire.launch()
        vestire.tap("Heute")
        XCTAssertTrue(vestire.outfitCard.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertEqual(itemNames(vestire.outfitCard).components(separatedBy: ", "), outfit.dropLast())
        vestire.tap("Anziehen")
        vestire.see("Gut angezogen.")
        vestire.see("\(outfit.count - 1) Teile getragen")

        vestire.launch()
        vestire.tap("Heute")
        vestire.see("Outfit heute angezogen")
        vestire.tap("Kleiderschrank")
        vestire.openItem("\(outfit[0]), Oberteil")
        vestire.see("Heute getragen")
        vestire.goBack()
        vestire.openItem("\(accessory), Accessoire")
        vestire.see("Noch nie getragen")
    }

    /// New weather during the day only adds or removes the jacket, also after a restart (#129).
    func testOutfitStaysWhenTheWeatherChanges() {
        vestire.launch(.reset, .samples, .profile)
        vestire.skipOnboardingToHeute()
        XCTAssertTrue(vestire.outfitCard.waitForExistence(timeout: VestireApp.timeout))
        let morning = itemNames(vestire.outfitCard).components(separatedBy: ", ")
        // The jacket can be the second accent colour. Then the scarf stays at home, so there is no third one (#152).
        let clothes = morning.filter { $0 != "Seidenschal" }

        simulateWeather("5 °C, trocken")
        vestire.see("5°")
        let cold = itemNames(vestire.outfitCard).components(separatedBy: ", ").filter { $0 != "Seidenschal" }
        XCTAssertEqual(cold.count, clothes.count + 1, "\(cold)")
        XCTAssertTrue(Set(clothes).isSubset(of: cold), "\(morning) → \(cold)")

        simulateWeather("26 °C, trocken")
        vestire.see("26°")
        XCTAssertEqual(itemNames(vestire.outfitCard).components(separatedBy: ", "), morning)

        vestire.launch()
        vestire.tap("Heute")
        XCTAssertTrue(vestire.outfitCard.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertEqual(itemNames(vestire.outfitCard).components(separatedBy: ", "), morning)
    }

    private func simulateWeather(_ name: String) {
        vestire.tap("Mehr")
        vestire.tap("Wetter simulieren")
        vestire.tap(name)
    }

    /// P-06: the picture has no names until they are switched on, and the share sheet of iOS opens.
    func testShareOutfit() {
        openHeute()
        XCTAssertTrue(vestire.outfitCard.waitForExistence(timeout: VestireApp.timeout))
        // At 18 °C the outfit changes from day to day.
        let item = itemNames(vestire.outfitCard).components(separatedBy: ", ")[0]
        vestire.openOutfit()
        vestire.tap("Outfit teilen")
        let picture = vestire.app.images.matching(NSPredicate(format: "label BEGINSWITH 'Bild zum Teilen'")).firstMatch
        XCTAssertTrue(picture.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertEqual(picture.label, "Bild zum Teilen: Mein Outfit, vestire")
        vestire.see("Geteilt wird nur dieses Bild")

        vestire.app.switches["Namen der Teile zeigen"].switches.firstMatch.tap()
        let named = vestire.app.images.matching(NSPredicate(format: "label BEGINSWITH 'Bild zum Teilen' AND label CONTAINS %@", item)).firstMatch
        XCTAssertTrue(named.waitForExistence(timeout: VestireApp.timeout))

        vestire.tap("Teilen …")
        XCTAssertTrue(vestire.app.otherElements["ActivityListView"].waitForExistence(timeout: VestireApp.timeout))
    }

    // MARK: - Helpers

    private func openHeute() {
        vestire.launch(.reset, .samples)
        vestire.skipOnboardingToHeute()
    }

    private func openWhySheet() {
        vestire.tap("Alle Gründe anzeigen", inContent: true)
        vestire.see("Passt das zu dir?")
    }

    private var alternatives: XCUIElementQuery {
        vestire.app.buttons.matching(NSPredicate(format: "label CONTAINS ' Teile · ' AND NOT label CONTAINS 'Ausgewählt'"))
    }

    private var selectedCard: XCUIElement {
        vestire.app.buttons.matching(NSPredicate(format: "label CONTAINS 'Ausgewählt'")).firstMatch
    }

    private func itemNames(_ card: XCUIElement) -> String {
        card.label.components(separatedBy: " Teile: ").last ?? ""
    }
}
