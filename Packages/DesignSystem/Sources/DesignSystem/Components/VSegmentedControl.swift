import SwiftUI

/// Segmented control of the draping component (Flow-06): 52 high, radius 14, track `border/default`,
/// the selected segment on `surface/card` with a check mark.
public struct VSegmentedControl<Value: Hashable>: View {
    private let options: [(value: Value, label: String)]
    @Binding private var selection: Value

    public init(selection: Binding<Value>, options: [(value: Value, label: String)]) {
        _selection = selection
        self.options = options
    }

    public var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isSelected = option.value == selection
                Button { selection = option.value } label: {
                    HStack(spacing: 6) {
                        if isSelected {
                            Image(systemName: "checkmark")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(VColor.actionPrimary)
                                .accessibilityHidden(true)
                        }
                        Text(option.label)
                            .vFont(VFont.rowTitle.weight(isSelected ? .semibold : .medium).limited(to: 24))
                            .foregroundStyle(VColor.textPrimary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                    .padding(.horizontal, VSpacing.s)
                    .frame(maxWidth: .infinity, minHeight: VSize.minTouchTarget)
                    .background(isSelected ? VColor.card : .clear, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(VSpacing.xs)
        .background(VColor.border, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .animation(.easeOut(duration: 0.15), value: selection)
    }
}

private struct VSegmentedControlGallery: View {
    @State private var selection = 0

    var body: some View {
        VSegmentedControl(selection: $selection, options: [(0, "Deine Farben"), (1, "Zum Vergleich")])
            .padding(VSpacing.page)
            .background(VColor.background)
    }
}

#Preview("Light") { VSegmentedControlGallery() }
#Preview("Dark") { VSegmentedControlGallery().preferredColorScheme(.dark) }
