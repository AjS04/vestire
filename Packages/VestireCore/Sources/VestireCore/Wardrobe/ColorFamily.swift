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
    public init(_ color: RGBColor) {
        let (hue, saturation, lightness) = color.hsl

        if lightness < 0.15 {
            self = .schwarz
        } else if lightness > 0.92 || (lightness > 0.85 && saturation < 0.15) {
            self = .weiss
        } else if saturation < 0.12 {
            self = .grau
        } else {
            switch hue {
            case ..<15, 345...:
                self = lightness > 0.75 ? .rosa : .rot
            case 15..<45:
                // Earth tones: dark → brown, muted light → beige, muted mid → brown, vivid → orange.
                if lightness < 0.45 {
                    self = .braun
                } else if saturation < 0.55 {
                    self = lightness > 0.65 ? .beige : .braun
                } else {
                    self = .orange
                }
            case 45..<70:
                self = .gelb
            case 70..<170:
                self = .gruen
            case 170..<260:
                self = .blau
            case 260..<290:
                self = .lila
            default:
                self = .rosa
            }
        }
    }

    /// Classifies a "#RRGGBB" string. Returns nil if the string is not a valid colour.
    public init?(hex: String) {
        guard let color = RGBColor(hex: hex) else { return nil }
        self.init(color)
    }
}
