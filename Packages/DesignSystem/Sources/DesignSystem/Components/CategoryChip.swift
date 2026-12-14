import SwiftUI

/// Figma "Components v2" → CategoryChip (`68:1041`).
/// 48 high, capsule, label 14 M, optional leading 16 pt icon.
/// Selected: brand-subtle fill and the icon becomes a check. Tapping a selected chip deselects it.
public struct CategoryChip: View {
    private let title: LocalizedStringKey
    private let systemImage: String?
    private let isSelected: Bool
    private let action: () -> Void

    public init(_ title: LocalizedStringKey, systemImage: String? = nil, isSelected: Bool, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: VSpacing.s) {
                if let icon = isSelected ? "checkmark" : systemImage {
                    Image(systemName: icon)
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 16, height: 16)
                        .accessibilityHidden(true)
                }
                Text(title)
                    .vFont(VFont.chip)
                    .lineLimit(1)
            }
            .foregroundStyle(VColor.textPrimary)
            .padding(.horizontal, VSpacing.m)
            .frame(minHeight: VSize.buttonHeight)
            .background(isSelected ? VColor.brandSubtle : VColor.card, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .vAnimation(.easeOut(duration: 0.15), value: isSelected)
    }
}

private struct CategoryChipGallery: View {
    @State private var selected: String? = "Hosen"
    private let options = [("Oberteile", "tshirt"), ("Hosen", "figure.walk"), ("Schuhe", "shoe")]

    var body: some View {
        HStack(spacing: VSpacing.s) {
            ForEach(options, id: \.0) { title, icon in
                CategoryChip(LocalizedStringKey(title), systemImage: icon, isSelected: selected == title) {
                    selected = selected == title ? nil : title
                }
            }
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { CategoryChipGallery() }
#Preview("Dark") { CategoryChipGallery().preferredColorScheme(.dark) }
