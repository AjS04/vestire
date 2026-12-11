import SwiftUI

/// Card container: `surface/card`, radius 24, padding 16, no border by default.
public struct VCard<Content: View>: View {
    private let padding: CGFloat
    private let bordered: Bool
    private let content: Content

    public init(padding: CGFloat = VSpacing.m, bordered: Bool = false, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.bordered = bordered
        self.content = content()
    }

    public var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
            .overlay {
                if bordered {
                    RoundedRectangle(cornerRadius: VRadius.card, style: .continuous).strokeBorder(VColor.border, lineWidth: 1)
                }
            }
    }
}

#Preview("Light") {
    VCard { Text("Outfit des Tages").vFont(VFont.cardTitle) }.padding(VSpacing.page).background(VColor.background)
}

#Preview("Dark") {
    VCard(bordered: true) { Text("Outfit des Tages").vFont(VFont.cardTitle) }.padding(VSpacing.page).background(VColor.background)
        .preferredColorScheme(.dark)
}
