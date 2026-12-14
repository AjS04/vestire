import SwiftUI

/// Single-choice list (Flow-03a, Flow-06a): rows 48 high on `surface/card`, the selected row on
/// `surface/brand-subtle` with a check circle. Group radius 16, 1 pt separators.
public struct VChoiceList<Value: Hashable>: View {
    private let options: [(value: Value, label: String)]
    @Binding private var selection: Value?

    public init(selection: Binding<Value?>, options: [(value: Value, label: String)]) {
        _selection = selection
        self.options = options
    }

    public var body: some View {
        VListGroup(cornerRadius: VRadius.image) {
            ForEach(options, id: \.value) { option in
                row(option.label, isSelected: option.value == selection) { selection = option.value }
            }
        }
    }

    private func row(_ label: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: VSpacing.sm) {
                Text(label)
                    .vFont(VFont.body)
                    .foregroundStyle(VColor.textPrimary)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if isSelected {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 19))
                        .foregroundStyle(VColor.actionPrimary)
                        .frame(width: 20, height: 20)
                } else {
                    Circle()
                        .strokeBorder(VColor.controlBorder, lineWidth: 1.5)
                        .frame(width: 20, height: 20)
                }
            }
            .padding(.horizontal, VSpacing.m)
            .padding(.vertical, VSpacing.sm)
            .frame(minHeight: VSize.rowHeight)
            .background(isSelected ? VColor.brandSubtle : .clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct VChoiceListGallery: View {
    @State private var selection: Int? = 0

    var body: some View {
        VChoiceList(selection: $selection, options: [(0, "Eher grünlich"), (1, "Eher bläulich"), (2, "Beides oder schwer zu sagen")])
            .padding(VSpacing.page)
            .background(VColor.background)
    }
}

#Preview("Light") { VChoiceListGallery() }
#Preview("Dark") { VChoiceListGallery().preferredColorScheme(.dark) }
