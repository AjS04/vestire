import SwiftUI

/// Hint card (Flow-04a, Flow-05a): `surface/brand-subtle`, radius 16, padding 16, 20 pt icon, 13 R text.
public struct VHintCard: View {
    private let text: String
    private let systemImage: String

    public init(_ text: String, systemImage: String = "checkmark.shield") {
        self.text = text
        self.systemImage = systemImage
    }

    public var body: some View {
        HStack(alignment: .top, spacing: VSpacing.sm) {
            Image(systemName: systemImage)
                .font(.system(size: 18))
                .foregroundStyle(VColor.actionPrimary)
                .frame(width: 20, height: 20)
                .accessibilityHidden(true)
            Text(text)
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(VSpacing.m)
        .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Privacy line below the content (Flow-02, 03, 04, 05): shield icon and 13 R secondary text.
public struct VPrivacyLine: View {
    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        HStack(alignment: .top, spacing: VSpacing.s) {
            Image(systemName: "checkmark.shield")
                .font(.system(size: 18))
                .foregroundStyle(VColor.textPrimary)
                .frame(width: 20, height: 20)
                .accessibilityHidden(true)
            Text(text)
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Small label pill: 12 SB on `surface/brand-subtle`, padding 8/12 (Flow-01, AI label on Flow-06).
public struct VPill: View {
    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .vFont(VFont.captionEmphasized)
            .foregroundStyle(VColor.textPrimary)
            .padding(.horizontal, VSpacing.sm)
            .padding(.vertical, VSpacing.s)
            .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
    }
}

private struct VHintGallery: View {
    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.m) {
            VPill("KI-generiert · illustrativ")
            VHintCard("Wenn du später ein Selfie machst, wird es nur auf deinem iPhone verarbeitet.")
            VPrivacyLine("Deine Selfies bleiben auf deinem iPhone. Die Farbanalyse erfolgt direkt auf deinem Gerät.")
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VHintGallery() }
#Preview("Dark") { VHintGallery().preferredColorScheme(.dark) }
