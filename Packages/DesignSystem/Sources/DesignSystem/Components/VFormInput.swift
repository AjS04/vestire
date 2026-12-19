import SwiftUI

/// Figma "Components v2" → FormInput (`68:1239`): label, 48 pt field, helper or error text.
/// States: default, focused (primary border), error (trailing ⓘ icon, message in 12 SB text/primary
/// replaces the helper — Figma uses no red for errors), loading (trailing spinner, stays editable),
/// disabled (`.disabled`: `surface/track` fill, secondary text).
/// With `maxLines` > 1 a long value wraps downwards up to that many lines instead of running off to
/// the side (large text); Return still ends the input and no line break is stored.
public struct VFormInput: View {
    private let label: String
    private let prompt: String
    @Binding private var text: String
    private let helper: String?
    private let error: String?
    private let isLoading: Bool
    private let maxLines: Int
    @FocusState private var isFocused: Bool
    @State private var selection: TextSelection?
    @Environment(\.isEnabled) private var isEnabled

    /// - Parameters:
    ///   - isLoading: a value is being suggested; typing is still possible.
    ///   - maxLines: lines the field grows to before it scrolls; 1 keeps it on one line.
    public init(
        _ label: String, text: Binding<String>, prompt: String = "", helper: String? = nil, error: String? = nil,
        isLoading: Bool = false, maxLines: Int = 1
    ) {
        self.label = label
        self._text = text
        self.prompt = prompt
        self.helper = helper
        self.error = error
        self.isLoading = isLoading
        self.maxLines = max(1, maxLines)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text(label)
                .vFont(VFont.captionEmphasized)
                .foregroundStyle(VColor.textSecondary)
                .accessibilityHidden(true)

            HStack(spacing: VSpacing.s) {
                // The system placeholder colour is too light in both modes.
                TextField(
                    label, text: $text, selection: $selection, prompt: Text(prompt).foregroundStyle(VColor.textSecondary),
                    axis: maxLines > 1 ? .vertical : .horizontal
                )
                    .lineLimit(1...maxLines)
                    .vFieldFont(VFont.body)
                    .foregroundStyle(isEnabled ? VColor.textPrimary : VColor.textSecondary)
                    .focused($isFocused)
                    .submitLabel(.done)
                    .accessibilityLabel(label)
                    .accessibilityHint(error ?? helper ?? "")
                    // A vertical field turns Return into a line break: end the input instead.
                    // Like a one-line field: focusing puts the cursor at the end, not where the tap landed.
                    .onChange(of: isFocused) {
                        guard isFocused, maxLines > 1 else { return }
                        selection = TextSelection(insertionPoint: text.endIndex)
                    }
                    .onChange(of: text) {
                        guard maxLines > 1, text.contains(where: \.isNewline) else { return }
                        text.removeAll(where: \.isNewline)
                        isFocused = false
                    }
                if isLoading {
                    ProgressView()
                        .accessibilityLabel(VState.loadingLabel)
                } else if error != nil {
                    Image(systemName: "exclamationmark.circle")
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityHidden(true)
                }
            }
            .padding(.horizontal, VSpacing.m)
            .padding(.vertical, maxLines > 1 ? VSpacing.s : 0)
            .frame(minHeight: VSize.buttonHeight)
            .background(isEnabled ? VColor.card : VColor.track, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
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
    @State private var long = "Dunkelblaue Strickjacke mit Zopfmuster"

    var body: some View {
        VStack(spacing: VSpacing.m) {
            VFormInput("Name des Kleidungsstücks", text: $name, helper: "So erscheint das Teil im Kleiderschrank.")
            VFormInput("Name des Kleidungsstücks", text: $empty, prompt: "z. B. Blaue Jeans", error: "Bitte gib einen Namen ein.")
            VFormInput("Name des Kleidungsstücks", text: $empty, prompt: "z. B. Blaue Jeans", isLoading: true)
            VFormInput("Name des Kleidungsstücks", text: $name).disabled(true)
            VFormInput("Name des Kleidungsstücks", text: $long, maxLines: 3)
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VFormInputGallery() }
#Preview("Dark") { VFormInputGallery().preferredColorScheme(.dark) }
#Preview("Light · größte Schrift") { VFormInputGallery().dynamicTypeSize(.accessibility5) }
#Preview("Dark · größte Schrift") { VFormInputGallery().preferredColorScheme(.dark).dynamicTypeSize(.accessibility5) }
