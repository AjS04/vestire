import SwiftUI
import DesignSystem

/// Card on Heute while there is no colour profile (Flow-07a). The whole card is the button.
/// Mentions only the weather until the calendar (P-04, #28) is connected.
struct ColorProfilePrompt: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: VSpacing.sm) {
                Image(systemName: "paintpalette")
                    .font(.system(size: 18))
                    .foregroundStyle(VColor.actionPrimary)
                    .frame(width: 20, height: 20)
                VStack(alignment: .leading, spacing: VSpacing.xs) {
                    Text("Noch kein Farbprofil. Die Vorschläge achten gerade nur auf das Wetter.")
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
        .buttonStyle(.plain)
        .accessibilityLabel("Farbprofil erstellen")
        .accessibilityHint("Noch kein Farbprofil. Die Vorschläge achten gerade nur auf das Wetter.")
    }
}

#Preview("Light") { ColorProfilePrompt {}.padding(VSpacing.page).background(VColor.background) }
#Preview("Dark") { ColorProfilePrompt {}.padding(VSpacing.page).background(VColor.background).preferredColorScheme(.dark) }
