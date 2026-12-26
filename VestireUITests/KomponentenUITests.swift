import XCTest

/// The component states of the DEBUG gallery (Beleg P9, docs/beleg/komponenten.md).
@MainActor
final class KomponentenUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

    /// Loading and disabled controls can't be used, and VoiceOver hears why.
    func testStatesAreSpokenAndBlockTaps() {
        vestire.launch(.reset)
        vestire.skipOnboarding()
        vestire.tap("Profil")
        vestire.tap("Komponenten", inContent: true)
        vestire.see("VButton")
        // From here on the test checks what can be tapped.
        vestire.forbidSecondTap()

        let loading = vestire.app.buttons["Wird verbunden …"].firstMatch
        XCTAssertFalse(loading.isEnabled)
        XCTAssertEqual(loading.value as? String, "Wird geladen")
        XCTAssertFalse(vestire.app.buttons["Teil speichern"].isEnabled)
        XCTAssertTrue(vestire.app.buttons["Anziehen"].firstMatch.isEnabled)

        let rows = vestire.app.buttons.matching(identifier: "Wetter")
        XCTAssertEqual(
            rows.allElementsBoundByIndex.prefix(4).map { $0.value as? String },
            ["Görlitz", "Automatisch, Wird geladen", "Nicht erlaubt", "Görlitz"]
        )
        XCTAssertFalse(rows.element(boundBy: 3).isEnabled)
    }
}
