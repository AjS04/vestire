import SwiftUI

/// Centered empty / no-results state: icon, title, explanation and optional actions.
/// Used for "Leerer Kleiderschrank" (Flow-10a), "Keine Teile gefunden" (10b), "Statistik leer" (20a).
public struct VEmptyState<Actions: View>: View {
    private let systemImage: String
    private let title: LocalizedStringKey
    private let message: LocalizedStringKey
    private let actions: Actions

    public init(
        systemImage: String,
        title: LocalizedStringKey,
        message: LocalizedStringKey,
        @ViewBuilder actions: () -> Actions
    ) {
        self.systemImage = systemImage
        self.title = title
        self.message = message
        self.actions = actions()
    }

    public var body: some View {
        VStack(spacing: VSpacing.m) {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .foregroundStyle(VColor.actionPrimary)
                .frame(width: 88, height: 88)
                .background(VColor.brandSubtle, in: Circle())
                .accessibilityHidden(true)

            VStack(spacing: VSpacing.s) {
                Text(title)
                    .vFont(VFont.sheetTitle)
                    .foregroundStyle(VColor.textPrimary)
                Text(message)
                    .vFont(VFont.callout)
                    .foregroundStyle(VColor.textSecondary)
            }
            .multilineTextAlignment(.center)

            VStack(spacing: VSpacing.s) {
                actions
            }
            .padding(.top, VSpacing.s)
        }
        .padding(.horizontal, VSpacing.page)
        .padding(.vertical, VSpacing.l)
        .frame(maxWidth: 420)
    }
}

extension VEmptyState where Actions == EmptyView {
    public init(systemImage: String, title: LocalizedStringKey, message: LocalizedStringKey) {
        self.init(systemImage: systemImage, title: title, message: message) { EmptyView() }
    }
}

private struct VEmptyStateGallery: View {
    var body: some View {
        VEmptyState(
            systemImage: "hanger",
            title: "Dein Schrank ist noch leer",
            message: "Fotografiere dein erstes Teil. Ab 3 Teilen schlägt Vestire dir Outfits vor."
        ) {
            VButton("Erstes Teil hinzufügen") {}
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(VColor.background)
    }
}

#Preview("Light") { VEmptyStateGallery() }
#Preview("Dark") { VEmptyStateGallery().preferredColorScheme(.dark) }
