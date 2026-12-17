import SwiftUI

/// One step of the type scale (docs/design-specs.md §1).
/// Exact point sizes and line heights from Figma that still scale with Dynamic Type relative to `textStyle`.
/// Apply with `.vFont(_:)`.
public struct VTextStyle: Hashable, Sendable {
    public let size: CGFloat
    /// Figma line height at the default text size; scales together with `size`.
    public let lineHeight: CGFloat
    public let weight: Font.Weight
    public let textStyle: Font.TextStyle
    /// Upper limit at accessibility sizes. Set for headings and control labels, which are already
    /// large or have little room, so long German words ("Kleiderschrank") never break mid-word.
    /// Body text has no limit.
    public let maximumSize: CGFloat?

    public init(
        _ size: CGFloat,
        _ weight: Font.Weight,
        lineHeight: CGFloat,
        relativeTo textStyle: Font.TextStyle,
        maximumSize: CGFloat? = nil
    ) {
        self.size = size
        self.lineHeight = lineHeight
        self.weight = weight
        self.textStyle = textStyle
        self.maximumSize = maximumSize
    }

    /// Same size, different weight.
    public func weight(_ weight: Font.Weight) -> VTextStyle {
        VTextStyle(size, weight, lineHeight: lineHeight, relativeTo: textStyle, maximumSize: maximumSize)
    }

    /// Same style with an upper size limit.
    public func limited(to maximumSize: CGFloat) -> VTextStyle {
        VTextStyle(size, weight, lineHeight: lineHeight, relativeTo: textStyle, maximumSize: maximumSize)
    }
}

/// Typography (SF Pro). Sizes at the default Dynamic Type setting ("Large").
public enum VFont {
    /// 48 SB — the main number on Statistik (Flow-20)
    public static let bigNumber = VTextStyle(48, .semibold, lineHeight: 57, relativeTo: .largeTitle, maximumSize: 72)
    /// 34 SB — screen titles ("Guten Morgen", "Gut angezogen."). Figma has 38 pt (Inter); SF Pro needs 41.
    public static let screenTitle = VTextStyle(34, .semibold, lineHeight: 41, relativeTo: .largeTitle, maximumSize: 48)
    /// 32 SB — Kleiderschrank page title
    public static let pageTitle = VTextStyle(32, .semibold, lineHeight: 38, relativeTo: .largeTitle, maximumSize: 43)
    /// 28 SB — item name and big numbers on detail pages (Flow-16, Flow-17)
    public static let detailTitle = VTextStyle(28, .semibold, lineHeight: 34, relativeTo: .title, maximumSize: 43)
    /// 25 SB — wordmark "vestire"
    public static let wordmark = VTextStyle(25, .semibold, lineHeight: 30, relativeTo: .title2, maximumSize: 40)
    /// 24 SB — sheet and empty-state titles
    public static let sheetTitle = VTextStyle(24, .semibold, lineHeight: 30, relativeTo: .title2, maximumSize: 43)
    /// 20 SB — card and section titles
    public static let cardTitle = VTextStyle(20, .semibold, lineHeight: 28, relativeTo: .title3, maximumSize: 40)
    /// 18 SB — section headers ("Zuletzt hinzugefügt")
    public static let sectionHeader = VTextStyle(18, .semibold, lineHeight: 24, relativeTo: .body, maximumSize: 40)
    /// 16 R — body and intro text
    public static let body = VTextStyle(16, .regular, lineHeight: 22, relativeTo: .body)
    /// 16 SB — item names, card headlines
    public static let bodyEmphasized = VTextStyle(16, .semibold, lineHeight: 22, relativeTo: .body)
    /// 15 SB — button labels (limited, so labels fit the sticky action bar)
    public static let button = VTextStyle(15, .semibold, lineHeight: 20, relativeTo: .callout, maximumSize: 24)
    /// 15 SB — titles in rows and small cards
    public static let rowTitle = VTextStyle(15, .semibold, lineHeight: 20, relativeTo: .callout)
    /// 15 R — secondary body text
    public static let callout = VTextStyle(15, .regular, lineHeight: 21, relativeTo: .callout)
    /// 14 M — chip labels (limited: chips stay on one line)
    public static let chip = VTextStyle(14, .medium, lineHeight: 20, relativeTo: .subheadline, maximumSize: 24)
    /// 14 R — subtitles, explanations
    public static let subheadline = VTextStyle(14, .regular, lineHeight: 20, relativeTo: .subheadline)
    /// 13 R — secondary info, context line
    public static let footnote = VTextStyle(13, .regular, lineHeight: 18, relativeTo: .footnote)
    /// 12 R — tile meta, helper text
    public static let caption = VTextStyle(12, .regular, lineHeight: 16, relativeTo: .caption)
    /// 11 R — names below colour swatches
    public static let swatchLabel = VTextStyle(11, .regular, lineHeight: 14, relativeTo: .caption2)
    /// 12 SB — form labels, pills
    public static let captionEmphasized = VTextStyle(12, .semibold, lineHeight: 16, relativeTo: .caption)
}

private struct VFontModifier: ViewModifier {
    @ScaledMetric private var scaledSize: CGFloat
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private let style: VTextStyle
    private let usesLineHeight: Bool

    init(_ style: VTextStyle, usesLineHeight: Bool) {
        _scaledSize = ScaledMetric(wrappedValue: style.size, relativeTo: style.textStyle)
        self.style = style
        self.usesLineHeight = usesLineHeight
    }

    func body(content: Content) -> some View {
        let size = min(scaledSize, style.maximumSize ?? .infinity)
        content
            .font(.system(size: size, weight: style.weight))
            // Very large text reads better (and needs less scrolling) with the system's leading.
            .lineHeight(
                usesLineHeight && !dynamicTypeSize.isAccessibilitySize
                    ? .exact(points: size * style.lineHeight / style.size) : nil
            )
    }
}

extension View {
    /// Applies a `VFont` style (exact Figma size and line height, scales with Dynamic Type).
    public func vFont(_ style: VTextStyle) -> some View {
        modifier(VFontModifier(style, usesLineHeight: true))
    }

    /// `vFont` for text fields: a fixed line height would push the text off-centre in the field.
    public func vFieldFont(_ style: VTextStyle) -> some View {
        modifier(VFontModifier(style, usesLineHeight: false))
    }
}

/// `HStack` that becomes a leading-aligned `VStack` at accessibility text sizes,
/// so label and value (or text and button) never squeeze each other.
public struct VAdaptiveStack<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private let alignment: VerticalAlignment
    private let spacing: CGFloat
    private let content: Content

    public init(alignment: VerticalAlignment = .center, spacing: CGFloat = VSpacing.s, @ViewBuilder content: () -> Content) {
        self.alignment = alignment
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: VSpacing.s))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content }
    }
}

#Preview("VAdaptiveStack · Light") {
    VAdaptiveStack { Text("Kategorie"); Text("Oberteile") }.padding().background(VColor.background)
}

#Preview("VAdaptiveStack · Dark, große Schrift") {
    VAdaptiveStack { Text("Kategorie"); Text("Oberteile") }.padding().background(VColor.background)
        .dynamicTypeSize(.accessibility5)
        .preferredColorScheme(.dark)
}

/// 8-pt grid (docs/design.md → Designregeln).
public enum VSpacing {
    public static let xs: CGFloat = 4
    public static let s: CGFloat = 8
    public static let sm: CGFloat = 12
    public static let m: CGFloat = 16
    public static let l: CGFloat = 24
    public static let xl: CGFloat = 32
    /// Left/right content padding of every screen (24).
    public static let page: CGFloat = 24
}

/// Corner radii. Chips are fully rounded (use `Capsule`).
public enum VRadius {
    /// Buttons, inputs, small images (12)
    public static let input: CGFloat = 12
    /// Images in forms, flat-lay area, weather card (16)
    public static let image: CGFloat = 16
    /// Grouped list rows (20)
    public static let group: CGFloat = 20
    /// Cards, large images, toasts (24)
    public static let card: CGFloat = 24
    public static let sheet: CGFloat = 32
}

public enum VSize {
    /// Minimum touch target (Apple HIG).
    public static let minTouchTarget: CGFloat = 44
    /// Buttons, chips, list rows, text fields (48).
    public static let buttonHeight: CGFloat = 48
    public static let rowHeight: CGFloat = 48
}
