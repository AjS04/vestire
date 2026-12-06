import SwiftUI

/// Typography: SF Pro via system text styles, so Dynamic Type works everywhere.
public enum VFont {
    public static let largeTitle = Font.largeTitle.weight(.bold)
    public static let title = Font.title2.weight(.semibold)
    public static let headline = Font.headline
    public static let body = Font.body
    public static let callout = Font.callout
    public static let footnote = Font.footnote
    public static let caption = Font.caption
}

/// 8-pt grid (docs/design.md → Designregeln).
public enum VSpacing {
    public static let xs: CGFloat = 4
    public static let s: CGFloat = 8
    public static let m: CGFloat = 16
    public static let l: CGFloat = 24
    public static let xl: CGFloat = 32
}

/// Corner radii: inputs 12–16, cards 24, sheets 32, chips fully rounded (use `Capsule`).
public enum VRadius {
    public static let input: CGFloat = 14
    public static let card: CGFloat = 24
    public static let sheet: CGFloat = 32
}

/// Minimum touch target (Apple HIG).
public enum VSize {
    public static let minTouchTarget: CGFloat = 44
    public static let buttonHeight: CGFloat = 52
}
