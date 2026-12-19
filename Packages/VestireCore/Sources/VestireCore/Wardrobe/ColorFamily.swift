import Foundation

/// Coarse colour groups for the "Farbe" filter in the Kleiderschrank.
public enum ColorFamily: String, CaseIterable, Codable, Sendable, Identifiable {
    case schwarz, weiss, grau, beige, braun, rot, rosa, orange, gelb, gruen, blau, lila

    public var id: String { rawValue }

    /// German UI label.
    public var label: String {
        switch self {
        case .schwarz: "Schwarz"
        case .weiss: "Weiß"
        case .grau: "Grau"
        case .beige: "Beige"
        case .braun: "Braun"
        case .rot: "Rot"
        case .rosa: "Rosa"
        case .orange: "Orange"
        case .gelb: "Gelb"
        case .gruen: "Grün"
        case .blau: "Blau"
        case .lila: "Lila"
        }
    }

    /// Representative colour for the filter swatch.
    public var swatchHex: String {
        switch self {
        case .schwarz: "#1A1A1A"
        case .weiss: "#F7F5F0"
        case .grau: "#8A8C90"
        case .beige: "#E3D3B5"
        case .braun: "#7A5235"
        case .rot: "#B8352B"
        case .rosa: "#E9A3B4"
        case .orange: "#E07B2E"
        case .gelb: "#E8C547"
        case .gruen: "#5E8B5A"
        case .blau: "#2F4F86"
        case .lila: "#7D4E9E"
        }
    }

    /// Classifies a colour by lightness, saturation and hue.
    ///
    /// The limits are chosen so that every colour of the colour profiles gets its explicit family
    /// (`PaletteColor.family`, O13); a test checks this. Otherwise a garment in exactly a palette
    /// colour would not match that palette.
    public init(_ color: RGBColor) {
        let (hue, saturation, lightness) = color.hsl
        // HSL saturation overstates pale colours (eggshell has 47 %), so pale tones use chroma:
        // how far the strongest and weakest channel are apart.
        let chroma = max(color.red, color.green, color.blue) - min(color.red, color.green, color.blue)

        if lightness < 0.15 {
            self = .schwarz
        } else if lightness > 0.92 || (lightness > 0.85 && saturation < 0.15) {
            self = .weiss
        } else if lightness < 0.35, saturation >= 0.08, (100..<170).contains(hue) {
            // Forest green: very dark greens have little saturation and would count as grey.
            self = .gruen
        } else if saturation < 0.12 {
            self = .grau
        } else if lightness >= Self.paleLightness, chroma <= Self.paleChroma, (20..<70).contains(hue) {
            // Pale warm neutrals (eggshell, cream, champagne, beige) are beige, not yellow or orange.
            self = .beige
        } else {
            switch hue {
            case ..<15, 345...:
                // Light or dusty reds look pink.
                self = lightness > 0.75 || (lightness > 0.6 && saturation < 0.4) ? .rosa : .rot
            case 15..<45:
                // Earth tones: dark → brown, muted light → beige, muted mid → brown,
                // vivid → orange, or yellow near the yellow end (mustard). Rust is a dark but vivid, reddish orange.
                if hue < 25, saturation >= 0.55, lightness >= 0.38 {
                    self = .orange
                } else if lightness < 0.45 {
                    self = .braun
                } else if saturation < 0.55 {
                    self = lightness > 0.65 ? .beige : .braun
                } else {
                    self = hue < 40 ? .orange : .gelb
                }
            case 45..<70:
                // Dark yellow is olive.
                self = lightness < 0.4 ? .gruen : .gelb
            case 70..<170:
                self = .gruen
            case 170..<248:
                self = .blau
            case 248..<290:
                self = .lila
            case 290..<330 where saturation < Self.mutedPurpleSaturation:
                // Muted purple-pinks (lilac, plum, thistle) are lilac; vivid ones (fuchsia, orchid) stay pink.
                self = .lila
            default:
                self = .rosa
            }
        }
    }

    /// From this lightness on, a warm colour with little chroma counts as beige.
    static let paleLightness = 0.78
    /// Largest channel spread (0–1) of a pale warm neutral; cream has 0.18, pale yellow 0.4.
    static let paleChroma = 0.2
    /// Below this HSL saturation a hue of 290–330° is lilac rather than pink.
    static let mutedPurpleSaturation = 0.5

    /// Classifies a "#RRGGBB" string. Returns nil if the string is not a valid colour.
    public init?(hex: String) {
        guard let color = RGBColor(hex: hex) else { return nil }
        self.init(color)
    }
}
