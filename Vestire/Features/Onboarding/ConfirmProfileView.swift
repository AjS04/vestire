import SwiftUI
import DesignSystem
import VestireCore

/// Flow-06a · Passt das zu dir? (A-07). The answer changes the colour type or its weight.
struct ConfirmProfileView: View {
    let type: ColorType
    @Binding var feedback: ColorFeedback?
    let onConfirm: () -> Void
    let onRepeat: () -> Void

    var body: some View {
        OnboardingScreen {
            OnboardingTitle(
                title: "Passt das zu dir?",
                intro: "Dein Ergebnis: \(type.displayName). Du kennst dich am besten."
            )
            PaletteSwatchRow(colors: type.palette, label: "Deine Palette")
            VChoiceList(selection: $feedback, options: ColorFeedback.allCases.map { ($0, $0.label) })
            if let note = feedback?.note(for: type) {
                VHintCard(note, systemImage: "info.circle")
            }
            Text("Deine Antwort verfeinert die Vorschläge. Die Einschätzung bleibt illustrativ.")
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
        }
        .vActionBar {
            VButton("Bestätigen", action: onConfirm)
            VButton("Analyse wiederholen", kind: .tertiary, action: onRepeat)
        }
    }
}

private struct ConfirmProfilePreview: View {
    let type: ColorType
    @State var feedback: ColorFeedback? = .fits

    var body: some View {
        ConfirmProfileView(type: type, feedback: $feedback, onConfirm: {}, onRepeat: {})
    }
}

#Preview("Light") { ConfirmProfilePreview(type: .fruehling) }
#Preview("Light · schon kräftig") { ConfirmProfilePreview(type: .winter, feedback: .bolder) }
#Preview("Dark · schon kühl") { ConfirmProfilePreview(type: .sommer, feedback: .cooler).preferredColorScheme(.dark) }
