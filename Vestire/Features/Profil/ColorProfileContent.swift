import SwiftUI
import DesignSystem
import VestireCore

/// Flow-06 / 06.1 · Farbprofil: name, AI label and the draping comparison.
/// Used at the end of the onboarding and in Profil → Farbprofil; the caller adds the action bar.
struct ColorProfileContent: View {
    let type: ColorType

    var body: some View {
        OnboardingScreen {
            VStack(alignment: .leading, spacing: VSpacing.s) {
                Text(type.displayName)
                    .vFont(VFont.pageTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text("Deine illustrative Farbrichtung. Probier sie an.")
                    .vFont(VFont.callout)
                    .foregroundStyle(VColor.textSecondary)
                // Visible AI label (A-02, EU AI Act Art. 50).
                VPill("KI-generiert · illustrativ")
            }
            DrapingView(type: type)
        }
    }
}

/// Draping component (`97:423`): the selected colour as fabric below a neutral silhouette,
/// the user's colours against five others, and one sentence about the selected colour.
struct DrapingView: View {
    let type: ColorType

    private enum Segment: Hashable { case own, comparison }

    @State private var segment: Segment = .own
    /// Figma starts with the second own colour (Camel) and the first comparison colour (Eisblau).
    @State private var ownIndex = 1
    @State private var comparisonIndex = 0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var colors: [PaletteColor] { segment == .own ? type.palette : type.comparison }
    private var selectedIndex: Int { segment == .own ? ownIndex : comparisonIndex }
    private var selected: PaletteColor { colors[selectedIndex] }

    private var explanation: String {
        segment == .own ? ColorExplanation.inPalette(selected, type: type) : ColorExplanation.comparison(selected)
    }

    var body: some View {
        VStack(spacing: VSpacing.sm) {
            portrait
            VSegmentedControl(selection: $segment, options: [(.own, "Deine Farben"), (.comparison, "Zum Vergleich")])
            swatches
            explanationCard
        }
        .animation(.easeOut(duration: 0.2), value: selected)
    }

    private var portrait: some View {
        PortraitIllustration(drape: selected)
            .frame(height: dynamicTypeSize.isAccessibilitySize ? 300 : 236)
            .overlay(alignment: .topLeading) {
                HStack(spacing: 6) {
                    Image(systemName: "lock")
                        .font(.system(size: 11, weight: .medium))
                        .accessibilityHidden(true)
                    Text("Beispielfoto · dein Selfie bleibt auf dem iPhone")
                        .vFont(VFont.caption.weight(.medium).limited(to: 22))
                }
                .foregroundStyle(VColor.textSecondary)
                .modifier(ImagePill())
                .padding(VSpacing.sm)
            }
            .overlay(alignment: .bottomTrailing) {
                Text(selected.name)
                    .vFont(VFont.footnote.weight(.semibold).limited(to: 22))
                    .foregroundStyle(VColor.textPrimary)
                    .modifier(ImagePill())
                    .padding(VSpacing.sm)
            }
            .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Neutrale Silhouette mit einem Stoff in \(selected.name)")
            .accessibilityAddTraits(.isImage)
    }

    private var swatches: some View {
        HStack(spacing: 0) {
            ForEach(Array(colors.enumerated()), id: \.element.id) { index, color in
                if index > 0 { Spacer(minLength: 0) }
                swatch(color, isSelected: index == selectedIndex) {
                    if segment == .own { ownIndex = index } else { comparisonIndex = index }
                }
            }
        }
    }

    private func swatch(_ color: PaletteColor, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Circle()
                .fill(color.swiftUIColor)
                .overlay { Circle().strokeBorder(VColor.border, lineWidth: 1) }
                .overlay {
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(VColor.textPrimary)
                            // Dark ink on light colours, light ink on dark ones.
                            .environment(\.colorScheme, color.prefersDarkInk ? .light : .dark)
                    }
                }
                .padding(VSpacing.xs + 1)
                .overlay {
                    if isSelected { Circle().strokeBorder(VColor.textPrimary, lineWidth: 2.5) }
                }
                .frame(width: 56, height: 56)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(color.name)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var explanationCard: some View {
        VStack(alignment: .leading, spacing: VSpacing.xs) {
            Text(explanation)
                .vFont(VFont.subheadline)
                .foregroundStyle(VColor.textPrimary)
            Text(ColorExplanation.disclaimer)
                .vFont(VFont.caption)
                .foregroundStyle(VColor.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: VRadius.image, style: .continuous).strokeBorder(VColor.border, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Label on an image: `surface/card`, padding 6/10, fully rounded.
private struct ImagePill: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
    }
}

#Preview("Light") { ColorProfileContent(type: .fruehling) }
#Preview("Dark") { ColorProfileContent(type: .winter).preferredColorScheme(.dark) }
