import SwiftUI

/// One step of the type scale (docs/design-specs.md §1).
/// Exact point sizes from Figma that still scale with Dynamic Type relative to `textStyle`.
/// Apply with `.vFont(_:)`.
public struct VTextStyle: Hashable, Sendable {
    public let size: CGFloat
    public let weight: Font.Weight
    public let textStyle: Font.TextStyle

    public init(_ size: CGFloat, _ weight: Font.Weight, relativeTo textStyle: Font.TextStyle) {
        self.size = size
        self.weight = weight
        self.textStyle = textStyle
    }

    /// Same size, different weight.
    public func weight(_ weight: Font.Weight) -> VTextStyle {
        VTextStyle(size, weight, relativeTo: textStyle)
    }
}

/// Typography (SF Pro). Sizes at the default Dynamic Type setting ("Large").
public enum VFont {
    /// 34 SB — screen titles ("Guten Morgen", "Gut angezogen.")
    public static let screenTitle = VTextStyle(34, .semibold, relativeTo: .largeTitle)
    /// 32 SB — Kleiderschrank page title
    public static let pageTitle = VTextStyle(32, .semibold, relativeTo: .largeTitle)
    /// 25 SB — wordmark "vestire"
    public static let wordmark = VTextStyle(25, .semibold, relativeTo: .title2)
    /// 24 SB — sheet and empty-state titles
    public static let sheetTitle = VTextStyle(24, .semibold, relativeTo: .title2)
    /// 20 SB — card and section titles
    public static let cardTitle = VTextStyle(20, .semibold, relativeTo: .title3)
    /// 18 SB — section headers ("Zuletzt hinzugefügt")
    public static let sectionHeader = VTextStyle(18, .semibold, relativeTo: .body)
    /// 16 R — body and intro text
    public static let body = VTextStyle(16, .regular, relativeTo: .body)
    /// 16 SB — item names, card headlines
    public static let bodyEmphasized = VTextStyle(16, .semibold, relativeTo: .body)
    /// 15 SB — buttons, list titles in sheet rows
    public static let button = VTextStyle(15, .semibold, relativeTo: .callout)
    /// 15 R — secondary body text
    public static let callout = VTextStyle(15, .regular, relativeTo: .callout)
    /// 14 M — chip labels
    public static let chip = VTextStyle(14, .medium, relativeTo: .subheadline)
    /// 14 R — subtitles, explanations
    public static let subheadline = VTextStyle(14, .regular, relativeTo: .subheadline)
    /// 13 R — secondary info, context line
    public static let footnote = VTextStyle(13, .regular, relativeTo: .footnote)
    /// 12 R — tile meta, helper text
    public static let caption = VTextStyle(12, .regular, relativeTo: .caption)
    /// 12 SB — form labels, pills
    public static let captionEmphasized = VTextStyle(12, .semibold, relativeTo: .caption)
}

private struct VFontModifier: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let weight: Font.Weight

    init(_ style: VTextStyle) {
        _size = ScaledMetric(wrappedValue: style.size, relativeTo: style.textStyle)
        weight = style.weight
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight))
    }
}

extension View {
    /// Applies a `VFont` style (exact Figma size, scales with Dynamic Type).
    public func vFont(_ style: VTextStyle) -> some View {
        modifier(VFontModifier(style))
    }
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
