import SwiftUI
import DesignSystem
import VestireCore

/// "Outfit des Tages" card (Flow-07): title + item count, flat-lay, "Darum passt es heute"
/// with "Alle Gründe ›" and the interactive reason chips. `surface/card`, r24, p16, no border.
struct OutfitCard: View {
    let suggestion: OutfitSuggestion
    let items: [ClothingItem]
    let reasons: [OutfitReason]
    var onShowAllReasons: () -> Void = {}
    /// Tap on the title or the picture.
    var onOpen: () -> Void = {}

    var body: some View {
        VCard {
            VStack(alignment: .leading, spacing: VSpacing.sm) {
                Button(action: onOpen) {
                    VStack(alignment: .leading, spacing: VSpacing.sm) {
                        VAdaptiveStack(alignment: .firstTextBaseline) {
                            Text(suggestion.title)
                                .vFont(VFont.cardTitle)
                                .contentTransition(.opacity)
                                .foregroundStyle(VColor.textPrimary)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Text(OutfitReasons.countLabel(items.count))
                                .vFont(VFont.footnote)
                                .foregroundStyle(VColor.textSecondary)
                        }
                        // Another outfit fades over the old one in the same place, so nothing below moves (#116).
                        ZStack {
                            FlatLay(items: items)
                                .id(suggestion.id)
                                .transition(.opacity)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.vPressable)
                .accessibilityLabel(
                    "\(suggestion.title), \(OutfitReasons.countLabel(items.count)): \(items.map(\.name).joined(separator: ", "))"
                )
                .accessibilityHint("Öffnet das Outfitdetail")
                .accessibilityAddTraits(.isHeader)

                VAdaptiveStack {
                    Text("Darum passt es heute")
                        .vFont(VFont.footnote.weight(.semibold))
                        .foregroundStyle(VColor.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button(action: onShowAllReasons) {
                        HStack(spacing: 6) {
                            Text("Alle Gründe")
                            Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold))
                        }
                        .vFont(VFont.chip.weight(.semibold))
                        .foregroundStyle(VColor.actionPrimary)
                        .frame(minHeight: VSize.minTouchTarget)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Alle Gründe anzeigen")
                }

                if !reasons.isEmpty {
                    ReasonChipGroup(reasons)
                }
            }
        }
        .vAnimation(.easeInOut(duration: 0.3), value: suggestion.id)
    }
}

private struct OutfitCardPreview: View {
    let samples = ClothingItem.makeSamples()

    var body: some View {
        let request = OutfitRequest(weather: WeatherContext(temperatureC: 9, isRaining: true), palette: [.blau, .braun])
        let byID = Dictionary(uniqueKeysWithValues: samples.map { ($0.id, $0) })
        if let suggestion = OutfitEngine.suggest(from: samples.map(\.engineItem), request: request) {
            ScrollView {
                OutfitCard(
                    suggestion: suggestion,
                    items: suggestion.items.compactMap { byID[$0.id] },
                    reasons: OutfitReasons.make(for: suggestion, request: request)
                )
                .padding(VSpacing.page)
            }
            .background(VColor.background)
        }
    }
}

#Preview("Light") { OutfitCardPreview() }
#Preview("Dark") { OutfitCardPreview().preferredColorScheme(.dark) }
