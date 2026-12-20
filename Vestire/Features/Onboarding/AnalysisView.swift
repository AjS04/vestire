import SwiftUI
import DesignSystem
import VestireCore

/// Names, icons and states of the three analysis steps, shared by Flow-05 and Flow-05a.
private extension ColorAnalysisStep {
    /// The first step is named after its result, so it needs another wording while it isn't finished (O17).
    func title(isFinished: Bool) -> String {
        switch self {
        case .light: isFinished ? "Licht und Bild geprüft" : "Licht und Bild prüfen"
        case .undertone: "Hautunterton einordnen"
        case .palette: "Deine Palette zusammenstellen"
        }
    }

    var systemImage: String {
        switch self {
        case .light: "checkmark.circle"
        case .undertone: "faceid"
        case .palette: "paintpalette"
        }
    }
}

/// Flow-05 · Analyse (A-02). Shows the step the service is really working on.
/// Leaving the screen cancels the analysis and discards the selfie.
struct AnalysisView: View {
    let selfie: CGImage?
    /// `nil` just before the first step starts.
    let step: ColorAnalysisStep?
    let isDone: Bool

    private var current: ColorAnalysisStep { isDone ? .palette : step ?? .light }

    private var status: String {
        if isDone { return "Fertig. Deine Farben sind da." }
        return switch current {
        case .light: "Licht und Bild werden geprüft."
        case .undertone: "Licht geprüft · Farbnuancen werden eingeordnet."
        case .palette: "Unterton eingeordnet · Deine Palette entsteht."
        }
    }

    var body: some View {
        OnboardingScreen {
            OnboardingTitle(
                title: "Deine Farben nehmen Form an.",
                intro: "Ein ruhiger Moment. Die Analyse läuft nur auf deinem iPhone."
            )
            SelfieImage(image: selfie)
                .frame(height: 216)
                .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
                .accessibilityElement()
                .accessibilityLabel("Dein Selfie")
                .accessibilityAddTraits(.isImage)
            progressCard
            VStack(alignment: .leading, spacing: VSpacing.l) {
                ForEach(ColorAnalysisStep.allCases, id: \.self, content: row)
            }
        }
        .onChange(of: current) { AccessibilityNotification.Announcement(status).post() }
    }

    private var progressCard: some View {
        VStack(alignment: .leading, spacing: VSpacing.m) {
            VAdaptiveStack(spacing: VSpacing.sm) {
                Text("Deine Farbanalyse")
                    .vFont(VFont.bodyEmphasized)
                    .foregroundStyle(VColor.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text("\(current.rawValue + 1) von 3")
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
            HStack(spacing: VSpacing.s) {
                ForEach(ColorAnalysisStep.allCases, id: \.self) { step in
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(step.rawValue <= current.rawValue ? VColor.actionPrimary : VColor.track)
                        .frame(height: 8)
                }
            }
            // Only the bars are animated; changing texts would overlap while fading.
            .vAnimation(.easeOut(duration: 0.25), value: current)
            .accessibilityHidden(true)
            Text(status)
                .vFont(VFont.subheadline)
                .foregroundStyle(VColor.textSecondary)
        }
        .padding(VSpacing.l)
        .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: VRadius.card, style: .continuous).strokeBorder(VColor.border, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }

    private func row(_ step: ColorAnalysisStep) -> some View {
        HStack(spacing: VSpacing.m) {
            Image(systemName: step.systemImage)
                .font(.system(size: 22))
                .foregroundStyle(VColor.textPrimary)
                .frame(width: 24, height: 24)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(step.title(isFinished: isDone || step.rawValue < current.rawValue))
                    .vFont(VFont.bodyEmphasized)
                    .foregroundStyle(VColor.textPrimary)
                Text(state(of: step))
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func state(of step: ColorAnalysisStep) -> String {
        if isDone || step.rawValue < current.rawValue { return "Abgeschlossen" }
        return step == current ? "Wird auf deinem Gerät verarbeitet" : "Als Nächstes"
    }
}

/// Flow-05a · Analyse unterbrochen (A-05): first screen after the app was closed during Flow-05.
struct AnalysisInterruptedView: View {
    /// The step that was running.
    let step: ColorAnalysisStep
    let onRestart: () -> Void
    let onQuestionnaire: () -> Void

    var body: some View {
        OnboardingScreen {
            Image(systemName: "faceid")
                .font(.system(size: 26))
                .foregroundStyle(VColor.actionPrimary)
                .frame(width: 64, height: 64)
                .background(VColor.brandSubtle, in: Circle())
                .accessibilityHidden(true)
            OnboardingTitle(
                title: "Analyse unterbrochen.",
                intro: "Die App wurde geschlossen, bevor deine Farben fertig waren."
            )
            VListGroup(cornerRadius: VRadius.image) {
                ForEach(ColorAnalysisStep.allCases, id: \.self) { row in
                    VListRow(
                        row == .palette ? "Palette zusammenstellen" : row.title(isFinished: row.rawValue < step.rawValue),
                        value: state(of: row),
                        systemImage: row.systemImage
                    )
                }
            }
            VHintCard("Es wurde nichts gespeichert. Dein Selfie wurde verworfen.")
        }
        .vActionBar {
            VButton("Analyse neu starten", action: onRestart)
            VButton("Fragebogen nutzen", kind: .secondary, action: onQuestionnaire)
        }
    }

    private func state(of row: ColorAnalysisStep) -> String {
        if row == step { return "Abgebrochen" }
        return row.rawValue < step.rawValue ? "Fertig" : "Offen"
    }
}

/// The user's selfie, filling its frame. Hidden while the app is not active, because iOS saves a
/// screenshot of the app for the app switcher — the selfie must not end up on disk (A-02).
struct SelfieImage: View {
    let image: CGImage?
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        Color.clear
            .overlay {
                if let image, scenePhase == .active {
                    Image(decorative: image, scale: 1)
                        .resizable()
                        .scaledToFill()
                }
            }
            .background(VColor.brandSubtle)
            .clipped()
    }
}

#Preview("Light · Schritt 1") { AnalysisView(selfie: nil, step: .light, isDone: false) }
#Preview("Light · Schritt 2") { AnalysisView(selfie: nil, step: .undertone, isDone: false) }
#Preview("Dark · Fertig") { AnalysisView(selfie: nil, step: nil, isDone: true).preferredColorScheme(.dark) }
#Preview("Light · unterbrochen") { AnalysisInterruptedView(step: .undertone, onRestart: {}, onQuestionnaire: {}) }
#Preview("Dark · unterbrochen") {
    AnalysisInterruptedView(step: .light, onRestart: {}, onQuestionnaire: {}).preferredColorScheme(.dark)
}
