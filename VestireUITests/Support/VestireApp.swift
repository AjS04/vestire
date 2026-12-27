import XCTest

/// Drives Vestire in the UI tests. Every launch uses the isolated test data of `UITestEnvironment`
/// (app target, DEBUG only), never the data of the installed app.
@MainActor
struct VestireApp {
    enum Start: String {
        /// No stored data.
        case reset = "-uitest-reset"
        /// The twelve sample items (together with `reset`).
        case samples = "-uitest-samples"
        /// Also "Ledergürtel", which goes with every outfit in any weather (together with `samples`).
        case accessory = "-uitest-accessory"
        /// All sample items are archived (together with `samples`).
        case archived = "-uitest-archived"
        /// Every item was worn 12 days ago (together with `samples`).
        case history = "-uitest-history"
        /// Outfits and single items worn in the last weeks, for Statistik (together with `samples`).
        case month = "-uitest-month"
        /// Colour profile "Klarer Winter", the result of the questionnaire with the default answers.
        case profile = "-uitest-profile"
        /// "Dunkel" is chosen under Profil → Erscheinungsbild.
        case dark = "-uitest-dark"
        /// Analysis steps stay visible for 4 s, long enough to close the app during one.
        case slowAnalysis = "-uitest-slow-analysis"
        /// Weather from 4 hours ago; refreshing failed offline.
        case staleWeather = "-uitest-weather-stale"
        /// No weather known; refreshing failed offline.
        case noWeather = "-uitest-weather-offline"
        /// iOS has never asked for the location; the weather itself stays fixed.
        case locationUnasked = "-uitest-location-unasked"
        /// The database file is damaged (with `reset`).
        case brokenStore = "-uitest-broken-store"
    }

    /// Generous, because CI machines are slow; a wait ends as soon as the element is there.
    static let timeout: TimeInterval = 30

    let app = XCUIApplication()

    /// Added to every launch, e.g. the text size.
    var extraArguments: [String] = []

    /// The largest Dynamic Type size. Buttons can then be below the screen, so `tap` scrolls to them.
    var isLargestText = false

    /// The last button tapped, until the screen after it was seen (see `appears`).
    private let lastTap = LastTap()

    /// Call it in `setUp` with the test's `name`: a tap that gets lost is then repeated once (see `appears`).
    /// Not for tests that check a tap itself; without this call there is never a second tap.
    func allowSecondTap(in test: String) { lastTap.test = test }

    /// For single tests that check a tap itself: disabled buttons, fast typing.
    func forbidSecondTap() { lastTap.test = nil }

    /// Never tapped a second time: that would hide a first tap that did nothing, or an outfit counted twice.
    private static let wearButtons: Set = ["Anziehen", "Angezogen", "Als getragen markieren", "Diese Kombination anziehen"]

    /// Without `.reset` this is a relaunch: the data of the previous launch is still there.
    func launch(_ options: Start...) { launch(options) }

    func launch(_ options: [Start]) {
        lastTap.button = nil
        app.launchArguments = ["-uitest", "-AppleLanguages", "(de)", "-AppleLocale", "de_DE"] + options.map(\.rawValue) + extraArguments
            + (isLargestText ? ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"] : [])
        app.launchEnvironment["TZ"] = Self.middayTimeZone
        app.launch()
    }

    /// The app runs in a time zone where it is midday now, so no test comes near midnight: there "later
    /// today" is over soon, and an outfit worn before midnight is yesterday's. Set once per run (at most
    /// about an hour), so a relaunch stays on the same day.
    private static let middayTimeZone: String = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let hoursAhead = 12 - calendar.component(.hour, from: .now)
        // POSIX counts the other way round: "Etc/GMT-3" is three hours ahead of GMT.
        return hoursAhead == 0 ? "Etc/GMT" : String(format: "Etc/GMT%+d", -hoursAhead)
    }()

    // MARK: - Looking

    /// First element of any kind whose label contains the text.
    func element(_ text: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    func see(_ text: String, file: StaticString = #filePath, line: UInt = #line) {
        see(element(text), text, file: file, line: line)
    }

    /// The same for an element that a text alone doesn't find. Use it instead of `waitForExistence` for what a tap
    /// leads to: only here a lost tap is repeated.
    func see(_ element: XCUIElement, _ name: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(appears(element), "Not shown: \(name)", file: file, line: line)
    }

    /// Call it after `see`, when the new screen is there.
    func dontSee(_ text: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertTrue(element(text).waitForNonExistence(timeout: Self.timeout), "Still shown: \(text)", file: file, line: line)
    }

    // MARK: - Tapping

    /// Taps behind the last letter, so that typing appends (a tap in the middle puts the cursor there).
    func tapEnd(of field: XCUIElement) {
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.98, dy: 0.85)).tap()
    }

    /// Taps a button with exactly this label. If it is in the scrolling content, it is first moved
    /// above the action bar, which would otherwise catch the tap.
    func tap(_ label: String, inContent: Bool = false, file: StaticString = #filePath, line: UInt = #line) {
        tap(app.buttons[label].firstMatch, name: label, inContent: inContent, file: file, line: line)
    }

    func tap(
        _ button: XCUIElement, name: String, inContent: Bool = false, file: StaticString = #filePath, line: UInt = #line
    ) {
        guard appears(button) else {
            return XCTFail("No button: \(name)", file: file, line: line)
        }
        if inContent {
            let limit = app.frame.maxY - 200
            for _ in 0..<6 where button.frame.maxY > limit { app.swipeUp(velocity: .slow) }
        }
        waitUntilStill(button)
        if isLargestText {
            for attempt in 0..<20 where !canTap(button) {
                // Above the screen or below it; the status bar ends at 62 pt. A multi-line text field
                // off-screen has no frame at all (inf, inf, 0, 0): look above first, then below.
                let isAbove = button.frame.isEmpty ? attempt < 10 : button.frame.minY < 62
                if isAbove { app.swipeDown() } else { app.swipeUp(velocity: .slow) }
            }
        }
        XCTAssertTrue(becomesTappable(button), "Not tappable: \(name)", file: file, line: line)
        lastTap.button = Self.wearButtons.contains(name) ? nil : button
        lastTap.name = name
        lastTap.frame = button.frame
        button.tap()
    }

    /// Picks one of several choices, e.g. "Dunkel" under Erscheinungsbild, and checks that it is selected.
    func select(_ label: String, file: StaticString = #filePath, line: UInt = #line) {
        tap(label, file: file, line: line)
        let selected = app.buttons.matching(NSPredicate(format: "label == %@ AND selected == true", label)).firstMatch
        XCTAssertTrue(appears(selected), "Not selected: \(label)", file: file, line: line)
    }

    /// Waits for what the last tap leads to. Sometimes the simulator registers its touchscreen twice and cancels
    /// the touch, so the app never gets the tap (runs 51599557083 and 51919323707; "unknown digitizer" in the
    /// simulator's log). So if nothing has come after 10 s and the tapped button is still there, unchanged, it is
    /// tapped once more. The same button needing this in two different runs counts as a bug in the app.
    private func appears(_ element: XCUIElement) -> Bool {
        defer { lastTap.button = nil }
        guard let button = lastTap.button, lastTap.mayRepeat else { return element.waitForExistence(timeout: Self.timeout) }
        if element.waitForExistence(timeout: 10) { return true }
        if button.exists, canTap(button), !button.isSelected, button.frame == lastTap.frame {
            secondTap(on: lastTap.name) { button.tap() }
        }
        return element.waitForExistence(timeout: Self.timeout)
    }

    /// At most one per test, and always in the result bundle and in the log of the run (see ui-tests.yml).
    private func secondTap(on name: String, _ tap: () -> Void) {
        guard let test = lastTap.test, !lastTap.isRepeated else { return }
        lastTap.isRepeated = true
        let note = "Second tap: \(test) · \(name)"
        print(note)
        XCTContext.runActivity(named: note) { _ in tap() }
    }

    /// Asking for `isHittable` fails the test on the spot if the element has no valid position, e.g. while a
    /// sheet above it is closing (run 51599557083). So look at the position first, every time.
    func canTap(_ element: XCUIElement) -> Bool {
        let frame = element.frame
        return !frame.isEmpty && frame.origin.x.isFinite && frame.origin.y.isFinite && element.isHittable
    }

    private func becomesTappable(_ button: XCUIElement) -> Bool {
        let deadline = Date.now.addingTimeInterval(Self.timeout)
        repeat {
            if button.exists, canTap(button) { return true }
            Thread.sleep(forTimeInterval: 0.2)
            waitUntilStill(button)
        } while Date.now < deadline
        return false
    }

    /// While a screen appears, a button moves or has no valid position yet. A tap then gets lost.
    private func waitUntilStill(_ element: XCUIElement) {
        let deadline = Date.now.addingTimeInterval(10)
        var last = CGRect.null
        while Date.now < deadline, element.exists {
            let frame = element.frame
            if !frame.isEmpty, frame == last { return }
            last = frame
            Thread.sleep(forTimeInterval: 0.1)
        }
    }

    /// Taps a button that opens the next screen and waits for a text on it.
    func tap(_ label: String, opens text: String, file: StaticString = #filePath, line: UInt = #line) {
        tap(label, file: file, line: line)
        see(text, file: file, line: line)
    }

    // MARK: - Typing

    /// Types into the field that has the keyboard and checks that every letter arrived. A "\n" at the end is
    /// pressed after that and closes the keyboard. `expected` is the whole text of the field afterwards; without
    /// it, the text so far plus the new one.
    func type(
        _ text: String, into field: XCUIElement, expecting expected: String? = nil, file: StaticString = #filePath, line: UInt = #line
    ) {
        let submits = text.hasSuffix("\n")
        let typed = submits ? String(text.dropLast()) : text
        let before = (field.value as? String).flatMap { $0 == field.placeholderValue ? "" : $0 } ?? ""
        field.typeText(typed)
        guard shows(expected ?? before + typed, in: field, file: file, line: line), submits else { return }
        field.typeText("\n")
        XCTAssertTrue(app.keyboards.firstMatch.waitForNonExistence(timeout: Self.timeout), "Keyboard still open", file: file, line: line)
    }

    /// Generous, because on a slow CI machine a single look at the field has taken more than 4 s (runs
    /// 51284225307 and 51599557083). The message says whether letters are missing or only came late.
    private func shows(_ text: String, in field: XCUIElement, file: StaticString, line: UInt) -> Bool {
        let complete = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", text), object: field)
        if XCTWaiter.wait(for: [complete], timeout: Self.timeout) == .completed { return true }
        let found = field.value as? String ?? ""
        XCTFail(
            found == text
                ? "Text late: \"\(text)\" is right, but was not seen within \(Int(Self.timeout)) s"
                : "Text wrong after \(Int(Self.timeout)) s: \"\(found)\" instead of \"\(text)\"",
            file: file, line: line
        )
        return false
    }

    /// System back button of the current screen.
    func goBack() {
        lastTap.button = nil
        app.navigationBars.buttons.firstMatch.tap()
    }
}

@MainActor
private final class LastTap {
    var button: XCUIElement?
    var name = ""
    var frame = CGRect.null
    /// Nil: this test never taps twice.
    var test: String?
    var isRepeated = false

    var mayRepeat: Bool { test != nil && !isRepeated }
}

// MARK: - Steps used by several tests

extension VestireApp {
    static let questionnaireLink = "Lieber ohne Selfie? Drei Fragen beantworten"

    /// 01 Willkommen → 03 Deine Farben, without connecting the weather.
    func goToColors() {
        tap("Jetzt starten", opens: "Dein Tag. Dein")
        tap("Vorerst überspringen", opens: "Farben, die dich")
    }

    /// 01 Willkommen → first question.
    func goToQuestionnaire() {
        goToColors()
        tap(Self.questionnaireLink, inContent: true)
        see("Venen")
    }

    /// Answers the three questions. The default gives "Klarer Winter".
    func answer(_ veins: String = "Eher bläulich", _ jewellery: String = "Silber", _ contrast: String = "Eher stark") {
        tap(veins)
        tap("Weiter")
        tap(jewellery)
        tap("Weiter")
        tap(contrast)
        tap("Ergebnis ansehen")
    }

    /// Leaves the onboarding at the first step. The app then shows the Kleiderschrank, as after every start (#153).
    func skipOnboarding() {
        tap("Einführung schließen")
        see("Heute")
    }

    /// For tests that start on Heute, the second tab.
    func skipOnboardingToHeute() {
        skipOnboarding()
        tap("Heute")
    }

    /// The name field of Angaben and Teil bearbeiten. It wraps onto several lines, so iOS reports it
    /// as a text view rather than a text field.
    var nameField: XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(
            format: "(elementType == %d OR elementType == %d) AND label == %@",
            XCUIElement.ElementType.textField.rawValue, XCUIElement.ElementType.textView.rawValue, "Name des Kleidungsstücks"
        )).firstMatch
    }

    /// Tile in the Kleiderschrank, e.g. "Dunkle Jeans, Hose".
    func tile(_ label: String) -> XCUIElement { app.buttons[label].firstMatch }

    /// Kleiderschrank → Kleidungsdetail.
    func openItem(_ label: String, file: StaticString = #filePath, line: UInt = #line) {
        // The grid loads its tiles while scrolling. With the largest text only the first one or two are there.
        if isLargestText, tile(label).waitForNonExistence(timeout: 1) {
            for _ in 0..<15 where !tile(label).exists { app.swipeUp() }
        }
        tap(label, inContent: true, file: file, line: line)
        see("Kleidungsdetail", file: file, line: line)
    }

    /// Back up a long page until the button in its header is on the screen. One swipe is not always enough.
    func scrollUp(to label: String) {
        let button = app.buttons[label].firstMatch
        for _ in 0..<10 where !canTap(button) { app.swipeDown(velocity: .fast) }
    }

    /// Down a long page until the button is on the screen. Chips in a grid don't exist before that.
    func scrollDown(to label: String) {
        let button = app.buttons[label].firstMatch
        for _ in 0..<10 where !button.exists || !canTap(button) { app.swipeUp(velocity: .slow) }
    }

    /// Kleidungsdetail → "…" → "Teil archivieren" → confirm. Ends in the Kleiderschrank with the toast.
    func archiveOpenItem(file: StaticString = #filePath, line: UInt = #line) {
        tap("Mehr", file: file, line: line)
        tap("Teil archivieren", file: file, line: line)
        tap("Archivieren", file: file, line: line)
        see("Archiviert", file: file, line: line)
    }

    /// Opens "Mehr" right after `archiveOpenItem`, puts a finger on the row and lifts it when the toast is gone.
    /// So the toast always goes during the touch, on a slow machine, too. `false`: the toast went before that.
    func touchMenuRowWhileToastGoes(_ row: String) -> Bool {
        let start = Date.now
        tap("Mehr")
        let button = app.buttons[row].firstMatch
        guard button.waitForExistence(timeout: Self.timeout), element("Archiviert").exists else { return false }
        // The toast stays for 10 s and takes a moment to fade.
        button.press(forDuration: max(1, 11.5 - Date.now.timeIntervalSince(start)))
        return true
    }

    /// The outfit on Heute. Its label ends with the item names: "…, 3 Teile: Pullover, Jeans, Sneaker".
    var outfitCard: XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS ' Teile: '")).firstMatch
    }

    /// First colour idea on Entdecken: "Reinweiß trifft Königsblau: Pullover, Jeans, Sneaker".
    var colorIdea: XCUIElement {
        app.buttons.matching(NSPredicate(format: "label CONTAINS ' trifft '")).firstMatch
    }

    /// Heute card → Outfitdetail.
    func openOutfit(file: StaticString = #filePath, line: UInt = #line) {
        tap(outfitCard, name: "outfit card", file: file, line: line)
        see("Outfitdetail", file: file, line: line)
    }

    /// Profil tab → Farbprofil.
    func openColorProfile() {
        tap("Profil")
        let row = app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Farbprofil'")).firstMatch
        tap(row, name: "Farbprofil")
    }

    /// Picks one of the drawn test portraits on Flow-04 ("Warm", "Kühl", "Zu dunkel").
    func usePortrait(_ name: String, file: StaticString = #filePath, line: UInt = #line) {
        // The first tap is sometimes lost while the camera starts; `tap` then repeats it.
        tap("Testporträt verwenden", inContent: true, file: file, line: line)
        tap(name, file: file, line: line)
    }

    /// 03 Deine Farben → consent → system camera prompt → 04.
    /// Call `resetCameraPermission()` before launching.
    func agreeAndOpenCamera(allow: Bool, file: StaticString = #filePath, line: UInt = #line) {
        tap("Farbanalyse starten", file: file, line: line)
        see("Bevor du ein Selfie machst", file: file, line: line)
        tap("Einwilligen und Kamera öffnen", file: file, line: line)

        let alert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: Self.timeout), "No camera prompt", file: file, line: line)
        // English or German, depending on the simulator.
        let refuse = NSPredicate(format: "label BEGINSWITH 'Don' OR label BEGINSWITH 'Nicht'")
        let accept = NSPredicate(format: "label IN {'Allow', 'OK', 'Erlauben'}")
        alert.buttons.matching(allow ? accept : refuse).firstMatch.tap()
    }

    func resetCameraPermission() {
        app.resetAuthorizationStatus(for: .camera)
    }

    /// Profil → Kalender. Call `resetCalendarPermission()` before launching, so iOS asks again.
    func openCalendar(file: StaticString = #filePath, line: UInt = #line) {
        tap("Profil", file: file, line: line)
        // At large text sizes the row is below the screen.
        tap(app.buttons["Kalender"].firstMatch, name: "Kalender", inContent: true, file: file, line: line)
        see("Dein Tag im Blick.", file: file, line: line)
    }

    /// "Ausgewählte Kalender verbinden" → the iOS prompt for full calendar access (P-04).
    /// XCUITest can't run `simctl privacy`, so the test answers the real prompt instead.
    func connectCalendar(allow: Bool, file: StaticString = #filePath, line: UInt = #line) {
        tap("Ausgewählte Kalender verbinden", file: file, line: line)
        let alert = XCUIApplication(bundleIdentifier: "com.apple.springboard").alerts.firstMatch
        XCTAssertTrue(alert.waitForExistence(timeout: Self.timeout), "No calendar prompt", file: file, line: line)
        // English or German, depending on the simulator.
        let refuse = NSPredicate(format: "label BEGINSWITH 'Don' OR label BEGINSWITH 'Nicht'")
        let accept = NSPredicate(format: "label CONTAINS 'Full Access' OR label CONTAINS 'Vollzugriff' OR label CONTAINS 'vollen Zugriff' OR label CONTAINS 'Vollen Zugriff'")
        // iOS builds this prompt in stages (with a preview of the calendar); a tap while it appears gets lost.
        let answer = alert.buttons.matching(allow ? accept : refuse).firstMatch
        waitUntilStill(alert)
        answer.tap()
        if !alert.waitForNonExistence(timeout: 10) {
            waitUntilStill(alert)
            secondTap(on: "calendar prompt of iOS") { answer.tap() }
        }
        XCTAssertTrue(alert.waitForNonExistence(timeout: Self.timeout), "Calendar prompt still open", file: file, line: line)
    }

    /// Ends the app; iOS asks again at the next "verbinden".
    func resetCalendarPermission() {
        app.resetAuthorizationStatus(for: .calendar)
    }
}
