import XCTest

/// Heute: the main path up to "Angezogen" (Q-03) and Heute without a colour profile (H-04).
@MainActor
final class HeuteUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

    /// Heute → Anziehen → Angezogen → undo. `OnboardingUITests.testQuestionnairePath` covers the way to Heute.
    func testWearOutfitAndUndo() {
        vestire.launch(.reset, .samples)
        vestire.skipOnboardingToHeute()

        vestire.tap("Anziehen")
        vestire.see("Gut angezogen.")
        vestire.app.buttons.matching(identifier: "Zurück zu Heute").element(boundBy: 1).tap()
        vestire.see("Outfit heute angezogen")

        // Still worn after a relaunch, then undone.
        vestire.launch()
        vestire.tap("Heute")
        vestire.see("Outfit heute angezogen")
        vestire.tap("Eintrag rückgängig machen")
        XCTAssertTrue(vestire.app.buttons["Anziehen"].waitForExistence(timeout: VestireApp.timeout))
        vestire.dontSee("Outfit heute angezogen")
    }

    /// H-05, K-09: archiving an item of the outfit. The open menu keeps a tap while the toast disappears (#159).
    func testMenuKeepsTapWhileToastGoes() {
        vestire.forbidSecondTap()
        for _ in 1...3 {
            vestire.launch(.reset, .samples)
            vestire.skipOnboardingToHeute()
            vestire.openOutfit()
            let item = vestire.app.buttons.matching(NSPredicate(format: "label ENDSWITH ', Schuhe'")).firstMatch
            vestire.tap(item, name: "shoes", inContent: true)
            vestire.see("Kleidungsdetail")
            vestire.archiveOpenItem()
            guard vestire.touchMenuRowWhileToastGoes("Warum dieses Outfit?") else { continue }
            return vestire.see("Verstanden")
        }
        XCTFail("The menu was never open before the toast went")
    }

    /// Beleg D3: an old reading stays visible with its time and "veraltet", the outfit still works,
    /// and without any reading the card explains why and offers to try again.
    func testStaleAndMissingWeather() {
        vestire.launch(.reset, .samples, .staleWeather)
        vestire.skipOnboardingToHeute()
        let card = vestire.app.descendants(matching: .any)
            .matching(NSPredicate(format: "label BEGINSWITH 'Dein Tag:'")).firstMatch
        XCTAssertTrue(card.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertTrue(card.label.contains("18° · Trocken"), card.label)
        XCTAssertTrue(card.label.contains("Stand: "), card.label)
        XCTAssertTrue(card.label.contains("veraltet"), card.label)
        XCTAssertTrue(vestire.app.buttons["Erneut versuchen"].exists)
        vestire.see("Darum passt es heute")

        vestire.launch(.reset, .samples, .noWeather)
        vestire.skipOnboardingToHeute()
        XCTAssertTrue(card.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertTrue(card.label.contains("Wetter nicht verfügbar"), card.label)
        XCTAssertTrue(card.label.contains("Keine Verbindung"), card.label)
        XCTAssertFalse(card.label.contains("veraltet"), card.label)
        XCTAssertTrue(vestire.app.buttons["Erneut versuchen"].exists)
        vestire.see("Darum passt es heute")
    }

    /// The prompt is the first card in both states and leads into the colour analysis.
    func testColorProfilePrompt() {
        vestire.launch(.reset)
        vestire.skipOnboardingToHeute()
        checkPrompt(isAbove: "Dein erstes Outfit")

        vestire.launch(.reset, .samples)
        vestire.skipOnboardingToHeute()
        checkPrompt(isAbove: "Darum passt es heute")
        vestire.dontSee("In deinen Farben")

        vestire.tap("Farbprofil erstellen")
        vestire.see("Farben, die dich")
        vestire.tap("Farbanalyse starten")
        vestire.see("Bevor du ein Selfie machst")
    }

    private func checkPrompt(isAbove text: String, file: StaticString = #filePath, line: UInt = #line) {
        let prompt = vestire.app.buttons["Farbprofil erstellen"]
        XCTAssertTrue(prompt.waitForExistence(timeout: VestireApp.timeout), "No prompt", file: file, line: line)
        vestire.see(text, file: file, line: line)
        XCTAssertLessThan(prompt.frame.maxY, vestire.element(text).frame.minY, "Not above \(text)", file: file, line: line)
    }
}
