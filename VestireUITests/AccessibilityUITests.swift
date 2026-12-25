import XCTest

/// Apple's accessibility audit on every main screen (Q-01), in Light and Dark. Full suite only.
/// Exceptions are listed, with the reason, in `isException`.
/// `AccessibilityLargeTextUITests` runs the same tests at the largest text size. For increased contrast,
/// run this class after `xcrun simctl ui <simulator> increase_contrast enabled` (see ui-tests.yml).
@MainActor
class AccessibilityUITests: XCTestCase {
    private lazy var vestire = VestireApp(isLargestText: isLargestText)
    var isLargestText: Bool { false }
    private var issues: [String] = []

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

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
            try audit("03b Einwilligung", isSheet: true)
            launch(.reset, mode)
            vestire.goToQuestionnaire()
            try audit("03a Fragebogen")
            vestire.answer()
            vestire.see("Klarer Winter")
            try audit("06 Farbprofil")
            vestire.tap("Andere Farben")
            vestire.see("Trag es, wie du magst")
            try audit("06 Farbprofil · Andere Farben")
            vestire.tap("Meinen Kleiderschrank entdecken")
            vestire.see("Passt das zu dir?")
            try audit("06a Passt das zu dir?")
        }
    }

    /// The Simulator has no camera picture, so 04 is audited without one.
    func testSelfie() throws {
        try inLightAndDark { mode in
            vestire.resetCameraPermission()
            launch(.reset, mode)
            vestire.goToColors()
            vestire.agreeAndOpenCamera(allow: true)
            vestire.see("Testporträt verwenden")
            try audit("04 Selfie")

            vestire.resetCameraPermission()
            launch(.reset, mode)
            vestire.goToColors()
            vestire.agreeAndOpenCamera(allow: false)
            vestire.see("Die Kamera ist aus.")
            try audit("04a Kamera nicht erlaubt")
        }
        vestire.resetCameraPermission()
    }

    func testHeuteAndOutfits() throws {
        try inLightAndDark { mode in
            launch(.reset, mode)
            vestire.skipOnboardingToHeute()
            vestire.see("Dein erstes Outfit")
            try audit("Heute ohne Teile")

            launch(.reset, .samples, .history, mode)
            vestire.skipOnboardingToHeute()
            vestire.see("Darum passt es heute")
            try audit("Heute")
            vestire.tap("Alle Gründe anzeigen", inContent: true)
            vestire.see("Passt das zu dir?")
            try audit("Warum dieses Outfit?", isSheet: true)
            vestire.tap("Verstanden")
            vestire.tap("Anderes Outfit")
            vestire.see("Heute auch schön.")
            try audit("Andere Outfits")
            vestire.goBack()
            vestire.openOutfit()
            try audit("Outfitdetail")
            vestire.tap("Outfit teilen")
            vestire.see("Namen der Teile zeigen")
            try audit("Outfit teilen", isSheet: true)
            vestire.tap("Abbrechen")
            vestire.goBack()
            vestire.tap("Anziehen")
            vestire.see("Gut angezogen.")
            try audit("Angezogen")
        }
    }

    func testEmptyWardrobeAndAddItem() throws {
        try inLightAndDark { mode in
            launch(.reset, mode)
            vestire.skipOnboarding()
            vestire.tap("Kleiderschrank")
            vestire.see("Hier beginnt dein Kleiderschrank")
            try audit("Kleiderschrank leer")
            vestire.tap("Teil hinzufügen")
            let manual = vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Manuell hinzufügen'")).firstMatch
            XCTAssertTrue(manual.waitForExistence(timeout: VestireApp.timeout))
            try audit("Teil hinzufügen", isSheet: true)
            vestire.tap(manual, name: "Manuell hinzufügen")
            vestire.see("Teil speichern")
            try audit("Teil hinzufügen · Angaben", isSheet: true)
            let name = vestire.nameField
            vestire.tap(name, name: "name field")
            vestire.type("Roter Pulli\n", into: name, expecting: "Roter Pulli")
            vestire.tap(vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Kategorie'")).firstMatch, name: "Kategorie")
            vestire.see("Oberteile")
            try audit("Kategorie wählen", isSheet: true)
            vestire.tap("Oberteile")
            vestire.tap("Details")
            vestire.see("Alles freiwillig.")
            try audit("Details wählen", isSheet: true)
            vestire.tap("Fertig")
            vestire.tap("Teil speichern")
            vestire.see("Ein Liebling mehr.")
            try audit("Gespeichert", isSheet: true)
        }
    }

    /// The add flow for several photos (#153). In the Simulator Vision finds nothing to cut out.
    func testSeveralPhotos() throws {
        try inLightAndDark { mode in
            launch(.reset, .samples, mode)
            vestire.skipOnboarding()
            vestire.tap("Kleiderschrank")
            vestire.tap("Teil hinzufügen")
            vestire.tap(vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Drei Beispielfotos'")).firstMatch, name: "Drei Beispielfotos verwenden")
            vestire.see("So klappt es meistens")
            try audit("Freistellen fehlgeschlagen · mehrere Fotos", isSheet: true)
            vestire.tap("Ohne Freistellen speichern")
            vestire.tap(vestire.app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Kategorie'")).firstMatch, name: "Kategorie")
            vestire.tap("Oberteile")
            vestire.see("Überspringen")
            try audit("Angaben · mehrere Fotos", isSheet: true)
            vestire.tap("Teil speichern")
            vestire.see("Nächstes Foto (2 von 3)")
            try audit("Gespeichert · mehrere Fotos", isSheet: true)
            vestire.tap("Nächstes Foto (2 von 3)")
            vestire.see("Das Foto lässt sich nicht laden.")
            try audit("Foto lässt sich nicht laden", isSheet: true)
            vestire.tap("Teil hinzufügen abbrechen")
            vestire.see("Noch 1 Foto offen")
            try audit("Noch Fotos offen", isSheet: true)
            vestire.tap("Beenden")
            vestire.see("13 Teile")
        }
    }

    func testWardrobe() throws {
        try inLightAndDark { mode in
            launch(.reset, .samples, .profile, mode)
            vestire.skipOnboarding()
            vestire.tap("Kleiderschrank")
            vestire.see("12 Teile")
            try audit("Kleiderschrank")
            // Outside the palette of the profile, so with the sentence what goes with it.
            vestire.openItem("Terracotta-Kleid, Kleid")
            vestire.see("So kombinierst du Braun")
            try audit("Kleidungsdetail")
            vestire.tap("Mehr")
            vestire.tap("Bearbeiten")
            vestire.see("Teil bearbeiten")
            try audit("Teil bearbeiten", isSheet: true)
            vestire.tap("Bearbeiten abbrechen")
            vestire.archiveOpenItem()
            // The list is still scrolled down to the dress.
            vestire.scrollUp(to: "Mehr")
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

    func testStoreFailed() throws {
        try inLightAndDark { mode in
            launch(.reset, .brokenStore, mode)
            vestire.tap("Erneut versuchen")
            vestire.see("Hat wieder nicht geklappt. Es wurde nichts gelöscht.")
            try audit("Daten lassen sich nicht öffnen")
        }
    }

    func testStatistik() throws {
        try inLightAndDark { mode in
            launch(.reset, .samples, .month, mode)
            vestire.skipOnboarding()
            vestire.tap("Entdecken")
            vestire.tap("Deine Statistik", inContent: true)
            vestire.see("Mehr getragen.")
            try audit("Statistik")

            launch(.reset, .samples, mode)
            vestire.skipOnboarding()
            vestire.tap("Profil")
            vestire.tap("Deine Statistik", inContent: true)
            vestire.see("Noch keine Statistik.")
            try audit("Statistik leer")
        }
    }

    func testEntdecken() throws {
        try inLightAndDark { mode in
            launch(.reset, .samples, .profile, mode)
            vestire.skipOnboarding()
            vestire.tap("Entdecken")
            vestire.see("Zusammen noch schöner")
            try audit("Entdecken")
            vestire.tap(vestire.colorIdea, name: "colour idea", inContent: true)
            vestire.see("Darum funktioniert")
            try audit("Farbkombination")

            launch(.reset, mode)
            vestire.skipOnboarding()
            vestire.tap("Entdecken")
            vestire.see("Noch 3 Teile")
            try audit("Entdecken ohne Profil und Teile")
        }
    }

    func testKalender() throws {
        try inLightAndDark { mode in
            vestire.resetCalendarPermission()
            launch(.reset, .samples, mode)
            vestire.skipOnboarding()
            vestire.openCalendar()
            try audit("Kalender")
            vestire.connectCalendar(allow: true)
            vestire.see("Fertig")
            try audit("Kalender verbunden")
            vestire.tap("Fertig")
            vestire.tap("Heute")
            vestire.see("Termine: ")
            try audit("Heute mit Terminen")

            vestire.resetCalendarPermission()
            launch(.reset, .samples, mode)
            vestire.skipOnboarding()
            vestire.openCalendar()
            vestire.connectCalendar(allow: false)
            vestire.see("Kein Kalenderzugriff.")
            try audit("Kein Kalenderzugriff")
        }
        // Other tests expect a calendar that iOS hasn't been asked about.
        vestire.resetCalendarPermission()
    }

    // MARK: - Audit

    private func launch(_ options: VestireApp.Start?...) {
        vestire.launch(options.compactMap { $0 })
    }

    /// Runs the steps in both appearances, then reports everything that was found at once.
    private func inLightAndDark(_ steps: (VestireApp.Start?) throws -> Void) throws {
        // Colours don't depend on the text size, so the largest text only runs in Light.
        for mode in isLargestText ? [nil] : [nil, VestireApp.Start.dark] {
            appearance = (mode == nil ? "Hell" : "Dunkel") + (isLargestText ? " · größte Schrift" : "")
            try XCTContext.runActivity(named: appearance) { _ in try steps(mode) }
        }
        XCTAssertEqual(issues.count, 0, "\n" + issues.joined(separator: "\n"))
    }

    private var appearance = ""

    /// Audits what is visible, scrolls on until the end of the page, then back to the top.
    /// A sheet stays where it is, because pulling it down would close it.
    private func audit(_ screen: String, isSheet: Bool = false) throws {
        /// Texts that were completely visible on at least one page of this screen.
        var seen: Set<String> = []
        var covered: [(label: String, page: Int, issue: String)] = []
        var page = try stillPage()
        var count = 0
        while count < (isLargestText ? 25 : 8) {
            count += 1
            seen.formUnion(page.texts.filter { !page.covers($0.frame) }.map(\.label))
            // Contrast in a pass of its own: after the Dynamic Type check, iOS 26.5 reports contrast findings
            // without their element, so the pixel check below can't measure them (nightly run of 14 Dec 2026).
            // Not `.textClipped`: it reports every text in a half-height sheet (iOS draws those at 96 %), text
            // fields and one-line labels that fit, and at the largest size it runs into its own time limit.
            // Its real findings are fixed; `TypographyTests.lineFitsTheFont` keeps the titles from being cut again.
            var passes: [XCUIAccessibilityAuditType] = [[.sufficientElementDescription, .trait], .hitRegion]
            // Not at the largest size: `.dynamicType` changes the text size for a moment, which moves long lists.
            // Colours don't depend on the size, and there `.contrast` ran into its limit of 15 s in 3 of 6 runs
            // on Heute (17 Dec 2026; otherwise it takes less than 2 s).
            if !isLargestText {
                passes[0].insert(.dynamicType)
                passes.append(.contrast)
            }
            for types in passes {
                try performAudit(for: types, on: "\(appearance) · \(screen) · \(count)") { issue in
                    // Text that grows, but only up to a limit: titles, buttons, chips and bar titles (`VFont`), so
                    // long German words don't break. `TypographyTests` checks the limits. Fixed sizes are still
                    // reported. Checked first, because looking up the element takes long.
                    if issue.auditType == .dynamicType, issue.compactDescription.contains("partially") { return true }
                    let label = issue.element?.label ?? ""
                    let frame = issue.element?.frame ?? .null
                    let text = "\(self.appearance) · \(screen) · \(count): \(issue.compactDescription) · „\(label)“ \(frame)"
                    if try self.isException(issue, on: screen, label: label, frame: frame) { return true }
                    // Reason chips beside the screen are reached by scrolling sideways; there are no pixels to measure.
                    if issue.auditType == .contrast, frame.maxX > self.vestire.app.frame.maxX { return true }
                    if issue.auditType == .contrast, page.covers(frame) {
                        covered.append((label, count, text))
                    } else if !self.issues.contains(text) { // A repeated check reports the same finding again.
                        self.issues.append(text)
                        self.attachScreenshot(named: text)
                    }
                    return true
                }
            }
            vestire.app.swipeUp(velocity: .slow)
            let next = try stillPage()
            if next.texts == page.texts { break }
            page = next
        }
        // Behind a bar the contrast can't be measured. That is fine if another page showed the text: either all of
        // it, or (parts of tall buttons aren't in the snapshot) because the page was scrolled on past the bar.
        issues += covered.filter { $0.page == count && !seen.contains($0.label) }.map(\.issue)
        guard !isSheet else { return }
        for _ in 1..<max(count, 2) { vestire.app.swipeDown(velocity: .fast) }
        _ = try stillPage()
    }

    /// On a slow machine the audit sometimes runs into its own time limit. Then, and only then, the same check
    /// runs once more. Findings from before the limit stay: `handler` has already collected them.
    private func performAudit(
        for types: XCUIAccessibilityAuditType, on page: String, _ handler: @escaping (XCUIAccessibilityAuditIssue) throws -> Bool
    ) throws {
        do {
            try vestire.app.performAccessibilityAudit(for: types, handler)
        } catch let error as NSError where Self.isTimeLimit(error) {
            // In the result bundle and (see ui-tests.yml) in the log of the run.
            let note = "Audit retry after time limit: \(name) · \(page) · types \(types.rawValue)"
            print(note)
            try XCTContext.runActivity(named: note) { _ in
                try vestire.app.performAccessibilityAudit(for: types, handler)
            }
        }
    }

    private static func isTimeLimit(_ error: NSError) -> Bool {
        error.domain == "com.apple.xcode.xctest.accessibilityAudit" && error.code == -56
            && error.localizedDescription.contains("failed to complete in time")
    }

    /// Waits until nothing moves any more: while scrolling the audit measures wrong colours.
    private func stillPage() throws -> Page {
        var last: Page?
        for _ in 0..<15 {
            Thread.sleep(forTimeInterval: 0.7)
            let page = try Page(vestire.app)
            if page.texts == last?.texts { return page }
            last = page
        }
        return try XCTUnwrap(last)
    }

    /// Contrast findings that are no problem. Keep the list short, and say why.
    private func isException(
        _ issue: XCUIAccessibilityAuditIssue, on screen: String, label: String, frame: CGRect
    ) throws -> Bool {
        // Measures the picture of a dark blue garment on the dark page instead of its name. The colour is data.
        if issue.auditType == .contrast, label.hasPrefix("Marine Strickpullover") { return true }
        // The garments on Outfitdetail: a square picture with the name below, reported as one element. The
        // picture's colour is data (and the outfit differs from day to day), so only the name is measured.
        var text = frame
        if screen == "Outfitdetail", frame.height > frame.width, frame.width < 100 {
            text = CGRect(x: frame.minX, y: frame.minY + frame.width, width: frame.width, height: frame.height - frame.width)
        }
        // The audit sometimes reports a title that is fine ("Kein Selfie-Upload.", text/primary on the page).
        // So the screenshot decides: text colour against background, measured in the pixels.
        if issue.auditType == .contrast, !label.isEmpty,
           try vestire.app.screenshot().image.textContrast(in: text) >= 4.5 { return true }
        return false
    }

    private func attachScreenshot(named name: String) {
        let attachment = XCTAttachment(screenshot: vestire.app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}

/// The same screens at the largest Dynamic Type size ("AX5").
final class AccessibilityLargeTextUITests: AccessibilityUITests {
    override var isLargestText: Bool { true }
}

/// The texts on the screen and the part of it that no bar covers.
@MainActor
private struct Page {
    struct Text: Equatable {
        let label: String
        let frame: CGRect
    }

    private(set) var texts: [Text] = []
    private var top: CGFloat = 62 // Status bar with the Dynamic Island.
    private var bottom: CGFloat

    init(_ app: XCUIApplication) throws {
        let root = try app.snapshot()
        bottom = root.frame.maxY
        visit(root)
    }

    private mutating func visit(_ element: any XCUIElementSnapshot) {
        switch element.elementType {
        // Buttons too: their label is the text the contrast check measures (e.g. "Alle App-Daten löschen").
        case .staticText where element.frame.height > 0, .button where element.frame.height > 0 && !element.label.isEmpty:
            texts.append(Text(label: element.label, frame: element.frame))
        case .navigationBar: top = max(top, element.frame.maxY)
        case .tabBar: bottom = min(bottom, element.frame.minY)
        default: if element.identifier == "VActionBar" { bottom = min(bottom, element.frame.minY) }
        }
        element.children.forEach { visit($0) }
    }

    func covers(_ frame: CGRect) -> Bool { frame.minY < top || frame.maxY > bottom }
}
