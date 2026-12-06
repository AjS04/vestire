import SwiftUI

/// Figma "Components v2" → Button (Primary / Secondary / Tertiary).
public struct VButton: View {
    public enum Kind: Sendable {
        case primary, secondary, tertiary
    }

    private let title: LocalizedStringKey
    private let kind: Kind
    private let action: () -> Void

    public init(_ title: LocalizedStringKey, kind: Kind = .primary, action: @escaping () -> Void) {
        self.title = title
        self.kind = kind
        self.action = action
    }

    public var body: some View {
        Button(title, action: action)
            .buttonStyle(VButtonStyle(kind: kind))
    }
}

struct VButtonStyle: ButtonStyle {
    let kind: VButton.Kind
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
        configuration.label
            .font(VFont.headline)
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity, minHeight: VSize.buttonHeight)
            .padding(.horizontal, VSpacing.m)
            .background(background(pressed: configuration.isPressed), in: shape)
            .overlay {
                if kind == .secondary {
                    shape.strokeBorder(VColor.border, lineWidth: 1)
                }
            }
            .contentShape(shape)
            .opacity(isEnabled ? 1 : 0.4)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }

    private var foreground: Color {
        switch kind {
        case .primary: VColor.textOnPrimary
        case .secondary: VColor.textPrimary
        case .tertiary: VColor.actionPrimary
        }
    }

    private func background(pressed: Bool) -> Color {
        switch kind {
        case .primary: pressed ? VColor.actionPrimaryPressed : VColor.actionPrimary
        case .secondary: pressed ? VColor.brandSubtle : VColor.card
        case .tertiary: pressed ? VColor.brandSubtle : .clear
        }
    }
}

private struct VButtonGallery: View {
    var body: some View {
        VStack(spacing: VSpacing.m) {
            VButton("Outfit speichern") {}
            VButton("Anderes Outfit", kind: .secondary) {}
            VButton("Später", kind: .tertiary) {}
            VButton("Deaktiviert") {}.disabled(true)
        }
        .padding(VSpacing.m)
        .background(VColor.background)
    }
}

#Preview("Light") { VButtonGallery() }
#Preview("Dark") { VButtonGallery().preferredColorScheme(.dark) }
