import SwiftUI
import DesignSystem

/// Flow-04a · Kamera nicht erlaubt (A-04). The flow checks the permission again when the app
/// becomes active (`OnboardingModel.recheckCamera`).
struct CameraDeniedView: View {
    let onQuestionnaire: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        OnboardingScreen {
            Image(systemName: "camera")
                .font(.system(size: 26))
                .foregroundStyle(VColor.actionPrimary)
                .frame(width: 64, height: 64)
                .background(VColor.brandSubtle, in: Circle())
                .accessibilityHidden(true)
            OnboardingTitle(
                title: "Die Kamera ist aus.",
                intro: "Vestire darf gerade nicht auf deine Kamera zugreifen. Kein Problem – es gibt zwei Wege weiter."
            )
            VListGroup(cornerRadius: VRadius.image) {
                VListRow("In den Einstellungen erlauben", value: "Kamera", systemImage: "gearshape", action: openSettings)
                VListRow("Drei Fragen statt Selfie", value: "ca. 1 Min.", systemImage: "paintpalette", action: onQuestionnaire)
            }
            VHintCard("Wenn du später ein Selfie machst, wird es nur auf deinem iPhone verarbeitet.")
        }
        .vActionBar {
            VButton("Kamera in Einstellungen erlauben", action: openSettings)
            VButton("Fragebogen statt Selfie", kind: .secondary, action: onQuestionnaire)
        }
    }

    private func openSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        openURL(url)
    }
}

/// Stands in for Flow-04 until the selfie analysis exists (A-02, #2). Doesn't touch the camera.
struct SelfiePlaceholderView: View {
    let onQuestionnaire: () -> Void
    let onLater: () -> Void

    var body: some View {
        OnboardingScreen {
            OnboardingTitle(
                title: "Selfie folgt",
                intro: "Die Farbanalyse per Selfie kommt bald. Bis dahin reichen drei kurze Fragen."
            )
            VPrivacyLine("Deine Selfies bleiben auf deinem iPhone. Die Farbanalyse erfolgt direkt auf deinem Gerät.")
        }
        .vActionBar {
            VButton("Drei Fragen beantworten", action: onQuestionnaire)
            VButton("Vielleicht später", kind: .tertiary, action: onLater)
        }
    }
}

#Preview("Light · Kamera aus") { CameraDeniedView {} }
#Preview("Dark · Kamera aus") { CameraDeniedView {}.preferredColorScheme(.dark) }
#Preview("Light · Selfie folgt") { SelfiePlaceholderView(onQuestionnaire: {}, onLater: {}) }
#Preview("Dark · Selfie folgt") { SelfiePlaceholderView(onQuestionnaire: {}, onLater: {}).preferredColorScheme(.dark) }
