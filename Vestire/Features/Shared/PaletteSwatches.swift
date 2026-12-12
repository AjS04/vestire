import SwiftUI
import DesignSystem
import VestireCore

extension PaletteColor {
    private var rgb: RGBColor { RGBColor(hex: hex) ?? RGBColor(red: 0.5, green: 0.5, blue: 0.5) }

    /// Palette colours are data, so they look the same in Light and Dark.
    var swiftUIColor: Color { rgb.swiftUIColor }
    var prefersDarkInk: Bool { rgb.prefersDarkForeground }
}

/// Five colours side by side, 48 high, radius 12, gap 8 (Flow-03, Flow-06a).
struct PaletteSwatchRow: View {
    let colors: [PaletteColor]
    /// VoiceOver label, followed by the colour names.
    let label: String

    var body: some View {
        HStack(spacing: VSpacing.s) {
            ForEach(colors) { color in
                let shape = RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
                shape.fill(color.swiftUIColor)
                    .overlay { shape.strokeBorder(VColor.border, lineWidth: 1) }
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(label): \(colors.map(\.name).joined(separator: ", "))")
    }
}

#Preview("Light") {
    PaletteSwatchRow(colors: ColorType.fruehling.palette, label: "Palette").padding(VSpacing.page).background(VColor.background)
}

#Preview("Dark") {
    PaletteSwatchRow(colors: ColorType.winter.palette, label: "Palette").padding(VSpacing.page).background(VColor.background)
        .preferredColorScheme(.dark)
}
