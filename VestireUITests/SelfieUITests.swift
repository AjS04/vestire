import XCTest

/// Selfie analysis (Flows 04–06) with the drawn test portraits of DEBUG builds.
/// The Simulator has no camera, so preview and shutter are tested on a device (see docs/status.md).
@MainActor
final class SelfieUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
        vestire.resetCameraPermission()
    }

    /// A-02: portrait → analysis → result, repeat, too dark → hint.
    func testSelfiePath() {
        vestire.launch(.reset)
        vestire.goToColors()
        vestire.agreeAndOpenCamera(allow: true)
        vestire.see("Du im besten Licht.")
        vestire.usePortrait("Warm")
        vestire.see("Warmer Frühling")
        vestire.see("KI-generiert · illustrativ")
        vestire.see("Dein Selfie mit einem Stoff")

        vestire.tap("Meinen Kleiderschrank entdecken")
        vestire.tap("Analyse wiederholen")
        vestire.see("Du im besten Licht.")
        vestire.usePortrait("Kühl")
        vestire.see("Klarer Winter")
        vestire.tap("Meinen Kleiderschrank entdecken")
        vestire.tap("Bestätigen")
        vestire.tap("Heute")
        vestire.see("Farbprofil: Klarer Winter")

        // From Profil. The consent was already given; the selfie itself is gone.
        vestire.openColorProfile()
        vestire.see("Neutrale Silhouette")
        vestire.tap("Selfie-Analyse", inContent: true)
        vestire.see("Du im besten Licht.")
        vestire.usePortrait("Zu dunkel")
        vestire.see("Zu dunkel – bitte bei Tageslicht wiederholen.")
        vestire.tap("Farbanalyse schließen")
        vestire.see("Klarer Winter")
    }

    /// A-05: the app is closed during the analysis.
    func testInterruptedAnalysis() {
        vestire.launch(.reset, .slowAnalysis)
        vestire.goToColors()
        vestire.agreeAndOpenCamera(allow: true)
        vestire.usePortrait("Warm")
        vestire.see("1 von 3")
        vestire.app.terminate()

        vestire.launch(.slowAnalysis)
        vestire.see("Analyse unterbrochen.")
        vestire.see("Licht und Bild prüfen")
        vestire.tap("Analyse neu starten")
        vestire.see("Du im besten Licht.")
        vestire.usePortrait("Warm")
        vestire.see("2 von 3")
        vestire.app.terminate()

        vestire.launch()
        vestire.see("Analyse unterbrochen.")
        vestire.see("Licht und Bild geprüft")
        vestire.tap("Fragebogen nutzen")
        vestire.see("Venen")
        vestire.tap("Einführung schließen")
        vestire.tap("Heute")
        vestire.see("Farbprofil erstellen")

        vestire.launch()
        vestire.see("Hier beginnt dein Kleiderschrank")
        vestire.dontSee("Analyse unterbrochen.")
    }

    /// A-04: refused in the system prompt.
    func testCameraDenied() {
        vestire.launch(.reset)
        vestire.goToColors()
        vestire.agreeAndOpenCamera(allow: false)
        vestire.see("Die Kamera ist aus.")

        vestire.tap("Kamera in Einstellungen erlauben")
        let settings = XCUIApplication(bundleIdentifier: "com.apple.Preferences")
        XCTAssertTrue(settings.wait(for: .runningForeground, timeout: VestireApp.timeout))
        vestire.app.activate()
        vestire.see("Die Kamera ist aus.")
        vestire.tap("Fragebogen statt Selfie")
        vestire.see("Venen")
    }
}
