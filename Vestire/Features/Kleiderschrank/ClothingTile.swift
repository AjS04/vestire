import SwiftUI
import DesignSystem
import VestireCore

/// One grid tile in the Kleiderschrank (Flow-10): image r24, name 16 SB,
/// meta "<Farbe> · <n>× getragen". No card background.
/// Cut-outs sit on `surface/card`; items without a photo show the garment colour with a category symbol.
struct ClothingTile: View {
    let item: ClothingItem
    var wearCount = 0
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Fallback while there is no photo (or it is still loading).
    private var swatch: some View {
        GarmentSwatch(colorHex: item.colorHex, symbolName: item.category.symbolName)
    }

    private var meta: String {
        let color = ColorFamily(hex: item.colorHex)?.label ?? item.category.label
        return "\(color) · \(wearCount)× getragen"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Color.clear
                .aspectRatio(169.0 / 168.0, contentMode: .fit)
                .overlay {
                    if let fileName = item.imageFileName {
                        ItemImage(fileName: fileName) { swatch }
                    } else {
                        swatch
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))

            VStack(alignment: .leading, spacing: VSpacing.s) {
                Text(item.name)
                    .vFont(VFont.bodyEmphasized)
                    .foregroundStyle(VColor.textPrimary)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
                Text(meta)
                    .vFont(VFont.caption)
                    .foregroundStyle(VColor.textSecondary)
                    .lineLimit(dynamicTypeSize.isAccessibilitySize ? nil : 1)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.name), \(item.category.label)")
        .accessibilityValue(meta)
    }
}

#Preview("Light", traits: .sizeThatFitsLayout) {
    ClothingTile(item: ClothingItem.makeSamples()[3], wearCount: 4)
        .frame(width: 169)
        .padding()
        .background(VColor.background)
}

#Preview("Dark", traits: .sizeThatFitsLayout) {
    ClothingTile(item: ClothingItem.makeSamples()[0], wearCount: 0)
        .frame(width: 169)
        .padding()
        .background(VColor.background)
        .preferredColorScheme(.dark)
}
