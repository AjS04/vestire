import SwiftUI
import DesignSystem
import VestireCore

/// Flow-03 · Deine Farben. Leads to the selfie (after consent) or to the questionnaire.
struct YourColorsView: View {
    let onStart: () -> Void
    let onQuestionnaire: () -> Void
    let onLater: () -> Void

    var body: some View {
        OnboardingScreen {
            OnboardingTitle(title: "Farben, die dich zum Strahlen bringen.")
            PortraitIllustration(drape: ColorType.fruehling.palette[1])
                // Figma: 260. Lower, so the link to the questionnaire is visible without scrolling.
                .frame(height: 236)
                .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
                .accessibilityHidden(true)
            PaletteSwatchRow(colors: ColorType.fruehling.palette, label: "Beispielpalette")
            Text("Ein Selfie bei Tageslicht gibt dir eine persönliche Farbrichtung. Für neue Ideen mit den Kleidungsstücken, die du bereits hast.")
                .vFont(VFont.body)
                .foregroundStyle(VColor.textSecondary)
            VStack(alignment: .leading, spacing: VSpacing.s) {
                VPrivacyLine("Deine Selfies bleiben auf deinem iPhone. Die Farbanalyse erfolgt direkt auf deinem Gerät.")
                Button(action: onQuestionnaire) {
                    Text("Lieber ohne Selfie? Drei Fragen beantworten")
                        .vFont(VFont.subheadline.weight(.semibold))
                        .foregroundStyle(VColor.actionPrimary)
                        .multilineTextAlignment(.leading)
                        .frame(minHeight: VSize.minTouchTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .vActionBar {
            VButton("Farbanalyse starten", action: onStart)
            VButton("Vielleicht später", kind: .tertiary, action: onLater)
        }
    }
}

#Preview("Light") { YourColorsView(onStart: {}, onQuestionnaire: {}, onLater: {}) }
#Preview("Dark") { YourColorsView(onStart: {}, onQuestionnaire: {}, onLater: {}).preferredColorScheme(.dark) }
