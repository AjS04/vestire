import SwiftUI

/// Page header inside the scroll content (decision D3).
/// - `.wordmark`: one row with "vestire" (25 SB), an optional centred context line (13 R, the date on
///   Heute) and an optional "…". The other tab roots have no context line, so their name appears only
///   once, as the large title below (#115).
/// - `.title`: page title (32 SB) with a subtitle (14 R) — Kleiderschrank, Entdecken, Profil.
/// Hide the system title with `.vHidesNavigationBar()` or an inline empty title.
public struct VPageHeader<Trailing: View>: View {
    public enum Style: Sendable { case wordmark, title }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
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
        switch style {
        case .wordmark: wordmark
        case .title: pageTitle
        }
    }

    /// At accessibility sizes the context line moves below the wordmark.
    private var wordmark: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: VSpacing.s) {
                Text(title)
                    .vFont(VFont.wordmark)
                    .foregroundStyle(VColor.textPrimary)
                    .fixedSize()
                    .accessibilityAddTraits(.isHeader)
                if dynamicTypeSize.isAccessibilitySize || subtitle == nil {
                    Spacer(minLength: 0)
                } else {
                    contextLine
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .frame(maxWidth: .infinity)
                }
                trailing
            }
            .frame(minHeight: VSize.buttonHeight)
            if dynamicTypeSize.isAccessibilitySize { contextLine }
        }
    }

    @ViewBuilder
    private var contextLine: some View {
        if let subtitle {
            Text(subtitle)
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
                // Heute passes the date in capitals; VoiceOver should not spell it.
                .accessibilityLabel(subtitle.capitalized)
        }
    }

    /// At accessibility sizes the subtitle gets the full width below the title row.
    private var pageTitle: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            HStack(alignment: .center, spacing: VSpacing.s) {
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    Text(title)
                        .vFont(VFont.pageTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    if !dynamicTypeSize.isAccessibilitySize { subtitleLine }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                trailing
            }
            if dynamicTypeSize.isAccessibilitySize { subtitleLine }
        }
    }

    @ViewBuilder
    private var subtitleLine: some View {
        if let subtitle {
            Text(subtitle)
                .vFont(VFont.subheadline)
                .foregroundStyle(VColor.textSecondary)
        }
    }
}

extension VPageHeader where Trailing == EmptyView {
    public init(_ title: String, subtitle: String? = nil, style: Style = .title) {
        self.init(title, subtitle: subtitle, style: style) { EmptyView() }
    }
}

#if os(iOS) // The package also compiles for macOS, only for its tests.
extension View {
    /// Navigation bar in the page colour instead of glass. For screens with a small grey title, which is
    /// hard to read when pictures scroll behind it (Q-01).
    /// The hard edge matters on iOS 26: with the soft one, scrolled content fades the bar title down to
    /// about 1.8 : 1 (nightly run of 14 Dec 2026). iOS 27 doesn't fade it, but the hard edge looks the same there.
    public func vOpaqueNavigationBar() -> some View {
        toolbarBackground(VColor.background, for: .navigationBar)
            .toolbarBackgroundVisibility(.visible, for: .navigationBar)
            .scrollEdgeEffectStyle(.hard, for: .top)
    }

    /// Small grey title in an opaque navigation bar, as on every detail screen in Figma.
    public func vBarTitle(_ title: LocalizedStringKey) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .vOpaqueNavigationBar()
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .vFont(VFont.footnote.limited(to: 20))
                        .foregroundStyle(VColor.textSecondary)
                }
            }
    }

    /// For the tab screens, whose header scrolls with the content. Without a navigation bar, iOS lets the
    /// content run through the clock and the battery, so the status bar gets the page colour.
    public func vHidesNavigationBar() -> some View {
        toolbar(.hidden, for: .navigationBar)
            .overlay(alignment: .top) {
                Color.clear
                    .frame(height: 0)
                    .background(VColor.background, ignoresSafeAreaEdges: .top)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}
#endif

private struct VPageHeaderGallery: View {
    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.l) {
            VPageHeader("vestire", subtitle: "MONTAG, 2. NOVEMBER", style: .wordmark) {
                VIconMenu(.more) { Button("Eintrag") {} }
            }
            // Tab roots other than Heute: no context line, "…" moves to the trailing edge.
            VPageHeader("vestire", style: .wordmark) {
                VIconMenu(.more) { Button("Eintrag") {} }
            }
            VPageHeader("Kleiderschrank", subtitle: "48 Teile · viele Möglichkeiten") {
                VIconButton(.add, accessibilityLabel: "Teil hinzufügen", isProminent: true) {}
            }
            VPageHeader("Profil")
        }
        .padding(VSpacing.page)
        .background(VColor.background)
    }
}

#Preview("Light") { VPageHeaderGallery() }
#Preview("Dark") { VPageHeaderGallery().preferredColorScheme(.dark) }
