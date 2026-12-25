import XCTest

/// Onboarding without a selfie (Flows 01–03a, 06, 06a).
@MainActor
final class OnboardingUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

    func testQuestionnairePath() {
        vestire.forbidSecondTap()
        vestire.launch(.reset)
        vestire.see("Weniger Grübeln")
        vestire.goToQuestionnaire()
        XCTAssertFalse(vestire.app.buttons["Weiter"].isEnabled, "No answer chosen yet")
        vestire.answer("Eher grünlich", "Gold", "Eher sanft")

        vestire.see("Warmer Frühling")
        vestire.see("Illustrativ · aus deinen Antworten")
        vestire.see("Camel gehört zu deiner Palette.")
        // No colour is wrong: the others come with an idea what goes with them (#150).
        vestire.tap("Andere Farben")
        vestire.see("Eisblau ist kühl und klar. Trag es, wie du magst")
        vestire.see("Alle deine Teile bleiben in den Vorschlägen.")

        vestire.tap("Meinen Kleiderschrank entdecken")
        vestire.see("Passt das zu dir?")
        vestire.tap("Eher kräftigere Farben")
        vestire.see("Dein Profil ist schon kräftig.")
        vestire.tap("Eher kühlere Farben")
        vestire.tap("Bestätigen")
        // The app opens with the Kleiderschrank, also after the onboarding (#153).
        vestire.see("Hier beginnt dein Kleiderschrank")
        vestire.tap("Heute")
        vestire.see("Farbprofil: Kühler Sommer")
        vestire.dontSee("Farbprofil erstellen")

        // Shown only once, and the profile is kept.
        vestire.launch()
        vestire.see("Hier beginnt dein Kleiderschrank")
        vestire.tap("Heute")
        vestire.see("Farbprofil: Kühler Sommer")
        vestire.openColorProfile()
        vestire.see("Kühler Sommer")
        vestire.see("Illustrativ · aus deinen Antworten")
    }

    /// ✕ before step 02 was answered switches weather off, as "Vorerst überspringen" does, so Heute
    /// never asks for the location without the explanation of step 02 (Beleg D4). With the
    /// location already allowed, the weather stays on.
    func testCloseEarlyKeepsTheLocationUnasked() {
        vestire.launch(.reset, .samples, .locationUnasked)
        vestire.skipOnboardingToHeute()
        let card = vestire.app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH 'Dein Tag:'")).firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertTrue(card.label.contains("Wetter aus"), card.label)

        vestire.launch(.reset, .samples)
        vestire.skipOnboardingToHeute()
        XCTAssertTrue(card.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertTrue(card.label.contains("18°"), card.label)
    }

    /// Closing at any step leads to the Kleiderschrank and stores no profile.
    func testCloseOnEveryStep() {
        let steps: [(name: String, go: () -> Void)] = [
            ("01 Willkommen", {}),
            ("02 Dein Alltag", { self.vestire.tap("Jetzt starten", opens: "Dein Tag. Dein") }),
            ("03 Deine Farben", { self.vestire.goToColors() }),
            ("03a Fragebogen", { self.vestire.goToQuestionnaire() }),
            ("06 Farbprofil", { self.vestire.goToQuestionnaire(); self.vestire.answer(); self.vestire.see("Klarer Winter") }),
            ("06a Passt das zu dir?", {
                self.vestire.goToQuestionnaire()
                self.vestire.answer()
                self.vestire.tap("Meinen Kleiderschrank entdecken")
                self.vestire.see("Passt das zu dir?")
            }),
        ]
        for step in steps {
            XCTContext.runActivity(named: step.name) { _ in
                vestire.launch(.reset)
                vestire.see("Weniger Grübeln")
                step.go()
                vestire.tap("Einführung schließen")
                vestire.see("Hier beginnt dein Kleiderschrank")
                vestire.tap("Heute")
                vestire.see("Farbprofil erstellen")
            }
        }
        vestire.launch()
        vestire.see("Hier beginnt dein Kleiderschrank")
    }
}
