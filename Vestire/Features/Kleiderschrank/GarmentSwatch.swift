import SwiftUI
import DesignSystem
import VestireCore

/// Stand-in for items without a photo: the garment colour with the category symbol.
/// The garment colour does not follow Light/Dark, so the symbol's ink is chosen from the
/// garment's brightness: `text/primary` resolved in the opposite scheme (dark ink on light
/// garments, light ink on dark ones) — tokens only, readable in both app modes.
struct GarmentSwatch: View {
    let colorHex: String
    let symbolName: String
    var symbolSize: CGFloat = 34

    private var color: RGBColor {
        RGBColor(hex: colorHex) ?? RGBColor(red: 0.5, green: 0.5, blue: 0.5)
    }

    var body: some View {
        color.swiftUIColor
            .overlay {
                Image(systemName: symbolName)
                    .font(.system(size: symbolSize, weight: .light))
                    .foregroundStyle(VColor.textPrimary)
                    .environment(\.colorScheme, color.prefersDarkForeground ? .light : .dark)
            }
            .accessibilityHidden(true)
    }
}

private struct GarmentSwatchGallery: View {
    var body: some View {
        HStack(spacing: VSpacing.s) {
            ForEach(["#F4F1EA", "#1F2A44", "#9DB08A", "#C4652F"], id: \.self) { hex in
                GarmentSwatch(colorHex: hex, symbolName: "tshirt")
                    .frame(width: 72, height: 72)
                    .clipShape(RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
            }
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { GarmentSwatchGallery() }
#Preview("Dark") { GarmentSwatchGallery().preferredColorScheme(.dark) }
