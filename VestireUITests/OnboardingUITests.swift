import XCTest

/// Onboarding without a selfie (Flows 01–03a, 06, 06a).
@MainActor
final class OnboardingUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws { continueAfterFailure = false }

    func testQuestionnairePath() {
        vestire.launch(.reset)
        vestire.see("Weniger Grübeln")
        vestire.goToQuestionnaire()
        XCTAssertFalse(vestire.app.buttons["Weiter"].isEnabled, "No answer chosen yet")
        vestire.answer("Eher grünlich", "Gold", "Eher sanft")

        vestire.see("Warmer Frühling")
        vestire.see("Illustrativ · aus deinen Antworten")
        vestire.see("Camel gehört zu deiner Palette.")
        vestire.tap("Zum Vergleich")
        vestire.see("Eisblau ist kühl und klar")

        vestire.tap("Meinen Kleiderschrank entdecken")
        vestire.see("Passt das zu dir?")
        vestire.tap("Eher kräftigere Farben")
        vestire.see("Dein Profil ist schon kräftig.")
        vestire.tap("Eher kühlere Farben")
        vestire.tap("Bestätigen")
        vestire.see("Farbprofil: Kühler Sommer")
        vestire.dontSee("Farbprofil erstellen")

        // Shown only once, and the profile is kept.
        vestire.launch()
        vestire.see("Farbprofil: Kühler Sommer")
        vestire.openColorProfile()
        vestire.see("Kühler Sommer")
        vestire.see("Illustrativ · aus deinen Antworten")
    }

    /// Closing at any step leads to Heute and stores no profile.
    func testCloseOnEveryStep() {
        let steps: [(name: String, go: () -> Void)] = [
            ("01 Willkommen", {}),
            ("02 Dein Alltag", { self.vestire.tap("Jetzt starten"); self.vestire.see("Dein Tag. Dein") }),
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
                vestire.see("Dein erstes Outfit")
                vestire.see("Farbprofil erstellen")
            }
        }
        vestire.launch()
        vestire.see("Dein erstes Outfit")
    }
}
