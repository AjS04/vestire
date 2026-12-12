import SwiftUI

/// Figma "Components v2" → Button (`68:623`): Primary / Secondary / Tertiary.
/// 48 high, radius 12, label 15 SB. Pressed primary keeps `text/on-primary` (decision D6).
public struct VButton: View {
    public enum Kind: Sendable {
        case primary, secondary, tertiary
    }

    private let title: LocalizedStringKey
    private let kind: Kind
    private let systemImage: String?
    private let action: () -> Void

    public init(_ title: LocalizedStringKey, kind: Kind = .primary, systemImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.kind = kind
        self.systemImage = systemImage
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            if let systemImage {
                Label(title, systemImage: systemImage)
            } else {
                Text(title)
            }
        }
        .buttonStyle(VButtonStyle(kind: kind))
    }
}

/// Button style behind `VButton`; usable on any `Button`.
public struct VButtonStyle: ButtonStyle {
    let kind: VButton.Kind
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(kind: VButton.Kind) {
        self.kind = kind
    }

    public func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
        configuration.label
            .vFont(VFont.button)
            // Long labels ("Meinen Kleiderschrank entdecken") wrap instead of being cut off.
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.8)
            .foregroundStyle(isEnabled ? foreground : VColor.textSecondary)
            .padding(.vertical, VSpacing.s)
            .frame(maxWidth: .infinity, minHeight: VSize.buttonHeight)
            .padding(.horizontal, VSpacing.m)
            .background(isEnabled ? background(pressed: configuration.isPressed) : VColor.border, in: shape)
            .contentShape(shape)
            .opacity(isEnabled ? 1 : 0.55)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch kind {
        case .primary: VColor.textOnPrimary
        case .secondary, .tertiary: VColor.textPrimary
        }
    }

    private func background(pressed: Bool) -> Color {
        switch kind {
        case .primary: pressed ? VColor.actionPrimaryPressed : VColor.actionPrimary
        case .secondary: pressed ? VColor.accentLine : VColor.brandSubtle
        case .tertiary: pressed ? VColor.border : VColor.card
        }
    }
}

private struct VButtonGallery: View {
    var body: some View {
        VStack(spacing: VSpacing.s) {
            VButton("Anziehen") {}
            VButton("Anderes Outfit", kind: .secondary) {}
            VButton("Zum Kleiderschrank", kind: .tertiary) {}
            VButton("Teil speichern") {}.disabled(true)
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VButtonGallery() }
#Preview("Dark") { VButtonGallery().preferredColorScheme(.dark) }
