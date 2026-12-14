/// Raw values of one colour token, without SwiftUI, so that tests can calculate with them.
/// Views use `VColor`.
struct ColorToken: Hashable, Sendable {
    enum Appearance: CaseIterable, Sendable {
        case light, dark
        /// iOS setting "Kontrast erhöhen".
        case lightHighContrast, darkHighContrast
    }

    let name: String
    let light: UInt32
    let dark: UInt32
    let lightHighContrast: UInt32
    let darkHighContrast: UInt32

    /// `highContrast` is only needed for tokens that change with "Kontrast erhöhen".
    init(_ name: String, light: UInt32, dark: UInt32, highContrast: (light: UInt32, dark: UInt32)? = nil) {
        self.name = name
        self.light = light
        self.dark = dark
        lightHighContrast = highContrast?.light ?? light
        darkHighContrast = highContrast?.dark ?? dark
    }

    func hex(in appearance: Appearance) -> UInt32 {
        switch appearance {
        case .light: light
        case .dark: dark
        case .lightHighContrast: lightHighContrast
        case .darkHighContrast: darkHighContrast
        }
    }
}

// Values: docs/design.md. `ContrastTests` checks every combination the app uses.
extension ColorToken {
    static let background = ColorToken("surface/background", light: 0xF4F3EF, dark: 0x141518)
    static let card = ColorToken("surface/card", light: 0xFCFBF8, dark: 0x1E1F23)
    static let brandSubtle = ColorToken("surface/brand-subtle", light: 0xE4EAF4, dark: 0x263248)
    static let warm = ColorToken("surface/warm", light: 0xEEE7DA, dark: 0x2B2823)
    static let buttonSecondary = ColorToken("surface/button-secondary", light: 0xE4EAF4, dark: 0x263248, highContrast: (0xC3D1EA, 0x3A4D72))
    static let brandPressed = ColorToken("surface/brand-pressed", light: 0x8FA6CC, dark: 0x4A6391)
    static let track = ColorToken("surface/track", light: 0xE3E1DA, dark: 0x2D2F34, highContrast: (0xD0CDC3, 0x3F4249))
    static let textPrimary = ColorToken("text/primary", light: 0x1A1C20, dark: 0xF4F3EF)
    static let textSecondary = ColorToken("text/secondary", light: 0x5E6168, dark: 0xA7AAB0, highContrast: (0x3A3D43, 0xD3D5DA))
    static let textOnPrimary = ColorToken("text/on-primary", light: 0xFFFFFF, dark: 0x141518)
    static let border = ColorToken("border/default", light: 0xE3E1DA, dark: 0x2D2F34, highContrast: (0x7C7E85, 0x8A8D95))
    static let controlBorder = ColorToken("border/control", light: 0x7F8188, dark: 0x7C7F87, highContrast: (0x5E6168, 0xA7AAB0))
    static let actionPrimary = ColorToken("action/primary", light: 0x2F4F86, dark: 0xA9BCE0)
    static let actionPrimaryPressed = ColorToken("action/primary-pressed", light: 0x223B68, dark: 0x8FA6CC)
    static let accentLine = ColorToken("accent/line", light: 0x8FA6CC, dark: 0x5B76A6, highContrast: (0x6682B5, 0x5B76A6))
    static let positive = ColorToken("status/positive", light: 0x3E7B5E, dark: 0x7FB89A)
}
