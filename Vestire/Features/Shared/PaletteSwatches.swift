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

/// Five colours with their names below: 48 high, radius 12 (Flow-16, Flow-17).
/// At accessibility text sizes the names need more room, so each colour becomes a row.
struct NamedPaletteRow: View {
    let colors: [PaletteColor]
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let layout = isLarge
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: VSpacing.s))
            : AnyLayout(HStackLayout(alignment: .top, spacing: VSpacing.s))
        layout {
            ForEach(colors) { color in
                let item = isLarge
                    ? AnyLayout(HStackLayout(spacing: VSpacing.sm))
                    : AnyLayout(VStackLayout(spacing: VSpacing.xs))
                item {
                    let shape = RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
                    shape.fill(color.swiftUIColor)
                        .overlay { shape.strokeBorder(VColor.border, lineWidth: 1) }
                        .frame(maxWidth: isLarge ? 64 : .infinity)
                        .frame(height: 48)
                    Text(color.name)
                        .vFont(VFont.swatchLabel)
                        .foregroundStyle(VColor.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Palette: \(colors.map(\.name).joined(separator: ", "))")
    }
}

#Preview("Light") {
    VStack {
        PaletteSwatchRow(colors: ColorType.fruehling.palette, label: "Palette")
        NamedPaletteRow(colors: ColorType.fruehling.palette)
    }
    .padding(VSpacing.page).background(VColor.background)
}

#Preview("Dark") {
    VStack {
        PaletteSwatchRow(colors: ColorType.winter.palette, label: "Palette")
        NamedPaletteRow(colors: ColorType.winter.palette)
    }
    .padding(VSpacing.page).background(VColor.background)
        .preferredColorScheme(.dark)
}
