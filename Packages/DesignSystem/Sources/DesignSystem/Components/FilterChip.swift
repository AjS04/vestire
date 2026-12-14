import SwiftUI

/// Figma "Components v2" → FilterChip (`68:1058`).
/// Same metrics as `CategoryChip`, trailing chevron. Tapping opens a menu with the options.
/// With a value: brand-subtle fill, label "Farbe: Gelb", trailing x clears the filter.
public struct FilterChip<Options: View>: View {
    private let title: String
    private let value: String?
    private let onClear: () -> Void
    private let options: Options

    public init(_ title: String, value: String?, onClear: @escaping () -> Void, @ViewBuilder options: () -> Options) {
        self.title = title
        self.value = value
        self.onClear = onClear
        self.options = options()
    }

    public var body: some View {
        HStack(spacing: 0) {
            Menu {
                options
            } label: {
                HStack(spacing: VSpacing.s) {
                    Text(value.map { "\(title): \($0)" } ?? title)
                        .vFont(VFont.chip)
                        .lineLimit(1)
                    if value == nil {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 13, weight: .semibold))
                            .accessibilityHidden(true)
                    }
                }
                .foregroundStyle(VColor.textPrimary)
                .padding(.leading, VSpacing.m)
                .padding(.trailing, value == nil ? VSpacing.m : VSpacing.xs)
                .frame(minHeight: VSize.buttonHeight)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(value.map { "\(title): \($0)" } ?? title)
            .accessibilityHint("Öffnet die Auswahl")

            if value != nil {
                Button(action: onClear) {
                    Image(systemName: "xmark")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(VColor.textPrimary)
                        .frame(width: VSize.minTouchTarget, height: VSize.buttonHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(title)-Filter entfernen")
            }
        }
        .background(value == nil ? VColor.card : VColor.brandSubtle, in: Capsule())
        .vAnimation(.easeOut(duration: 0.15), value: value)
    }
}

private struct FilterChipGallery: View {
    @State private var color: String? = "Gelb"
    @State private var season: String?

    var body: some View {
        HStack(spacing: VSpacing.s) {
            FilterChip("Farbe", value: color, onClear: { color = nil }) {
                ForEach(["Gelb", "Blau"], id: \.self) { option in Button(option) { color = option } }
            }
            FilterChip("Saison", value: season, onClear: { season = nil }) {
                ForEach(["Sommer", "Winter"], id: \.self) { option in Button(option) { season = option } }
            }
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { FilterChipGallery() }
#Preview("Dark") { FilterChipGallery().preferredColorScheme(.dark) }
