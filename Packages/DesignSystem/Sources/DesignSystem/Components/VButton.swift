import SwiftUI

/// Figma "Components v2" → Button (`68:623`): Primary / Secondary / Tertiary.
/// 48 high, radius 12, label 15 SB. Pressed primary keeps `text/on-primary` (decision D6).
/// States: Standard, Laden (`isLoading`, ignores taps), Deaktiviert (`.disabled`). No error state: what
/// went wrong is said next to the button, in an alert or a `VHintCard`.
public struct VButton: View {
    public enum Kind: Sendable {
        case primary, secondary, tertiary
    }

    private let title: LocalizedStringKey
    private let kind: Kind
    private let systemImage: String?
    private let isLoading: Bool
    private let action: () -> Void

    /// - Parameter isLoading: shows a spinner next to the title and ignores taps, in the button's normal colours.
    public init(
        _ title: LocalizedStringKey, kind: Kind = .primary, systemImage: String? = nil, isLoading: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.kind = kind
        self.systemImage = systemImage
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            if isLoading {
                HStack(spacing: VSpacing.s) {
                    ProgressView().tint(kind == .primary ? VColor.textOnPrimary : VColor.textPrimary)
                        .accessibilityHidden(true)
                    Text(title)
                }
            } else if let systemImage {
                Label(title, systemImage: systemImage)
            } else {
                Text(title)
            }
        }
        .buttonStyle(VButtonStyle(kind: kind, isLoading: isLoading))
        .disabled(isLoading)
        .accessibilityValue(isLoading ? VState.loadingLabel : "")
    }
}

/// Button style behind `VButton`; usable on any `Button`.
public struct VButtonStyle: ButtonStyle {
    let kind: VButton.Kind
    let isLoading: Bool
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    public init(kind: VButton.Kind, isLoading: Bool = false) {
        self.kind = kind
        self.isLoading = isLoading
    }

    public func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
        let isActive = isEnabled || isLoading
        configuration.label
            .vFont(VFont.button)
            // Long labels ("Meinen Kleiderschrank entdecken") wrap instead of being cut off.
            .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.8)
            .foregroundStyle(isActive ? foreground : VColor.textSecondary)
            .padding(.vertical, VSpacing.s)
            .frame(maxWidth: .infinity, minHeight: VSize.buttonHeight)
            .padding(.horizontal, VSpacing.m)
            .background(isActive ? background(pressed: configuration.isPressed) : VColor.track, in: shape)
            .contentShape(shape)
            .vAnimation(.easeOut(duration: 0.12), value: configuration.isPressed)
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
        case .secondary: pressed ? VColor.brandPressed : VColor.buttonSecondary
        case .tertiary: pressed ? VColor.track : VColor.card
        }
    }
}

private struct VButtonGallery: View {
    var body: some View {
        VStack(spacing: VSpacing.s) {
            VButton("Anziehen") {}
            VButton("Anderes Outfit", kind: .secondary) {}
            VButton("Zum Kleiderschrank", kind: .tertiary) {}
            VButton("Wird verbunden …", isLoading: true) {}
            VButton("Wird verbunden …", kind: .secondary, isLoading: true) {}
            VButton("Teil speichern") {}.disabled(true)
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VButtonGallery() }
#Preview("Dark") { VButtonGallery().preferredColorScheme(.dark) }
