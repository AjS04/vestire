import SwiftUI

/// Figma "Components v2" → FormInput (`68:1239`): label, 48 pt field, helper or error text.
/// States: default, focused (primary border), error (trailing ⓘ icon, message in 12 SB text/primary
/// replaces the helper — Figma uses no red for errors).
public struct VFormInput: View {
    private let label: String
    private let prompt: String
    @Binding private var text: String
    private let helper: String?
    private let error: String?
    @FocusState private var isFocused: Bool

    public init(_ label: String, text: Binding<String>, prompt: String = "", helper: String? = nil, error: String? = nil) {
        self.label = label
        self._text = text
        self.prompt = prompt
        self.helper = helper
        self.error = error
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text(label)
                .vFont(VFont.captionEmphasized)
                .foregroundStyle(VColor.textSecondary)
                .accessibilityHidden(true)

            HStack(spacing: VSpacing.s) {
                // The system placeholder colour is too light in both modes.
                TextField(label, text: $text, prompt: Text(prompt).foregroundStyle(VColor.textSecondary))
                    .vFieldFont(VFont.body)
                    .foregroundStyle(VColor.textPrimary)
                    .focused($isFocused)
                    .submitLabel(.done)
                    .accessibilityLabel(label)
                    .accessibilityHint(error ?? helper ?? "")
                if error != nil {
                    Image(systemName: "exclamationmark.circle")
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, VSpacing.m)
            .frame(minHeight: VSize.buttonHeight)
            .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
                    .strokeBorder(isFocused ? VColor.actionPrimary : VColor.controlBorder, lineWidth: isFocused ? 1.5 : 1)
            }

            if let message = error ?? helper {
                Text(message)
                    .vFont(error != nil ? VFont.captionEmphasized : VFont.caption)
                    .foregroundStyle(error != nil ? VColor.textPrimary : VColor.textSecondary)
                    .accessibilityHidden(true)
            }
        }
        .padding(VSpacing.m)
        .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: VRadius.card, style: .continuous).strokeBorder(VColor.border, lineWidth: 1)
        }
    }
}

private struct VFormInputGallery: View {
    @State private var name = "Blaue Jeans"
    @State private var empty = ""

    var body: some View {
        VStack(spacing: VSpacing.m) {
            VFormInput("Name des Kleidungsstücks", text: $name, helper: "So erscheint das Teil im Kleiderschrank.")
            VFormInput("Name des Kleidungsstücks", text: $empty, prompt: "z. B. Blaue Jeans", error: "Bitte gib einen Namen ein.")
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VFormInputGallery() }
#Preview("Dark") { VFormInputGallery().preferredColorScheme(.dark) }
