import SwiftUI

/// Figma "Components v2" → Toast (`68:1220`): Success (with a check) or Undo
/// (text and "Rückgängig" only, as in Flow-15).
public struct VToast: View {
    public enum Kind {
        case success
        case undo(action: () -> Void)
    }

    private let message: LocalizedStringKey
    private let kind: Kind

    public init(_ message: LocalizedStringKey, kind: Kind = .success) {
        self.message = message
        self.kind = kind
    }

    private var isUndo: Bool {
        if case .undo = kind { return true }
        return false
    }

    public var body: some View {
        VAdaptiveStack(spacing: VSpacing.m) {
            if !isUndo {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundStyle(VColor.positive)
                    .accessibilityHidden(true)
            }
            Text(message)
                .vFont(isUndo ? VFont.callout : VFont.callout.weight(.medium))
                .foregroundStyle(VColor.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)
            if case .undo(let action) = kind {
                Button("Rückgängig", action: action)
                    .vFont(VFont.button)
                    .foregroundStyle(VColor.textPrimary)
                    .frame(minHeight: VSize.minTouchTarget)
                    .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, VSpacing.m)
        .padding(.vertical, isUndo ? VSpacing.xs : VSpacing.m)
        .background(isUndo ? VColor.brandSubtle : VColor.card, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: VRadius.card, style: .continuous).strokeBorder(VColor.border, lineWidth: 1)
        }
        .accessibilityElement(children: .contain)
    }
}

private struct VToastGallery: View {
    var body: some View {
        VStack(spacing: VSpacing.m) {
            VToast("Outfit gespeichert")
            VToast("Dein Teil ist im Kleiderschrank", kind: .undo {})
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VToastGallery() }
#Preview("Dark") { VToastGallery().preferredColorScheme(.dark) }
