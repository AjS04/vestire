import SwiftUI
import DesignSystem

/// One number with its label (Flow-16, Flow-20).
struct StatCard: View {
    let value: String
    let label: String
    var surface: Color = VColor.card

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text(value)
                .vFont(VFont.detailTitle)
                .foregroundStyle(VColor.textPrimary)
            Text(label)
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
        }
        .padding(VSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(surface, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

private struct StatCardPreview: View {
    var body: some View {
        HStack {
            StatCard(value: "12×", label: "getragen")
            StatCard(value: "8", label: "Teile wiederentdeckt", surface: VColor.brandSubtle)
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { StatCardPreview() }
#Preview("Dark") { StatCardPreview().preferredColorScheme(.dark) }
