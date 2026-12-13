import SwiftUI
import UIKit

/// Colour tokens from the Figma collection "Vestire v2 · Theme".
/// Source: docs/design.md. Every token resolves to its Light or Dark value automatically.
/// Never use raw hex values in views — add a token here instead.
public enum VColor {
    // MARK: Surfaces
    /// `surface/background` — screen background
    public static let background = Color(light: 0xF4F3EF, dark: 0x141518)
    /// `surface/card` — cards, lists
    public static let card = Color(light: 0xFCFBF8, dark: 0x1E1F23)
    /// `surface/brand-subtle` — chips, hints, active tab
    public static let brandSubtle = Color(light: 0xE4EAF4, dark: 0x263248)
    /// `surface/warm` — weather card
    public static let warm = Color(light: 0xEEE7DA, dark: 0x2B2823)

    /// `overlay/scrim` — dims the screen behind a dialog (Flow-16a: ink at 40 %)
    public static let scrim = Color(light: 0x1A1C20, dark: 0x000000, alpha: (light: 0.4, dark: 0.6))

    // MARK: Text
    /// `text/primary`
    public static let textPrimary = Color(light: 0x1A1C20, dark: 0xF4F3EF)
    /// `text/secondary`
    public static let textSecondary = Color(light: 0x5E6168, dark: 0xA7AAB0)
    /// `text/on-primary` — text on the primary button
    public static let textOnPrimary = Color(light: 0xFFFFFF, dark: 0x141518)

    // MARK: Lines, actions, status
    /// `border/default`
    public static let border = Color(light: 0xE3E1DA, dark: 0x2D2F34)
    /// `action/primary` — primary button, links, tint
    public static let actionPrimary = Color(light: 0x2F4F86, dark: 0xA9BCE0)
    /// `action/primary-pressed`
    public static let actionPrimaryPressed = Color(light: 0x223B68, dark: 0x8FA6CC)
    /// `accent/line` — progress, charts
    public static let accentLine = Color(light: 0x8FA6CC, dark: 0x5B76A6)
    /// `status/positive` — success
    public static let positive = Color(light: 0x3E7B5E, dark: 0x7FB89A)
}

extension Color {
    /// Creates a colour that switches between two sRGB hex values with the system appearance.
    init(light: UInt32, dark: UInt32, alpha: (light: CGFloat, dark: CGFloat) = (1, 1)) {
        self.init(uiColor: UIColor { traits in
            let isDark = traits.userInterfaceStyle == .dark
            return UIColor(hex: isDark ? dark : light).withAlphaComponent(isDark ? alpha.dark : alpha.light)
        })
    }
}

extension UIColor {
    convenience init(hex: UInt32) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }
}
