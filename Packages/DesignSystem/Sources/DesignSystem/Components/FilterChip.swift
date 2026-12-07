import SwiftUI

/// Tappable chip for filters (e.g. category chips in the Kleiderschrank).
/// Same look as ReasonChip, but a button with a 44 pt touch target.
public struct FilterChip: View {
    private let title: LocalizedStringKey
    private let isSelected: Bool
    private let action: () -> Void

    public init(_ title: LocalizedStringKey, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(VFont.footnote.weight(.medium))
                .foregroundStyle(isSelected ? VColor.textOnPrimary : VColor.textPrimary)
                .padding(.horizontal, 14)
                .padding(.vertical, VSpacing.s)
                .background(isSelected ? VColor.actionPrimary : VColor.card, in: Capsule())
                .overlay {
                    if !isSelected {
                        Capsule().strokeBorder(VColor.border, lineWidth: 1)
                    }
                }
                .frame(minHeight: VSize.minTouchTarget)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .animation(.easeOut(duration: 0.15), value: isSelected)
    }
}

private struct FilterChipGallery: View {
    @State private var selected = "Alle"
    private let options = ["Alle", "Oberteile", "Hosen", "Jacken"]

    var body: some View {
        HStack(spacing: VSpacing.s) {
            ForEach(options, id: \.self) { option in
                FilterChip(LocalizedStringKey(option), isSelected: selected == option) {
                    selected = option
                }
            }
        }
        .padding(VSpacing.m)
        .background(VColor.background)
    }
}

#Preview("Light") { FilterChipGallery() }
#Preview("Dark") { FilterChipGallery().preferredColorScheme(.dark) }
