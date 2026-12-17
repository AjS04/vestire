import SwiftUI

/// Figma "Components v2" → IconButton (`68:660`): 48 pt circle, card fill, 1 pt border, 24 pt icon.
/// `isProminent` uses `surface/brand-subtle`, like "Teil hinzufügen" in the Kleiderschrank (Flow-10).
/// States: Standard, Deaktiviert (`.disabled`).
public struct VIconButton: View {
    public enum Icon: Sendable, Equatable {
        case add, more, favorite(isOn: Bool), close
        /// Any SF Symbol.
        case symbol(String)

        var systemName: String {
            switch self {
            case .add: "plus"
            case .more: "ellipsis"
            case .favorite(let isOn): isOn ? "heart.fill" : "heart"
            case .close: "xmark"
            case .symbol(let name): name
            }
        }

        var defaultLabel: String {
            switch self {
            case .add: "Hinzufügen"
            case .more: "Mehr"
            case .favorite(let isOn): isOn ? "Aus Favoriten entfernen" : "Zu Favoriten"
            case .close: "Schließen"
            case .symbol: ""
            }
        }
    }

    private let icon: Icon
    private let label: String
    private let isProminent: Bool
    private let action: () -> Void

    /// - Parameter accessibilityLabel: VoiceOver label; defaults to a German label for the icon.
    public init(_ icon: Icon, accessibilityLabel: String? = nil, isProminent: Bool = false, action: @escaping () -> Void) {
        self.icon = icon
        self.label = accessibilityLabel ?? icon.defaultLabel
        self.isProminent = isProminent
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: icon.systemName)
                .font(.system(size: 20, weight: .medium))
        }
        .buttonStyle(VIconButtonStyle(isProminent: isProminent))
        .accessibilityLabel(label)
    }
}

/// Plain icon in the page header that opens a menu (e.g. "…" on Heute). 48 pt touch target;
/// the icon itself ends at the page margin, as in Figma.
public struct VIconMenu<Content: View>: View {
    private let icon: VIconButton.Icon
    private let label: String
    private let content: Content

    public init(_ icon: VIconButton.Icon = .more, accessibilityLabel: String? = nil, @ViewBuilder content: () -> Content) {
        self.icon = icon
        self.label = accessibilityLabel ?? icon.defaultLabel
        self.content = content()
    }

    public var body: some View {
        Menu {
            content
        } label: {
            Image(systemName: icon.systemName)
                .font(.system(size: 20, weight: .medium))
                .foregroundStyle(VColor.textPrimary)
                .frame(width: VSize.buttonHeight, height: VSize.buttonHeight, alignment: .trailing)
                .contentShape(Rectangle())
        }
        .accessibilityLabel(label)
    }
}

struct VIconButtonStyle: ButtonStyle {
    var isProminent = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isEnabled ? VColor.textPrimary : VColor.textSecondary)
            .frame(width: VSize.buttonHeight, height: VSize.buttonHeight)
            .background(background(isPressed: configuration.isPressed), in: Circle())
            .overlay { Circle().strokeBorder(VColor.controlBorder, lineWidth: 1) }
            .contentShape(Circle())
    }

    private func background(isPressed: Bool) -> Color {
        if !isEnabled { return VColor.track }
        if isProminent { return isPressed ? VColor.brandPressed : VColor.brandSubtle }
        return isPressed ? VColor.brandSubtle : VColor.card
    }
}

private struct VIconButtonGallery: View {
    var body: some View {
        HStack(spacing: VSpacing.m) {
            VIconButton(.add) {}
            VIconButton(.add, isProminent: true) {}
            VIconButton(.more) {}
            VIconButton(.favorite(isOn: false)) {}
            VIconButton(.favorite(isOn: true)) {}
            VIconButton(.add) {}.disabled(true)
            VIconMenu { Button("Eintrag") {} }
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VIconButtonGallery() }
#Preview("Dark") { VIconButtonGallery().preferredColorScheme(.dark) }
