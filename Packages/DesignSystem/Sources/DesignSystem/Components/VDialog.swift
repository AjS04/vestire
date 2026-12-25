import SwiftUI

/// Centred confirmation dialog over a dimmed screen (Flow-16a): `surface/card`, radius 24, padding 24,
/// gap 12. Title 20 SB, message 16 R, optional note 13 R, a primary action and "Abbrechen".
/// Show it with `.vDialog(isPresented:)`.
public struct VDialog: View {
    /// Figma: 338 of 402 pt.
    private static let maxWidth: CGFloat = 338

    private let title: String
    private let message: String
    private let note: String?
    private let confirmLabel: LocalizedStringKey
    private let cancelLabel: LocalizedStringKey
    private let onConfirm: () -> Void
    private let onCancel: () -> Void

    public init(
        title: String,
        message: String,
        note: String? = nil,
        confirmLabel: LocalizedStringKey,
        cancelLabel: LocalizedStringKey = "Abbrechen",
        onConfirm: @escaping () -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.title = title
        self.message = message
        self.note = note
        self.confirmLabel = confirmLabel
        self.cancelLabel = cancelLabel
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }

    public var body: some View {
        ZStack {
            VColor.scrim.ignoresSafeArea().accessibilityHidden(true)
            card.padding(VSpacing.l)
        }
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityAction(.escape, onCancel)
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            // Very large text scrolls, while both buttons stay visible.
            ViewThatFits(in: .vertical) {
                text
                ScrollView { text }
            }
            VButton(confirmLabel, action: onConfirm)
            VButton(cancelLabel, kind: .tertiary, action: onCancel)
        }
        .padding(VSpacing.l)
        .frame(maxWidth: Self.maxWidth, alignment: .leading)
        .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
    }

    private var text: some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            Text(title)
                .vFont(VFont.cardTitle)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(message)
                .vFont(VFont.body)
                .foregroundStyle(VColor.textSecondary)
            if let note {
                Text(note)
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#if os(iOS) // The package also compiles for macOS, only for its tests.
extension View {
    /// Shows a `VDialog` over everything, including the tab bar. It appears in place instead of sliding in.
    public func vDialog(isPresented: Binding<Bool>, @ViewBuilder dialog: @escaping () -> VDialog) -> some View {
        fullScreenCover(isPresented: isPresented) {
            dialog().presentationBackground(.clear)
        }
        .transaction(value: isPresented.wrappedValue) { $0.disablesAnimations = true }
    }
}
#endif

private struct VDialogPreview: View {
    var body: some View {
        VDialog(
            title: "Creme-Strick archivieren?",
            message: "Das Teil verschwindet aus Kleiderschrank und Vorschlägen. Trageverlauf und Statistik bleiben erhalten.",
            note: "Wiederherstellen kannst du es jederzeit unter Kleiderschrank → Archiv.",
            confirmLabel: "Archivieren",
            onConfirm: {},
            onCancel: {}
        )
        .background(VColor.background)
    }
}

#Preview("Light") { VDialogPreview() }
#Preview("Dark") { VDialogPreview().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { VDialogPreview().dynamicTypeSize(.accessibility5) }
