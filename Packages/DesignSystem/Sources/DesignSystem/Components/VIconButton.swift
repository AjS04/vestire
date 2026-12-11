import SwiftUI

/// Figma "Components v2" → IconButton (`68:660`): 48 pt circle, card fill, 1 pt border, 24 pt icon.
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
    private let action: () -> Void

    /// - Parameter accessibilityLabel: VoiceOver label; defaults to a German label for the icon.
    public init(_ icon: Icon, accessibilityLabel: String? = nil, action: @escaping () -> Void) {
        self.icon = icon
        self.label = accessibilityLabel ?? icon.defaultLabel
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Image(systemName: icon.systemName)
                .font(.system(size: 20, weight: .medium))
        }
        .buttonStyle(VIconButtonStyle())
        .accessibilityLabel(label)
    }
}

/// Same look as `VIconButton`, but opens a menu (e.g. "…" on Heute).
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
                .frame(width: VSize.buttonHeight, height: VSize.buttonHeight)
                .background(VColor.card, in: Circle())
                .overlay { Circle().strokeBorder(VColor.border, lineWidth: 1) }
                .contentShape(Circle())
        }
        .accessibilityLabel(label)
    }
}

struct VIconButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(VColor.textPrimary)
            .frame(width: VSize.buttonHeight, height: VSize.buttonHeight)
            .background(configuration.isPressed ? VColor.brandSubtle : VColor.card, in: Circle())
            .overlay { Circle().strokeBorder(VColor.border, lineWidth: 1) }
            .contentShape(Circle())
    }
}

private struct VIconButtonGallery: View {
    var body: some View {
        HStack(spacing: VSpacing.m) {
            VIconButton(.add) {}
            VIconButton(.more) {}
            VIconButton(.favorite(isOn: false)) {}
            VIconButton(.favorite(isOn: true)) {}
            VIconMenu { Button("Eintrag") {} }
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VIconButtonGallery() }
#Preview("Dark") { VIconButtonGallery().preferredColorScheme(.dark) }
