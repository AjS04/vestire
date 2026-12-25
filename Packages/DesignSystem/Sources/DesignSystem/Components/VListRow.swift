import SwiftUI

/// List row (Flow-13a tips, Flow-14 details): leading icon or label, value, chevron.
/// 48 high, padding 12/16, on `surface/card`. Put rows in a `VListGroup` for separators.
/// A long value uses the space that the label leaves; if that is not enough, it wraps instead of being cut off.
/// States: Standard, Laden (spinner after the value), Fehler (ⓘ icon before the value, which says what is
/// wrong), Deaktiviert (`.disabled`: secondary text, no chevron).
public struct VListRow: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.isEnabled) private var isEnabled
    private let label: String
    private let value: String?
    private let systemImage: String?
    private let isLoading: Bool
    private let hasError: Bool
    private let action: (() -> Void)?

    /// - Parameters:
    ///   - isLoading: the value is still being determined; the row stays tappable.
    ///   - hasError: marks `value` as a problem, e.g. "Nicht verfügbar".
    ///   - action: when set, the row is a button with a trailing chevron.
    public init(
        _ label: String, value: String? = nil, systemImage: String? = nil, isLoading: Bool = false, hasError: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.label = label
        self.value = value
        self.systemImage = systemImage
        self.isLoading = isLoading
        self.hasError = hasError
        self.action = action
    }

    public var body: some View {
        if let action {
            Button(action: action) { content }
                .buttonStyle(VListRowButtonStyle())
                .accessibilityLabel(label)
                .accessibilityValue(spokenValue)
        } else {
            content
                .accessibilityElement(children: .combine)
        }
    }

    private var spokenValue: String {
        [value, isLoading ? VState.loadingLabel : nil]
            .compactMap { $0 }.joined(separator: ", ")
    }

    private var content: some View {
        HStack(spacing: VSpacing.sm) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 18))
                    .foregroundStyle(isEnabled ? VColor.textPrimary : VColor.textSecondary)
                    .frame(width: 20, height: 20)
                    .accessibilityHidden(true)
            }
            // SwiftUI gives the value at most half of the row, unless it comes first.
            ViewThatFits(in: .horizontal) {
                labelAndValue(valueFirst: true)
                labelAndValue(valueFirst: false)
            }
            if isLoading {
                ProgressView()
                    .controlSize(.small)
                    .accessibilityLabel(VState.loadingLabel)
            }
            if action != nil, isEnabled {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, VSpacing.m)
        .padding(.vertical, VSpacing.sm)
        .frame(minHeight: VSize.rowHeight)
        .contentShape(Rectangle())
    }

    private func labelAndValue(valueFirst: Bool) -> some View {
        VAdaptiveStack(spacing: VSpacing.sm) {
            Text(label)
                // "Erscheinungsbild" fills the line at this size. Any larger and iOS breaks it without a hyphen.
                .vFont(VFont.body.limited(to: 36))
                .foregroundStyle(isEnabled ? VColor.textPrimary : VColor.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let value {
                HStack(spacing: VSpacing.xs) {
                    if hasError {
                        Image(systemName: "exclamationmark.circle")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(VColor.textPrimary)
                            .accessibilityHidden(true)
                    }
                    Text(value)
                        .vFont(VFont.footnote)
                        .foregroundStyle(hasError ? VColor.textPrimary : VColor.textSecondary)
                        .multilineTextAlignment(dynamicTypeSize.isAccessibilitySize ? .leading : .trailing)
                }
                .layoutPriority(valueFirst ? 1 : 0)
            }
        }
    }
}

private struct VListRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(configuration.isPressed ? VColor.brandSubtle : .clear)
    }
}

/// Groups list rows on a card with 1 pt separators (radius 20 by default).
/// `bordered` adds the 1 pt outline that Figma uses on sheets (Flow-12).
public struct VListGroup<Content: View>: View {
    private let content: Content
    private let cornerRadius: CGFloat
    private let bordered: Bool

    public init(cornerRadius: CGFloat = VRadius.group, bordered: Bool = false, @ViewBuilder content: () -> Content) {
        self.cornerRadius = cornerRadius
        self.bordered = bordered
        self.content = content()
    }

    public var body: some View {
        VStack(spacing: 0) {
            Group(subviews: content) { rows in
                ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                    if index > 0 {
                        Rectangle().fill(VColor.border).frame(height: 1)
                    }
                    row
                }
            }
        }
        .background(VColor.card)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .overlay {
            if bordered {
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous).strokeBorder(VColor.border, lineWidth: 1)
            }
        }
    }
}

private struct VListGroupGallery: View {
    var body: some View {
        VStack(spacing: VSpacing.m) {
            VListGroup {
                VListRow("Kategorie", value: "Hose") {}
                VListRow("Details", value: "Pullover · Rollkragen · Langarm") {}
                VListRow("Details", value: "Strickjacke · V-Ausschnitt · Dreiviertelarm · Normale Länge") {}
                VListRow("Hauptfarbe", value: "Blau") {}
                VListRow("Marke", value: "Optional") {}
            }
            VListGroup {
                VListRow("Kategorie", value: "Auswählen", isLoading: true) {}
                VListRow("Wetter", value: "Nicht verfügbar", systemImage: "cloud.sun", hasError: true) {}
                VListRow("Kalender", value: "Aus", systemImage: "calendar") {}.disabled(true)
            }
            VListGroup(bordered: true) {
                VListRow("Bei Tageslicht fotografieren", systemImage: "sun.max")
                VListRow("Ruhiger, einfarbiger Hintergrund", systemImage: "photo")
            }
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VListGroupGallery() }
#Preview("Dark") { VListGroupGallery().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { VListGroupGallery().dynamicTypeSize(.xxxLarge) }
