import SwiftUI
import DesignSystem
import VestireCore

/// Today's outfit (Flow-07): item tiles, the explanation sentence and the reason chips.
struct OutfitCard: View {
    let suggestion: OutfitSuggestion
    var title: LocalizedStringKey = "Dein Outfit für heute"
    /// Maps engine items back to the stored items, for the tiles.
    let itemsByID: [UUID: ClothingItem]

    private let columns = [GridItem(.adaptive(minimum: 140), spacing: VSpacing.s)]

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.m) {
            Text(title)
                .vFont(VFont.sheetTitle)
                .foregroundStyle(VColor.textPrimary)

            LazyVGrid(columns: columns, spacing: VSpacing.s) {
                ForEach(suggestion.items) { engineItem in
                    if let item = itemsByID[engineItem.id] {
                        ClothingTile(item: item)
                    }
                }
            }

            Text(suggestion.sentence)
                .vFont(VFont.body)
                .foregroundStyle(VColor.textPrimary)
                .fixedSize(horizontal: false, vertical: true)

            if !suggestion.reasons.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: VSpacing.s) {
                        ForEach(suggestion.reasons, id: \.self) { reason in
                            ReasonChip(LocalizedStringKey(reason))
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }
        }
        .padding(VSpacing.m)
        .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: VRadius.card, style: .continuous)
                .strokeBorder(VColor.border, lineWidth: 1)
        }
    }
}

private struct OutfitCardPreview: View {
    let samples = ClothingItem.makeSamples()

    var body: some View {
        let request = OutfitRequest(weather: WeatherContext(temperatureC: 9, isRaining: true), palette: [.blau, .braun])
        if let suggestion = OutfitEngine.suggest(from: samples.map(\.engineItem), request: request) {
            ScrollView {
                OutfitCard(
                    suggestion: suggestion,
                    itemsByID: Dictionary(uniqueKeysWithValues: samples.map { ($0.id, $0) })
                )
                .padding()
            }
            .background(VColor.background)
        }
    }
}

#Preview("Light") { OutfitCardPreview() }
#Preview("Dark") { OutfitCardPreview().preferredColorScheme(.dark) }
