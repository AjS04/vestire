import SwiftUI
import DesignSystem

/// Card on Heute while there is no colour profile (Flow-07a). The whole card is the button.
/// With a connected calendar it also names the appointments (O12 reverted with P-04). They only explain
/// the outfit, so the text doesn't claim that they choose it.
struct ColorProfilePrompt: View {
    var namesAppointments = false
    /// Without weather the text can't say that the suggestions follow it.
    var knowsWeather = true
    let action: () -> Void

    private var text: String {
        guard knowsWeather else { return "Noch kein Farbprofil. Damit passen die Vorschläge auch zu deinen Farben." }
        return namesAppointments
            ? "Noch kein Farbprofil. Die Vorschläge achten gerade nur auf das Wetter und nennen deinen Termin."
            : "Noch kein Farbprofil. Die Vorschläge achten gerade nur auf das Wetter."
    }

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: VSpacing.sm) {
                Image(systemName: "paintpalette")
                    .font(.system(size: 18))
                    .foregroundStyle(VColor.actionPrimary)
                    .frame(width: 20, height: 20)
                VStack(alignment: .leading, spacing: VSpacing.xs) {
                    Text(text)
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textPrimary)
                    Text("Farbprofil erstellen →")
                        .vFont(VFont.subheadline.weight(.semibold))
                        .foregroundStyle(VColor.actionPrimary)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(VSpacing.sm)
            .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.vPressable)
        .accessibilityLabel("Farbprofil erstellen")
        .accessibilityHint(text)
    }
}

#Preview("Light") { ColorProfilePrompt {}.padding(VSpacing.page).background(VColor.background) }
#Preview("Dark · mit Kalender") {
    ColorProfilePrompt(namesAppointments: true) {}.padding(VSpacing.page).background(VColor.background).preferredColorScheme(.dark)
}
