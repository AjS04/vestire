import XCTest

/// Q-01: at the largest text size a long name wraps downwards (up to 3 lines) in Angaben and
/// Teil bearbeiten instead of running off-screen. Keeps screenshots for docs/screenshots/beleg/fixes/.
@MainActor
final class NameFieldLargeTextUITests: XCTestCase {
    private let vestire = VestireApp(isLargestText: true)
    private let longName = "Dunkelblaue Strickjacke mit Zopfmuster"

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

    func testLongNameWrapsInAngaben() {
        for mode in [VestireApp.Start?.none, .dark] {
            vestire.launch([.reset] + (mode.map { [$0] } ?? []))
            vestire.skipOnboarding()
            vestire.tap("Kleiderschrank")
            vestire.tap("Teil hinzufügen")
            vestire.tap(
                vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Manuell hinzufügen'")).firstMatch,
                name: "Manuell hinzufügen"
            )
            enterLongName()
            checkWrapped(screenshot: "angaben-name-gross-\(mode == nil ? "hell" : "dunkel")")
        }
    }

    func testLongNameWrapsInTeilBearbeiten() {
        for mode in [VestireApp.Start?.none, .dark] {
            vestire.launch([.reset, .samples] + (mode.map { [$0] } ?? []))
            vestire.skipOnboarding()
            vestire.tap("Kleiderschrank")
            vestire.openItem("Weißes Leinenhemd, Oberteil")
            vestire.tap("Mehr")
            vestire.tap("Bearbeiten")
            vestire.see("Teil bearbeiten")
            let name = vestire.nameField
            XCTAssertTrue(name.waitForExistence(timeout: VestireApp.timeout))
            vestire.tapEnd(of: name)
            name.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: 20))
            enterLongName(tapFirst: false)
            checkWrapped(screenshot: "bearbeiten-name-gross-\(mode == nil ? "hell" : "dunkel")")
        }
    }

    private func enterLongName(tapFirst: Bool = true) {
        let name = vestire.nameField
        XCTAssertTrue(name.waitForExistence(timeout: VestireApp.timeout))
        if tapFirst { name.tap() }
        // Return ends the input; no line break is stored.
        vestire.type(longName + "\n", into: name, expecting: longName)
    }

    private func checkWrapped(screenshot: String) {
        let name = vestire.nameField
        XCTAssertEqual(name.value as? String, longName)
        XCTAssertFalse(vestire.element("höchstens 40 Zeichen").exists, "The test name must be a valid name")
        let window = vestire.app.windows.firstMatch.frame
        XCTAssertLessThanOrEqual(name.frame.maxX, window.maxX + 0.5, "The field runs off the right edge")
        XCTAssertGreaterThanOrEqual(name.frame.minX, window.minX - 0.5)
        // One line at this size is about 50 pt high; the long name needs at least two.
        XCTAssertGreaterThan(name.frame.height, 80, "The name did not wrap: \(name.frame)")
        let attachment = XCTAttachment(screenshot: vestire.app.screenshot())
        attachment.name = screenshot
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
