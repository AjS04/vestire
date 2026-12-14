import XCTest

/// Profil → Erscheinungsbild (P-05).
@MainActor
final class AppearanceUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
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

        vestire.tap("Dunkel")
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

        // "Hell" wins over the iPhone's setting, "System" follows it.
        XCUIDevice.shared.appearance = .dark
        openAppearance(current: "Dunkel")
        vestire.tap("Hell")
        try expectDark(false)
        vestire.tap("System")
        try expectFollowing(.dark)
        XCUIDevice.shared.appearance = .light
        try expectFollowing(.light)

        vestire.launch()
        openAppearance(current: "System")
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

    /// With "System", after the iPhone was switched. On GitHub the simulator sometimes loses the switch. The
    /// Settings app shows whether it did; only then the switch is repeated. Otherwise Vestire is wrong.
    private func expectFollowing(
        _ style: XCUIDevice.Appearance, file: StaticString = #filePath, line: UInt = #line
    ) throws {
        let isDark = style == .dark
        for _ in 0..<3 {
            let brightness = try brightness(of: vestire.app, until: isDark)
            if Self.matches(brightness, isDark) { return }

            let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
            settings.launch()
            let hasSwitched = Self.matches(try self.brightness(of: settings, until: isDark), isDark)
            settings.terminate()
            guard !hasSwitched else {
                return XCTFail(
                    "The iPhone is \(isDark ? "dark" : "light"), Vestire doesn't follow: brightness \(brightness)",
                    file: file, line: line
                )
            }
            XCUIDevice.shared.appearance = isDark ? .light : .dark
            XCUIDevice.shared.appearance = style
            vestire.app.activate()
        }
        XCTFail("The simulator doesn't switch to \(isDark ? "dark" : "light")", file: file, line: line)
    }

    /// Looks at the pixels: the mean brightness of the screen, as soon as it fits or after about 5 s.
    private func brightness(of app: XCUIApplication, until isDark: Bool) throws -> Double {
        var brightness = 0.0
        for _ in 0..<20 {
            brightness = try app.screenshot().image.meanBrightness()
            if Self.matches(brightness, isDark) { break }
            Thread.sleep(forTimeInterval: 0.25)
        }
        return brightness
    }

    private static func matches(_ brightness: Double, _ isDark: Bool) -> Bool {
        isDark ? brightness < 0.4 : brightness > 0.6
    }
}
