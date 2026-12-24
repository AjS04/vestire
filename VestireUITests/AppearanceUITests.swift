import XCTest

/// Profil → Erscheinungsbild (P-05).
@MainActor
final class AppearanceUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
        XCUIDevice.shared.appearance = .light
    }

    override func tearDown() async throws { XCUIDevice.shared.appearance = .light }

    /// Dunkel, Hell and System change the whole app at once and stay after a relaunch. Smoke test.
    func testChoiceAppliesAndPersists() throws {
        vestire.launch(.reset, .samples)
        vestire.skipOnboarding()
        openAppearance(current: "System")
        XCTAssertTrue(vestire.app.buttons["System"].isSelected)
        try expectDark(false)

        vestire.select("Dunkel")
        try expectDark(true)
        vestire.goBack()
        vestire.see("Dein Vestire.")
        try expectDark(true)
        // Sheets follow, too.
        vestire.tap("Heute")
        vestire.tap("Alle Gründe anzeigen", inContent: true)
        vestire.see("Passt das zu dir?")
        try expectDark(true)

        vestire.launch()
        vestire.see("Darum passt es heute")
        try expectDark(true)

        openAppearance(current: "Dunkel")
        vestire.select("Hell")
        try expectDark(false)
        vestire.select("System")
        try expectDark(false)

        vestire.launch()
        openAppearance(current: "System")
    }

    /// "Hell" wins over the iPhone's setting, "System" follows it. Smoke test. Skipped if the
    /// simulator ignores the switch, as the one on GitHub does.
    func testSystemFollowsIPhone() throws {
        try switchIPhone(to: .dark)
        vestire.launch(.reset, .samples)
        vestire.skipOnboarding()
        try expectDark(true)

        openAppearance(current: "System")
        vestire.select("Hell")
        try expectDark(false)
        vestire.select("System")
        try expectDark(true)
        XCUIDevice.shared.appearance = .light
        try expectDark(false)
    }

    /// Checks in the Settings app that the switch arrived, so that a failure is always Vestire's.
    private func switchIPhone(to style: XCUIDevice.Appearance) throws {
        XCUIDevice.shared.appearance = style
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        settings.launch()
        defer { settings.terminate() }
        let isDark = style == .dark
        try XCTSkipUnless(
            Self.matches(try brightness(of: settings, until: isDark, within: 10), isDark),
            "This simulator doesn't switch to \(isDark ? "dark" : "light")"
        )
    }

    private func openAppearance(current: String) {
        vestire.tap("Profil")
        let row = vestire.app.buttons["Erscheinungsbild"].firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: VestireApp.timeout))
        XCTAssertEqual(row.value as? String, current)
        vestire.tap(row, name: "Erscheinungsbild")
        vestire.see("So fühlt sich Vestire an.")
    }

    private func expectDark(_ isDark: Bool, file: StaticString = #filePath, line: UInt = #line) throws {
        let brightness = try brightness(of: vestire.app, until: isDark)
        XCTAssertTrue(
            Self.matches(brightness, isDark), "Expected \(isDark ? "dark" : "light"), brightness is \(brightness)",
            file: file, line: line
        )
    }

    /// Looks at the pixels: the mean brightness of the screen, as soon as it fits or when the time is over.
    private func brightness(
        of app: XCUIApplication, until isDark: Bool, within timeout: TimeInterval = VestireApp.timeout
    ) throws -> Double {
        let deadline = Date.now.addingTimeInterval(timeout)
        while true {
            let brightness = try app.screenshot().image.meanBrightness()
            if Self.matches(brightness, isDark) || Date.now > deadline { return brightness }
            Thread.sleep(forTimeInterval: 0.25)
        }
    }

    private static func matches(_ brightness: Double, _ isDark: Bool) -> Bool {
        isDark ? brightness < 0.4 : brightness > 0.6
    }
}
