import SwiftUI
import DesignSystem

/// Flow-01 · Willkommen. No login button: Vestire has no accounts (decision O2).
struct WelcomeView: View {
    let onStart: () -> Void
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        OnboardingScreen {
            WardrobeIllustration()
                .frame(height: dynamicTypeSize.isAccessibilitySize ? 200 : 350)
            VPill("Deine Kleidung. Neu entdeckt.")
            VStack(alignment: .leading, spacing: VSpacing.m) {
                Text("Mehr du.\nWeniger Grübeln.")
                    .vFont(VFont.screenTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityLabel("Mehr du. Weniger Grübeln.")
                    .accessibilityAddTraits(.isHeader)
                Text("Trag, was du schon liebst. Entdecke Outfits aus deinem Kleiderschrank – passend zu deinen Farben und deinem Tag.")
                    .vFont(VFont.body)
                    .foregroundStyle(VColor.textSecondary)
            }
        }
        .vActionBar {
            VButton("Jetzt starten", action: onStart)
        }
    }
}

#Preview("Light") { WelcomeView {} }
#Preview("Dark") { WelcomeView {}.preferredColorScheme(.dark) }
