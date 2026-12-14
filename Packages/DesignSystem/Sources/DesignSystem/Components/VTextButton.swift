import SwiftUI

/// Text that works as a button ("Rückgängig", "Foto ändern"). The whole 44 pt high area reacts to
/// taps; a `.frame` around a plain button would only make the layout larger, not the button.
public struct VTextButton: View {
    private let title: String
    private let style: VTextStyle
    private let color: Color
    private let action: () -> Void

    public init(
        _ title: String, style: VTextStyle = VFont.rowTitle, color: Color = VColor.actionPrimary, action: @escaping () -> Void
    ) {
        self.title = title
        self.style = style
        self.color = color
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .vFont(style)
                .foregroundStyle(color)
                .multilineTextAlignment(.leading)
                .frame(minWidth: VSize.minTouchTarget, minHeight: VSize.minTouchTarget, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

private struct VTextButtonGallery: View {
    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            VTextButton("Foto ändern") {}
            VTextButton("Rückgängig", style: VFont.button, color: VColor.textPrimary) {}
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VTextButtonGallery() }
#Preview("Dark") { VTextButtonGallery().preferredColorScheme(.dark) }
