import XCTest

/// Apple's accessibility audit on every main screen (Q-01), in Light and Dark. Full suite only.
/// Exceptions are listed, with the reason, in `isException`.
@MainActor
final class AccessibilityUITests: XCTestCase {
    private let vestire = VestireApp()
    private var issues: [String] = []

    override func setUp() async throws { continueAfterFailure = false }

    func testOnboarding() throws {
        try inLightAndDark { mode in
            launch(.reset, mode)
            vestire.see("Weniger Grübeln")
            try audit("01 Willkommen")
            vestire.tap("Jetzt starten", opens: "Dein Tag. Dein")
            try audit("02 Dein Alltag")
            vestire.tap("Vorerst überspringen", opens: "Farben, die dich")
            try audit("03 Deine Farben")
            vestire.tap("Farbanalyse starten")
            vestire.see("Bevor du ein Selfie machst")
            try audit("03b Einwilligung")
            launch(.reset, mode)
            vestire.goToQuestionnaire()
            try audit("03a Fragebogen")
            vestire.answer()
            vestire.see("Klarer Winter")
            try audit("06 Farbprofil")
            vestire.tap("Meinen Kleiderschrank entdecken")
            vestire.see("Passt das zu dir?")
            try audit("06a Passt das zu dir?")
        }
    }

    func testHeuteAndOutfits() throws {
        try inLightAndDark { mode in
            launch(.reset, mode)
            vestire.skipOnboarding()
            vestire.see("Dein erstes Outfit")
            try audit("Heute ohne Teile")

            launch(.reset, .samples, .history, mode)
            vestire.skipOnboarding()
            vestire.see("Darum passt es heute")
            try audit("Heute")
            vestire.tap("Alle Gründe anzeigen", inContent: true)
            vestire.see("Passt das zu dir?")
            try audit("Warum dieses Outfit?")
            vestire.tap("Verstanden")
            vestire.tap("Anderes Outfit")
            vestire.see("Heute auch schön.")
            try audit("Andere Outfits")
            vestire.goBack()
            vestire.openOutfit()
            try audit("Outfitdetail")
            vestire.goBack()
            vestire.tap("Anziehen")
            vestire.see("Gut angezogen.")
            try audit("Angezogen")
        }
    }

    func testWardrobe() throws {
        try inLightAndDark { mode in
            launch(.reset, mode)
            vestire.skipOnboarding()
            vestire.tap("Kleiderschrank")
            vestire.see("Hier beginnt dein Kleiderschrank")
            try audit("Kleiderschrank leer")
            vestire.tap("Teil hinzufügen")
            let manual = vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Manuell hinzufügen'")).firstMatch
            XCTAssertTrue(manual.waitForExistence(timeout: VestireApp.timeout))
            try audit("Teil hinzufügen")
            vestire.tap(manual, name: "Manuell hinzufügen")
            vestire.see("Teil speichern")
            try audit("Teil hinzufügen · Angaben")

            launch(.reset, .samples, mode)
            vestire.skipOnboarding()
            vestire.tap("Kleiderschrank")
            vestire.see("12 Teile")
            try audit("Kleiderschrank")
            vestire.openItem("Weißes Leinenhemd, Oberteil")
            try audit("Kleidungsdetail")
            vestire.archiveOpenItem()
            vestire.tap("Mehr")
            vestire.tap("Archiv (1)")
            vestire.see("1 Teil · erscheint nicht in Vorschlägen")
            try audit("Archiv")
        }
    }

    func testProfil() throws {
        try inLightAndDark { mode in
            launch(.reset, .samples, mode)
            vestire.skipOnboarding()
            vestire.tap("Entdecken")
            try audit("Entdecken")
            vestire.tap("Profil")
            vestire.see("Dein Vestire.")
            try audit("Profil")
            vestire.tap("Datenschutz")
            vestire.see("Deine Daten bleiben deine.")
            try audit("Datenschutz")
            vestire.goBack()
            vestire.tap("Erscheinungsbild")
            vestire.see("So fühlt sich Vestire an.")
            try audit("Erscheinungsbild")
            vestire.goBack()
            vestire.tap("Wetter")
            vestire.see("Wetter berücksichtigen")
            try audit("Wetter")
        }
    }

    // MARK: - Audit

    private func launch(_ options: VestireApp.Start?...) {
        vestire.launch(options.compactMap { $0 })
    }

    /// Runs the steps twice, then reports everything that was found at once.
    private func inLightAndDark(_ steps: (VestireApp.Start?) throws -> Void) throws {
        for mode in [nil, VestireApp.Start.dark] {
            try XCTContext.runActivity(named: mode == nil ? "Hell" : "Dunkel") { _ in
                self.mode = mode == nil ? "Hell" : "Dunkel"
                try steps(mode)
            }
        }
        XCTAssertEqual(issues, [], issues.joined(separator: "\n"))
    }

    private var mode = ""

    /// Audits what is visible, then scrolls on until the end of the page.
    private func audit(_ screen: String) throws {
        Thread.sleep(forTimeInterval: 0.8) // Until the screen change is over.
        var previous: Data?
        for page in 1...6 {
            try vestire.app.performAccessibilityAudit(
                for: [.hitRegion, .contrast, .dynamicType, .sufficientElementDescription]
            ) { issue in
                let element = issue.element
                let label = element.map { "\($0.elementType.rawValue) „\($0.label)“ \($0.frame)" } ?? "–"
                self.issues.append("\(self.mode) · \(screen) · \(page): \(issue.compactDescription) · \(label)")
                return true
            }
            let before = vestire.app.screenshot().pngRepresentation
            vestire.app.swipeUp(velocity: .slow)
            Thread.sleep(forTimeInterval: 0.6)
            previous = vestire.app.screenshot().pngRepresentation
            if previous == before { break }
        }
    }
}
