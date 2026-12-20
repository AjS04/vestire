import SwiftUI
import DesignSystem
import VestireCore

/// One row of "Warum dieses Outfit?"
struct WhyReason: Identifiable {
    enum Kind: String {
        case weather = "Wetter", occasion = "Termine", colors = "Deine Farben", variety = "Abwechslung"
    }

    let kind: Kind
    let systemImage: String
    let headline: String
    let text: String
    /// Garment colours, only for `colors`.
    var swatches: [String] = []
    var id: Kind { kind }
}

/// "Warum dieses Outfit?" (Flow-07.1): only the reasons that apply, and "Passt das zu dir?".
/// The answer is stored, it doesn't change any rule in v1.
struct WhyOutfitSheet: View {
    let title: String
    let itemCount: Int
    let reasons: [WhyReason]
    let answer: OutfitFeedback.Answer?
    let onAnswer: (OutfitFeedback.Answer) -> Void

    @Environment(\.dismiss) private var dismiss

    /// The page margin, like every other screen (specs 6.7 had 20 pt; #115).
    private static let padding: CGFloat = VSpacing.page
    private static let rowSpacing: CGFloat = VSpacing.sm

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Self.rowSpacing) {
                header
                if reasons.isEmpty {
                    Text("Ohne Wetter und Farbprofil wählt Vestire eine ausgewogene Kombination aus deinem Schrank.")
                        .vFont(VFont.subheadline)
                        .foregroundStyle(VColor.textPrimary)
                }
                ForEach(reasons, content: row)
                Rectangle().fill(VColor.border).frame(height: 1)
                feedback
                note
            }
            .padding(.horizontal, Self.padding)
            .padding(.top, VSpacing.l)
            .padding(.bottom, VSpacing.m)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VButton("Verstanden") { dismiss() }
                .padding(.horizontal, Self.padding)
                .padding(.vertical, VSpacing.s)
                .background(VColor.card)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .presentationBackground(VColor.card)
        .presentationCornerRadius(VRadius.sheet)
    }

    private var header: some View {
        HStack(alignment: .top, spacing: VSpacing.sm) {
            VStack(alignment: .leading, spacing: VSpacing.xs) {
                Text("Warum dieses Outfit?")
                    .vFont(VFont.sheetTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text("\(title) · \(OutfitReasons.countLabel(itemCount))")
                    .vFont(VFont.subheadline)
                    .foregroundStyle(VColor.textSecondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(VColor.textPrimary)
                    .frame(width: VSize.minTouchTarget, height: VSize.minTouchTarget)
                    .background(VColor.background, in: Circle())
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Schließen")
        }
    }

    private func row(_ reason: WhyReason) -> some View {
        HStack(alignment: .top, spacing: VSpacing.sm) {
            Image(systemName: reason.systemImage)
                .font(.system(size: 18))
                .foregroundStyle(VColor.textPrimary)
                .frame(width: 40, height: 40)
                .background(tileColor(reason.kind), in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(reason.kind.rawValue.uppercased())
                    .vFont(VFont.captionEmphasized)
                    .foregroundStyle(VColor.textSecondary)
                Text(reason.headline)
                    .vFont(VFont.rowTitle)
                    .foregroundStyle(VColor.textPrimary)
                Text(reason.text)
                    .vFont(VFont.subheadline)
                    .foregroundStyle(VColor.textSecondary)
                if !reason.swatches.isEmpty {
                    HStack(spacing: 6) {
                        ForEach(reason.swatches, id: \.self) { hex in
                            Circle()
                                .fill(RGBColor(hex: hex)?.swiftUIColor ?? VColor.border)
                                .overlay { Circle().strokeBorder(VColor.border, lineWidth: 1) }
                                .frame(width: 22, height: 22)
                        }
                    }
                    .padding(.top, VSpacing.xs)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .ignore)
        // Not the capitals, which VoiceOver might spell.
        .accessibilityLabel("\(reason.kind.rawValue): \(reason.headline). \(reason.text)")
    }

    private func tileColor(_ kind: WhyReason.Kind) -> Color {
        switch kind {
        case .weather: VColor.warm
        case .occasion, .colors: VColor.brandSubtle
        case .variety: VColor.background
        }
    }

    private var feedback: some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            Text("Passt das zu dir?")
                .vFont(VFont.rowTitle)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            VAdaptiveStack {
                ForEach(OutfitFeedback.Answer.allCases, id: \.self, content: answerButton)
            }
            if answer != nil {
                Text("Danke, ist notiert. Deine Vorschläge ändert das noch nicht.")
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
        }
    }

    private func answerButton(_ option: OutfitFeedback.Answer) -> some View {
        let isSelected = option == answer
        return Button {
            onAnswer(option)
            AccessibilityNotification.Announcement("Danke, ist notiert.").post()
        } label: {
            HStack(spacing: VSpacing.s) {
                if isSelected { Image(systemName: "checkmark").font(.system(size: 13, weight: .semibold)) }
                Text(option.label).vFont(VFont.chip)
            }
            .foregroundStyle(VColor.textPrimary)
            .frame(maxWidth: .infinity, minHeight: VSize.minTouchTarget)
            .background(isSelected ? VColor.brandSubtle : .clear, in: Capsule())
            .overlay { Capsule().strokeBorder(isSelected ? VColor.actionPrimary : VColor.controlBorder, lineWidth: 1) }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(option.label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var note: some View {
        HStack(alignment: .top, spacing: VSpacing.sm) {
            Image(systemName: "lock")
                .font(.system(size: 14))
                .foregroundStyle(VColor.textSecondary)
                .accessibilityHidden(true)
            Text("Vestire schlägt vor, du entscheidest. Die Farbeinordnung ist illustrativ, nicht wissenschaftlich. Alles wird auf deinem iPhone berechnet.")
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(VSpacing.sm)
        .background(VColor.background, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

private struct WhyOutfitPreview: View {
    @State private var answer: OutfitFeedback.Answer? = .fits

    var body: some View {
        Color.clear.sheet(isPresented: .constant(true)) {
            WhyOutfitSheet(
                title: "Gut geschichtet", itemCount: 4,
                reasons: [
                    WhyReason(kind: .weather, systemImage: "thermometer.low", headline: "9°, trocken",
                              text: "Mit 9° wird es kühl – die Jacke hält dich warm."),
                    WhyReason(kind: .colors, systemImage: "camera.filters", headline: "Warmer Frühling",
                              text: "Beige und Braun aus deiner Palette, Schwarz als ruhiger Kontrast.",
                              swatches: ["#E8DECA", "#BE9972", "#1A1A1A"]),
                    WhyReason(kind: .variety, systemImage: "arrow.triangle.2.circlepath",
                              headline: "Wollmantel seit 12 Tagen nicht getragen",
                              text: "Vestire vermeidet Teile, die du gerade erst getragen hast."),
                ],
                answer: answer, onAnswer: { answer = $0 }
            )
        }
    }
}

#Preview("Light") { WhyOutfitPreview() }
#Preview("Dark") { WhyOutfitPreview().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { WhyOutfitPreview().dynamicTypeSize(.accessibility5) }
