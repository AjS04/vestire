import XCTest

/// Entdecken and Farbkombination (E-01).
@MainActor
final class EntdeckenUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

    /// Entdecken → colour idea → "Diese Kombination anziehen" → Heute shows "Angezogen" with the same items.
    func testWearColorIdea() {
        vestire.launch(.reset, .samples, .profile)
        vestire.skipOnboarding()
        vestire.tap("Entdecken")
        vestire.see("Deine Farbrichtung: Klarer Winter")
        vestire.see("Zusammen noch schöner")

        let label = vestire.colorIdea.label
        XCTAssertEqual(label, "Reinweiß trifft Königsblau: Marine Strickpullover, Dunkle Jeans, Weiße Sneaker")
        vestire.tap(vestire.colorIdea, name: "colour idea", inContent: true)
        vestire.see("Reinweiß trifft Königsblau.")
        vestire.see("Darum funktioniert")
        vestire.see("Mit deinen vorhandenen Teilen")
        vestire.see("Passt zum klaren Winter")

        vestire.tap("Diese Kombination anziehen")
        vestire.see("Gut angezogen.")
        vestire.app.buttons.matching(identifier: "Zurück zu Heute").element(boundBy: 1).tap()
        vestire.see("Outfit heute angezogen")
        for name in ["Marine Strickpullover", "Dunkle Jeans", "Weiße Sneaker"] { vestire.see(name) }

        // The tab starts at its first page again.
        vestire.tap("Entdecken")
        vestire.see("Mehr aus deinem Stil.")
    }

    /// Without a profile there are new outfits, but no colour ideas, and the prompt leads to the analysis.
    func testWithoutProfile() {
        vestire.launch(.reset, .samples)
        vestire.skipOnboarding()
        vestire.tap("Entdecken")
        vestire.see("Welche Farben passen zu dir?")
        vestire.see("Neu kombiniert, nicht neu ge")
        vestire.dontSee("Zusammen noch schöner")
        vestire.tap("Farbprofil erstellen", inContent: true)
        vestire.see("Farben, die dich")
    }

    /// With a profile but without items: the next step is adding one. A new outfit card opens its details.
    func testTooFewItemsAndNewOutfit() {
        vestire.launch(.reset, .profile)
        vestire.skipOnboarding()
        vestire.tap("Entdecken")
        vestire.see("Noch 3 Teile")
        vestire.dontSee("Zusammen noch schöner")
        vestire.tap("Teil hinzufügen", inContent: true)
        vestire.see("Manuell hinzufügen")

        vestire.launch(.reset, .samples, .profile)
        vestire.skipOnboarding()
        vestire.tap("Entdecken")
        let card = vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Neues Outfit mit'")).firstMatch
        vestire.tap(card, name: "new outfit", inContent: true)
        vestire.see("Outfitdetail")
    }
}
