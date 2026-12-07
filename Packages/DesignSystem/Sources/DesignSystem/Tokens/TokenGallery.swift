import SwiftUI

/// Preview-only overview of all colour tokens, for checking them against Figma.
private struct TokenGallery: View {
    private let tokens: [(String, Color)] = [
        ("surface/background", VColor.background),
        ("surface/card", VColor.card),
        ("surface/brand-subtle", VColor.brandSubtle),
        ("surface/warm", VColor.warm),
        ("text/primary", VColor.textPrimary),
        ("text/secondary", VColor.textSecondary),
        ("text/on-primary", VColor.textOnPrimary),
        ("border/default", VColor.border),
        ("action/primary", VColor.actionPrimary),
        ("action/primary-pressed", VColor.actionPrimaryPressed),
        ("accent/line", VColor.accentLine),
        ("status/positive", VColor.positive),
    ]

    var body: some View {
        List(tokens, id: \.0) { name, color in
            HStack(spacing: VSpacing.m) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(color)
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(VColor.border))
                    .frame(width: 44, height: 44)
                Text(name).font(VFont.callout.monospaced())
            }
        }
    }
}

#Preview("Light") { TokenGallery() }
#Preview("Dark") { TokenGallery().preferredColorScheme(.dark) }
