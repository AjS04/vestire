import SwiftUI
import DesignSystem

/// Way to Statistik on the Entdecken tab (R11). Content of a link.
struct StatistikCard: View {
    var body: some View {
        VCard {
            HStack(spacing: VSpacing.sm) {
                Image(systemName: "chart.bar")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(VColor.actionPrimary)
                    .frame(width: 40, height: 40)
                    .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                VStack(alignment: .leading, spacing: VSpacing.xs) {
                    Text("Deine Statistik")
                        .vFont(VFont.bodyEmphasized)
                        .foregroundStyle(VColor.textPrimary)
                    Text("Was du oft trägst – und was im Schrank wartet.")
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(VColor.textPrimary)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Deine Statistik")
        .accessibilityHint("Zeigt, was du oft trägst und was im Schrank wartet.")
    }
}

#Preview("Light") { StatistikCard().padding(VSpacing.page).background(VColor.background) }
#Preview("Dark") { StatistikCard().padding(VSpacing.page).background(VColor.background).preferredColorScheme(.dark) }
