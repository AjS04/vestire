import SwiftUI

/// Figma "Components v2" → ChecklistRow (`84:49`): Offen / Erledigt / Als Nächstes.
public struct VChecklistRow: View {
    public enum State: Sendable {
        case open, done, next

        var accessibilityValue: String {
            switch self {
            case .open: "offen"
            case .done: "erledigt"
            case .next: "als Nächstes"
            }
        }
    }

    private let title: String
    private let hint: String
    private let state: State

    public init(_ title: String, hint: String, state: State) {
        self.title = title
        self.hint = hint
        self.state = state
    }

    public var body: some View {
        HStack(spacing: VSpacing.sm) {
            marker
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .vFont(VFont.rowTitle)
                    .foregroundStyle(VColor.textPrimary)
                Text(hint)
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, VSpacing.s)
        .frame(minHeight: 56)
        .background(state == .next ? VColor.brandSubtle : .clear, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityValue(state.accessibilityValue)
    }

    @ViewBuilder
    private var marker: some View {
        switch state {
        case .done:
            Image(systemName: "checkmark")
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(VColor.textOnPrimary)
                .frame(width: 24, height: 24)
                .background(VColor.actionPrimary, in: Circle())
        case .open:
            Circle()
                .strokeBorder(VColor.textSecondary, lineWidth: 2)
                .frame(width: 24, height: 24)
        case .next:
            Circle()
                .strokeBorder(VColor.actionPrimary, lineWidth: 2)
                .background(Circle().fill(VColor.card))
                .frame(width: 24, height: 24)
        }
    }
}

private struct VChecklistRowGallery: View {
    var body: some View {
        VStack(spacing: VSpacing.xs) {
            VChecklistRow("Ein Oberteil", hint: "Pullover, Shirt oder Bluse", state: .done)
            VChecklistRow("Eine Hose oder ein Rock", hint: "Was du am häufigsten trägst", state: .next)
            VChecklistRow("Ein Paar Schuhe", hint: "Deine Alltagsschuhe reichen", state: .open)
        }
        .padding(VSpacing.m)
        .background(VColor.card)
    }
}

#Preview("Light") { VChecklistRowGallery() }
#Preview("Dark") { VChecklistRowGallery().preferredColorScheme(.dark) }
