import SwiftUI
import DesignSystem
import VestireCore

/// One grid tile in the Kleiderschrank (Flow-10).
/// Shows the stored photo (cut-outs on `VColor.card`); items without a photo
/// fall back to the garment colour with a category symbol.
struct ClothingTile: View {
    let item: ClothingItem

    private var garmentColor: RGBColor {
        RGBColor(hex: item.colorHex) ?? RGBColor(red: 0.89, green: 0.92, blue: 0.96)
    }

    /// Fallback while there is no photo (or it is still loading).
    private var swatch: some View {
        garmentColor.swiftUIColor
            .overlay {
                Image(systemName: item.category.symbolName)
                    .font(.largeTitle.weight(.light))
                    .foregroundStyle(garmentColor.prefersDarkForeground ? Color.black.opacity(0.55) : Color.white.opacity(0.85))
            }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Color.clear
                .aspectRatio(1, contentMode: .fit)
                .overlay {
                    if let fileName = item.imageFileName {
                        ItemImage(fileName: fileName) { swatch }
                    } else {
                        swatch
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                .overlay {
                    RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
                        .strokeBorder(VColor.border, lineWidth: 1)
                }

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .vFont(VFont.callout.weight(.medium))
                    .foregroundStyle(VColor.textPrimary)
                    .lineLimit(1)
                Text(item.category.label)
                    .vFont(VFont.caption)
                    .foregroundStyle(VColor.textSecondary)
            }
            .padding(.horizontal, VSpacing.xs)
        }
        .padding(VSpacing.s)
        .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.card - VSpacing.s, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(item.name), \(item.category.label)")
    }
}

#Preview("Light", traits: .sizeThatFitsLayout) {
    ClothingTile(item: ClothingItem.makeSamples()[3])
        .frame(width: 180)
        .padding()
        .background(VColor.background)
}

#Preview("Dark", traits: .sizeThatFitsLayout) {
    ClothingTile(item: ClothingItem.makeSamples()[0])
        .frame(width: 180)
        .padding()
        .background(VColor.background)
        .preferredColorScheme(.dark)
}
