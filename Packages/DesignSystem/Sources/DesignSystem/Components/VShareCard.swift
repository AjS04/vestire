import SwiftUI

/// The picture that is shared (Flow-09a): `surface/background`, padding 12, the outfit, a headline and the app name.
/// Always Light and at the standard text size, so it looks the same for everyone who gets it.
public struct VShareCard<Picture: View>: View {
    public static var width: CGFloat { 354 }

    private let headline: String
    private let names: [String]
    private let appName: String
    private let picture: Picture

    public init(headline: String, names: [String] = [], appName: String, @ViewBuilder picture: () -> Picture) {
        self.headline = headline
        self.names = names
        self.appName = appName
        self.picture = picture()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            picture.frame(height: 180)
            HStack(alignment: .firstTextBaseline, spacing: VSpacing.sm) {
                Text(headline)
                    .vFont(VFont.body)
                    .foregroundStyle(VColor.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(appName)
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
            if !names.isEmpty {
                VStack(alignment: .leading, spacing: VSpacing.xs) {
                    ForEach(Array(names.enumerated()), id: \.offset) { _, name in
                        Text(name)
                            .vFont(VFont.footnote)
                            .foregroundStyle(VColor.textSecondary)
                    }
                }
            }
        }
        .padding(VSpacing.sm)
        .frame(width: Self.width)
        .background(VColor.background)
        .environment(\.colorScheme, .light)
        .dynamicTypeSize(.large)
    }

    /// The card as pixels, without metadata.
    @MainActor
    public func rendered(scale: CGFloat = 3) -> CGImage? {
        let renderer = ImageRenderer(content: self)
        renderer.scale = scale
        renderer.isOpaque = true
        return renderer.cgImage
    }
}

private struct VShareCardGallery: View {
    var body: some View {
        VStack(spacing: VSpacing.l) {
            VShareCard(headline: "Mein Outfit", appName: "vestire") { VColor.card }
            VShareCard(headline: "Mein Outfit", names: ["Dunkle Jeans", "Regenjacke"], appName: "vestire") { VColor.card }
        }
        .padding(VSpacing.page)
        .background(VColor.card)
    }
}

#Preview("Light") { VShareCardGallery() }
#Preview("Dark") { VShareCardGallery().preferredColorScheme(.dark) }
