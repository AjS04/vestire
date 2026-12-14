import SwiftUI
import DesignSystem

/// Entdecken tab: new combinations (placeholder until #22) and the way to Statistik (R11).
struct EntdeckenView: View {
    private enum Route: Hashable { case statistics }

    var onOpenToday: () -> Void = {}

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
                    NavigationLink(value: Route.statistics) { StatistikCard() }
                        .buttonStyle(.plain)
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.top, VSpacing.m)
                .padding(.bottom, VSpacing.xl)
            }
            .background(VColor.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .statistics: StatistikView(onShowToday: onOpenToday)
                }
            }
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
