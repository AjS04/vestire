import XCTest

/// The critical user journey end to end (Beleg V2, `docs/beleg/testmatrix.md`): first launch →
/// colour profile from the questionnaire → three items added by hand → outfit of the day →
/// "Anziehen" → "Alle App-Daten löschen" → first launch again. Each step has its own detailed
/// test elsewhere; this one proves they work one after another on the same data.
@MainActor
final class JourneyUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

    func testCriticalJourney() {
        // 1. Onboarding with the questionnaire (A-01, A-03, A-06, A-07).
        vestire.launch(.reset)
        vestire.see("Weniger Grübeln")
        vestire.goToQuestionnaire()
        vestire.answer()
        vestire.see("Klarer Winter")
        vestire.tap("Meinen Kleiderschrank entdecken")
        vestire.see("Passt das zu dir?")
        vestire.tap("Bestätigen")
        vestire.see("Hier beginnt dein Kleiderschrank")
        vestire.tap("Heute")
        vestire.see("Farbprofil: Klarer Winter")

        // 2. Three items by hand (K-01 without a photo, K-03, Q-02).
        vestire.tap("Kleiderschrank")
        vestire.see("Hier beginnt dein Kleiderschrank")
        vestire.tap("Teil hinzufügen")
        addItem("Weißes Hemd", category: "Oberteile", next: "Noch ein Teil hinzufügen")
        addItem("Blaue Jeans", category: "Hosen", next: "Noch ein Teil hinzufügen")
        addItem("Weiße Sneaker", category: "Schuhe", next: "Zum Kleiderschrank")
        vestire.see("Weißes Hemd, Oberteil")

        // 3. Outfit of the day and "Anziehen" (H-01, H-03).
        vestire.tap("Heute")
        vestire.see("Darum passt es heute")
        vestire.tap("Anziehen")
        vestire.see("Gut angezogen.")
        vestire.app.buttons.matching(identifier: "Zurück zu Heute").element(boundBy: 1).tap()
        vestire.see("Outfit heute angezogen")

        // 4. Everything is deleted and the app starts over (P-01).
        vestire.tap("Profil")
        let privacy = vestire.app.buttons["Datenschutz"].firstMatch
        vestire.tap(privacy, name: "Datenschutz")
        vestire.see("Deine Daten bleiben deine.")
        vestire.tap("Alle App-Daten löschen", inContent: true)
        vestire.tap("Alles löschen")
        vestire.see("Weniger Grübeln")
        vestire.skipOnboarding()
        vestire.see("Hier beginnt dein Kleiderschrank")
    }

    /// From the add sheet: "Manuell hinzufügen" → name → category → save → `next`.
    private func addItem(_ name: String, category: String, next: String, line: UInt = #line) {
        vestire.tap(
            vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Manuell hinzufügen'")).firstMatch,
            name: "Manuell hinzufügen", line: line
        )
        let field = vestire.nameField
        XCTAssertTrue(field.waitForExistence(timeout: VestireApp.timeout), line: line)
        field.tap()
        vestire.type("\(name)\n", into: field, line: line)
        vestire.tap(
            vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Kategorie'")).firstMatch,
            name: "Kategorie", line: line
        )
        vestire.tap(category, line: line)
        vestire.tap("Teil speichern", line: line)
        vestire.see("Ein Liebling mehr.", line: line)
        vestire.tap(next, line: line)
    }
}
