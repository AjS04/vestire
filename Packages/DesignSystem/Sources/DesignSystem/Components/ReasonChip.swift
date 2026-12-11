import SwiftUI

/// Figma "Components v2" → ReasonChip (Default / Selected).
/// Passive label for one short reason, e.g. "Regen erwartet".
/// For the interactive Heute reasons use `ReasonChipGroup`.
public struct ReasonChip: View {
    private let title: LocalizedStringKey
    private let systemImage: String?
    private let isSelected: Bool

    public init(_ title: LocalizedStringKey, systemImage: String? = nil, isSelected: Bool = false) {
        self.title = title
        self.systemImage = systemImage
        self.isSelected = isSelected
    }

    public var body: some View {
        HStack(spacing: VSpacing.xs) {
            if let systemImage {
                Image(systemName: systemImage)
                    .imageScale(.small)
            }
            Text(title)
        }
        .vFont(VFont.chip)
        .foregroundStyle(isSelected ? VColor.textOnPrimary : VColor.textPrimary)
        .padding(.horizontal, 12)
        .padding(.vertical, VSpacing.s)
        .background(isSelected ? VColor.actionPrimary : VColor.brandSubtle, in: Capsule())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct ReasonChipGallery: View {
    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            HStack(spacing: VSpacing.s) {
                ReasonChip("Regen erwartet", systemImage: "cloud.rain")
                ReasonChip("9 °C", systemImage: "thermometer.medium")
            }
            HStack(spacing: VSpacing.s) {
                ReasonChip("Passt zu deinem Farbtyp", isSelected: true)
                ReasonChip("Lange nicht getragen")
            }
        }
        .padding(VSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(VColor.background)
    }
}

#Preview("Light") { ReasonChipGallery() }
#Preview("Dark") { ReasonChipGallery().preferredColorScheme(.dark) }
