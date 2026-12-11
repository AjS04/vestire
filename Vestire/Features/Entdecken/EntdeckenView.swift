import SwiftUI
import DesignSystem

/// Entdecken tab: new combinations and, below, the Statistik section (decision D1).
/// Both are placeholders until #22–#24.
struct EntdeckenView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.m) {
                    VPageHeader("Entdecken", subtitle: "Neue Kombinationen und deine Statistik")

                    placeholderCard(
                        systemImage: "sparkles",
                        title: "Neue Kombinationen",
                        message: "Hier findest du bald Outfits aus deinem Schrank, die du noch nie getragen hast."
                    )
                    placeholderCard(
                        systemImage: "chart.bar",
                        title: "Statistik",
                        message: "Hier siehst du bald, was du oft trägst – und was im Schrank wartet."
                    )
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.top, VSpacing.m)
                .padding(.bottom, VSpacing.xl)
            }
            .background(VColor.background)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func placeholderCard(systemImage: String, title: String, message: String) -> some View {
        VCard {
            HStack(alignment: .top, spacing: VSpacing.sm) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(VColor.actionPrimary)
                    .frame(width: 36, height: 36)
                    .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: VSpacing.xs) {
                    Text(title)
                        .vFont(VFont.cardTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(message)
                        .vFont(VFont.callout)
                        .foregroundStyle(VColor.textSecondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview("Light") { EntdeckenView() }
#Preview("Dark") { EntdeckenView().preferredColorScheme(.dark) }
