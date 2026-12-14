import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Colour tokens from the Figma collection "Vestire v2 · Theme"; values in `ColorToken`, table in docs/design.md.
/// Every token follows Light / Dark and the iOS setting "Kontrast erhöhen" automatically.
/// Never use raw hex values in views — add a token there instead.
public enum VColor {
    // MARK: Surfaces
    /// `surface/background` — screen background
    public static let background = Color(.background)
    /// `surface/card` — cards, lists
    public static let card = Color(.card)
    /// `surface/brand-subtle` — chips, hints, active tab
    public static let brandSubtle = Color(.brandSubtle)
    /// `surface/warm` — weather card
    public static let warm = Color(.warm)
    /// `surface/button-secondary` — secondary button; like `brandSubtle`, stronger with increased contrast
    public static let buttonSecondary = Color(.buttonSecondary)
    /// `surface/brand-pressed` — secondary button and prominent icon button while pressed
    public static let brandPressed = Color(.brandPressed)
    /// `surface/track` — empty part of a progress bar, segmented control, disabled button
    public static let track = Color(.track)

    /// `overlay/scrim` — dims the screen behind a dialog (Flow-16a: ink at 40 %)
    public static let scrim = Color(ColorToken("overlay/scrim", light: 0x1A1C20, dark: 0x000000), alpha: (light: 0.4, dark: 0.6))

    // MARK: Text
    /// `text/primary`
    public static let textPrimary = Color(.textPrimary)
    /// `text/secondary`
    public static let textSecondary = Color(.textSecondary)
    /// `text/on-primary` — text on the primary button
    public static let textOnPrimary = Color(.textOnPrimary)

    // MARK: Lines, actions, status
    /// `border/default` — separators and outlines that only decorate (cards, swatches)
    public static let border = Color(.border)
    /// `border/control` — outline that shows where a control is (text field, radio circle, chip): at least 3 : 1
    public static let controlBorder = Color(.controlBorder)
    /// `action/primary` — primary button, links, tint
    public static let actionPrimary = Color(.actionPrimary)
    /// `action/primary-pressed`
    public static let actionPrimaryPressed = Color(.actionPrimaryPressed)
    /// `accent/line` — illustrations, charts. Below 3 : 1 in Light: never the only carrier of information.
    public static let accentLine = Color(.accentLine)
    /// `status/positive` — success icon
    public static let positive = Color(.positive)
}

extension Color {
    init(_ token: ColorToken, alpha: (light: CGFloat, dark: CGFloat) = (1, 1)) {
        #if canImport(UIKit)
        self.init(uiColor: UIColor { traits in
            let isDark = traits.userInterfaceStyle == .dark
            let isHighContrast = traits.accessibilityContrast == .high
            let appearance: ColorToken.Appearance = switch (isDark, isHighContrast) {
            case (false, false): .light
            case (true, false): .dark
            case (false, true): .lightHighContrast
            case (true, true): .darkHighContrast
            }
            return UIColor(hex: token.hex(in: appearance)).withAlphaComponent(isDark ? alpha.dark : alpha.light)
        })
        #else
        // Only to compile for `swift test` on macOS.
        let hex = token.light
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255, green: Double((hex >> 8) & 0xFF) / 255, blue: Double(hex & 0xFF) / 255
        )
        #endif
    }
}

#if canImport(UIKit)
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
#endif
