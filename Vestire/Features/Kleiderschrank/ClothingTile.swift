import SwiftUI
import DesignSystem
import VestireCore

/// One grid tile in the Kleiderschrank (Flow-10).
/// Until photos exist (K-01), the tile shows the garment colour with a category symbol.
struct ClothingTile: View {
    let item: ClothingItem

    private var garmentColor: RGBColor {
        RGBColor(hex: item.colorHex) ?? RGBColor(red: 0.89, green: 0.92, blue: 0.96)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
                .fill(garmentColor.swiftUIColor)
                .overlay {
                    RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
                        .strokeBorder(VColor.border, lineWidth: 1)
                }
                .overlay {
                    Image(systemName: item.category.symbolName)
                        .font(.largeTitle.weight(.light))
                        .foregroundStyle(garmentColor.prefersDarkForeground ? Color.black.opacity(0.55) : Color.white.opacity(0.85))
                }
                .aspectRatio(1, contentMode: .fit)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(VFont.callout.weight(.medium))
                    .foregroundStyle(VColor.textPrimary)
                    .lineLimit(1)
                Text(item.category.label)
                    .font(VFont.caption)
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
