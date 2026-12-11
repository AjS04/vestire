import SwiftUI

/// Page header inside the scroll content (decision D3).
/// - `.wordmark`: "vestire" (25 SB) with a context line (13 R, e.g. the date) — Heute.
/// - `.title`: page title (32 SB) with a subtitle (14 R) — Kleiderschrank, Entdecken, Profil.
/// Hide the system title with `.toolbar(.hidden, for: .navigationBar)` or an inline empty title.
public struct VPageHeader<Trailing: View>: View {
    public enum Style: Sendable { case wordmark, title }

    private let title: String
    private let subtitle: String?
    private let style: Style
    private let trailing: Trailing

    public init(_ title: String, subtitle: String? = nil, style: Style = .title, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.subtitle = subtitle
        self.style = style
        self.trailing = trailing()
    }

    public var body: some View {
        HStack(alignment: .center, spacing: VSpacing.s) {
            VStack(alignment: .leading, spacing: style == .wordmark ? 2 : VSpacing.xs) {
                Text(title)
                    .vFont(style == .wordmark ? VFont.wordmark : VFont.pageTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(style == .wordmark ? subtitle.uppercased() : subtitle)
                        .vFont(style == .wordmark ? VFont.footnote : VFont.subheadline)
                        .foregroundStyle(VColor.textSecondary)
                        .accessibilityLabel(subtitle)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
    }
}

extension VPageHeader where Trailing == EmptyView {
    public init(_ title: String, subtitle: String? = nil, style: Style = .title) {
        self.init(title, subtitle: subtitle, style: style) { EmptyView() }
    }
}

private struct VPageHeaderGallery: View {
    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.l) {
            VPageHeader("vestire", subtitle: "Montag, 2. November", style: .wordmark) {
                VIconButton(.more) {}
            }
            VPageHeader("Kleiderschrank", subtitle: "48 Teile · viele Möglichkeiten") {
                VIconButton(.add, accessibilityLabel: "Teil hinzufügen") {}
            }
            VPageHeader("Profil")
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VPageHeaderGallery() }
#Preview("Dark") { VPageHeaderGallery().preferredColorScheme(.dark) }
