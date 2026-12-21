import SwiftUI
import DesignSystem
import VestireCore

/// "Deine Farbrichtung" (Flow-18). The whole card opens the colour profile.
struct PaletteCard: View {
    let type: ColorType
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VCard(padding: VSpacing.l, bordered: true) {
                VStack(alignment: .leading, spacing: VSpacing.m) {
                    VPill("Deine Farbrichtung")
                    Text(type.displayName)
                        .vFont(VFont.sheetTitle)
                        .foregroundStyle(VColor.textPrimary)
                    Text("\(type.character) Nuancen für deinen Alltag. Deine illustrative Farbrichtung.")
                        .vFont(VFont.callout)
                        .foregroundStyle(VColor.textSecondary)
                    PaletteSwatchRow(colors: type.palette, label: "Palette")
                    Text(type.palette.map(\.name).joined(separator: " · "))
                        .vFont(VFont.caption)
                        .foregroundStyle(VColor.textSecondary)
                    Text("Dein Farbprofil ansehen →")
                        .vFont(VFont.rowTitle)
                        .foregroundStyle(VColor.textPrimary)
                }
                .multilineTextAlignment(.leading)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.vPressable)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Deine Farbrichtung: \(type.displayName). Palette: \(type.palette.map(\.name).joined(separator: ", "))")
        .accessibilityHint("Öffnet dein Farbprofil")
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { action() }
    }
}

/// One colour idea (Flow-18): picture of the outfit, "Creme trifft Camel" and a short text. Content of a link.
struct ColorIdeaRow: View {
    let idea: ColorIdea
    let items: [ClothingItem]
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VAdaptiveStack(spacing: VSpacing.m) {
            FlatLay(items: items, height: 136, cornerRadius: VRadius.card, surface: VColor.card)
                .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? .infinity : 144)
            VStack(alignment: .leading, spacing: VSpacing.s) {
                Text(idea.title)
                    .vFont(VFont.sectionHeader)
                    .foregroundStyle(VColor.textPrimary)
                Text(ColorIdea.teaser(idea.type))
                    .vFont(VFont.subheadline)
                    .foregroundStyle(VColor.textSecondary)
                Text("Kombination ansehen →")
                    .vFont(VFont.subheadline.weight(.semibold))
                    .foregroundStyle(VColor.textPrimary)
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(idea.title): \(items.map(\.name).joined(separator: ", "))")
        .accessibilityHint("Öffnet die Farbkombination")
    }
}

/// An outfit that was never worn like this (Flow-18). Content of a link.
struct NewOutfitCard: View {
    let title: String
    let items: [ClothingItem]
    let isInPalette: Bool

    var body: some View {
        VCard(bordered: true) {
            VStack(alignment: .leading, spacing: VSpacing.sm) {
                FlatLay(items: items, height: 208)
                Text(title)
                    .vFont(VFont.sectionHeader)
                    .foregroundStyle(VColor.textPrimary)
                Text("\(items.count) Teile aus deinem Kleiderschrank")
                    .vFont(VFont.subheadline)
                    .foregroundStyle(VColor.textSecondary)
                if isInPalette { VPill("Passt zu deiner Palette") }
            }
            .multilineTextAlignment(.leading)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            "Neues Outfit mit \(items.count) Teilen: \(items.map(\.name).joined(separator: ", "))"
                + (isInPalette ? ". Passt zu deiner Palette" : "")
        )
        .accessibilityHint("Öffnet das Outfitdetail")
    }
}

/// What is missing on Entdecken and the way to it.
struct NextStepCard: View {
    let systemImage: String
    let title: String
    let message: String
    let button: LocalizedStringKey
    let action: () -> Void

    var body: some View {
        VCard {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                Image(systemName: systemImage)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(VColor.actionPrimary)
                    .frame(width: 40, height: 40)
                    .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: VSpacing.xs) {
                    Text(title)
                        .vFont(VFont.sectionHeader)
                        .foregroundStyle(VColor.textPrimary)
                    Text(message)
                        .vFont(VFont.callout)
                        .foregroundStyle(VColor.textSecondary)
                }
                .accessibilityElement(children: .combine)
                VButton(button, kind: .secondary, action: action)
            }
        }
    }
}

private struct EntdeckenCardsPreview: View {
    private let samples = ClothingItem.makeSamples()

    var body: some View {
        let request = OutfitRequest(weather: WeatherContext(temperatureC: 18, isRaining: false))
        let ideas = ColorIdea.ideas(from: samples.map(\.engineItem), type: .winter, request: request)
        ScrollView {
            VStack(spacing: VSpacing.l) {
                PaletteCard(type: .fruehling) {}
                ForEach(ideas) { idea in
                    ColorIdeaRow(idea: idea, items: idea.outfit.compactMap { item in samples.first { $0.id == item.id } })
                }
                NewOutfitCard(title: "Marine Strickpullover und Dunkle Jeans", items: [samples[1], samples[3], samples[9]], isInPalette: true)
                NextStepCard(systemImage: "tshirt", title: "Noch 2 Teile", message: "Ab 3 Teilen findest du hier neue Kombinationen.", button: "Teil hinzufügen") {}
            }
            .padding(VSpacing.page)
        }
        .background(VColor.background)
    }
}

#Preview("Light") { EntdeckenCardsPreview() }
#Preview("Dark") { EntdeckenCardsPreview().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { EntdeckenCardsPreview().dynamicTypeSize(.accessibility5) }
