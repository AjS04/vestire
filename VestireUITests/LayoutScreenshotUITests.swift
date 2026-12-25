import XCTest

/// Screenshots of every tab root and main screen (Light, default text size) with the frames of all
/// texts, buttons and images, for the layout audit in `docs/screenshots/beleg/polish/` (#115).
/// Not part of the normal runs: start it with `TEST_RUNNER_VESTIRE_LAYOUT_SHOTS=1`.
@MainActor
final class LayoutScreenshotUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
        try XCTSkipUnless(ProcessInfo.processInfo.environment["VESTIRE_LAYOUT_SHOTS"] != nil, "Only for the layout audit")
    }

    func testEveryScreen() {
        vestire.launch([.reset, .samples, .history, .profile])
        vestire.skipOnboardingToHeute()
        vestire.see("Darum passt es heute")
        shoot("01-heute")
        vestire.app.swipeUp(velocity: .slow)
        shoot("01b-heute-gescrollt")
        vestire.app.swipeDown()
        vestire.tap("Alle Gründe anzeigen", inContent: true)
        vestire.see("Passt das zu dir?")
        shoot("01c-warum-sheet")
        vestire.tap("Verstanden")
        vestire.tap("Anderes Outfit")
        vestire.see("Heute auch schön.")
        shoot("02-andere-outfits")
        vestire.goBack()
        vestire.openOutfit()
        shoot("03-outfitdetail")
        vestire.tap("Outfit teilen")
        vestire.see("Namen der Teile zeigen")
        shoot("03b-teilen-sheet")
        vestire.tap("Abbrechen")
        vestire.goBack()

        vestire.tap("Kleiderschrank")
        vestire.see("12 Teile")
        shoot("04-kleiderschrank")
        vestire.app.swipeUp(velocity: .slow)
        shoot("04b-kleiderschrank-gescrollt")
        vestire.app.swipeDown()
        vestire.openItem("Weißes Leinenhemd, Oberteil")
        shoot("05-kleidungsdetail")
        vestire.tap("Mehr")
        vestire.tap("Bearbeiten")
        vestire.see("Teil bearbeiten")
        shoot("06-teil-bearbeiten")
        vestire.tap("Bearbeiten abbrechen")
        vestire.goBack()

        vestire.tap("Entdecken")
        vestire.see("Zusammen noch schöner")
        shoot("07-entdecken")
        vestire.tap(vestire.colorIdea, name: "colour idea", inContent: true)
        vestire.see("Darum funktioniert")
        shoot("08-farbkombination")
        vestire.goBack()
        vestire.tap("Deine Statistik", inContent: true)
        shoot("09-statistik")
        vestire.goBack()

        vestire.tap("Profil")
        vestire.see("Dein Vestire.")
        shoot("10-profil")
        vestire.app.swipeUp(velocity: .slow)
        shoot("10b-profil-gescrollt")
        vestire.app.swipeDown()
        vestire.tap("Farbprofil")
        shoot("11-farbprofil")
        vestire.goBack()
        vestire.tap("Datenschutz")
        vestire.see("Deine Daten bleiben deine.")
        shoot("12-datenschutz")
        vestire.goBack()
        vestire.tap("Erscheinungsbild")
        vestire.see("So fühlt sich Vestire an.")
        shoot("13-erscheinungsbild")
        vestire.goBack()
        vestire.tap("Wetter")
        vestire.see("Wetter berücksichtigen")
        shoot("14-wetter")
        vestire.goBack()

        vestire.tap("Kleiderschrank")
        vestire.tap("Teil hinzufügen")
        shoot("15a-teil-hinzufuegen-sheet")
        vestire.tap(
            vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Manuell hinzufügen'")).firstMatch,
            name: "Manuell hinzufügen"
        )
        vestire.see("Teil speichern")
        shoot("15-angaben")
    }

    private func shoot(_ name: String) {
        sleep(1)
        let shot = XCTAttachment(screenshot: vestire.app.screenshot())
        shot.name = name
        shot.lifetime = .keepAlways
        add(shot)
        let frames = XCTAttachment(string: vestire.app.debugDescription)
        frames.name = name + "-frames"
        frames.lifetime = .keepAlways
        add(frames)
    }
}
