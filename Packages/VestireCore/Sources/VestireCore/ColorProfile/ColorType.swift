import Foundation

/// Warm or cool. `neutral` only occurs while answering the questionnaire; every colour type
/// itself is either warm or cool.
public enum Undertone: String, Codable, CaseIterable, Sendable {
    case warm, cool, neutral
}

/// The four colour types of the colour analysis (A-02, A-03). Illustrative, not scientific.
public enum ColorType: String, Codable, CaseIterable, Identifiable, Sendable {
    case fruehling, sommer, herbst, winter

    public var id: String { rawValue }

    /// "Warmer Frühling"
    public var displayName: String {
        switch self {
        case .fruehling: "Warmer Frühling"
        case .sommer: "Kühler Sommer"
        case .herbst: "Warmer Herbst"
        case .winter: "Klarer Winter"
        }
    }

    public var undertone: Undertone {
        switch self {
        case .fruehling, .herbst: .warm
        case .sommer, .winter: .cool
        }
    }

    /// Frühling and Winter are the clear types, Sommer and Herbst the soft ones.
    public var isClear: Bool { self == .fruehling || self == .winter }

    /// The five everyday colours. Frühling is from Figma (`warm-spring/*`); the others were
    /// accepted for v1 (decisions O5, O8).
    public var palette: [PaletteColor] {
        switch self {
        case .fruehling: [.creme, .camel, .salbei, .terrakotta, .waldgruen]
        case .sommer: [.taubenblau, .rosenholz, .lavendel, .salbeigrau, .schiefer]
        case .herbst: [.oliv, .rost, .senf, .petrol, .schokobraun]
        case .winter: [.kuehlesWeiss, .tiefschwarz, .koenigsblau, .smaragd, .beere]
        }
    }

    /// Five colours outside the palette, shown under "Andere Farben".
    public var comparison: [PaletteColor] {
        switch self {
        case .fruehling: [.eisblau, .fuchsia, .reinweiss, .schwarz, .silbergrau]
        case .sommer: [.orange, .camel, .senf, .schwarz, .rost]
        case .herbst: [.eisblau, .fuchsia, .reinweiss, .silbergrau, .pink]
        case .winter: [.camel, .senf, .orange, .oliv, .rost]
        }
    }

    /// What the outfit engine uses: the colour families of the five everyday colours.
    public var colorFamilies: Set<ColorFamily> {
        Set(palette.map(\.family))
    }
}

/// A named colour of a palette. `hex` is data (like a garment colour), not a design token.
public struct PaletteColor: Hashable, Sendable, Identifiable {
    /// Clear colours stand out, muted ones look soft.
    public enum Clarity: Sendable { case clear, muted }

    public let name: String
    public let hex: String
    /// Set by hand to match the colour's name (O13). Classifying the hex is too coarse for muted
    /// colours: it reads Waldgrün as grey and Oliv as yellow.
    public let family: ColorFamily
    public let undertone: Undertone
    public let clarity: Clarity

    public var id: String { hex }
}

extension PaletteColor {
    private static func warm(_ name: String, _ hex: String, _ family: ColorFamily, _ clarity: Clarity = .muted) -> PaletteColor {
        PaletteColor(name: name, hex: hex, family: family, undertone: .warm, clarity: clarity)
    }

    private static func cool(_ name: String, _ hex: String, _ family: ColorFamily, _ clarity: Clarity = .clear) -> PaletteColor {
        PaletteColor(name: name, hex: hex, family: family, undertone: .cool, clarity: clarity)
    }

    // Frühling
    static let creme = warm("Creme", "#E8DECA", .beige)
    static let camel = warm("Camel", "#BE9972", .braun)
    static let salbei = warm("Salbei", "#A4AF96", .gruen)
    static let terrakotta = warm("Terrakotta", "#BC8068", .braun)
    static let waldgruen = warm("Waldgrün", "#3D4944", .gruen)
    // Sommer
    static let taubenblau = cool("Taubenblau", "#8DA2B8", .blau, .muted)
    static let rosenholz = cool("Rosenholz", "#C4A0A6", .rosa, .muted)
    static let lavendel = cool("Lavendel", "#A9A1C4", .lila, .muted)
    static let salbeigrau = cool("Salbeigrau", "#9DAAA2", .grau, .muted)
    static let schiefer = cool("Schiefer", "#4B5568", .blau, .muted)
    // Herbst
    static let oliv = warm("Oliv", "#6B6B3A", .gruen)
    static let rost = warm("Rost", "#A0522D", .orange)
    static let senf = warm("Senf", "#C99A2E", .gelb)
    static let petrol = warm("Petrol", "#2F5D62", .blau)
    static let schokobraun = warm("Schokobraun", "#5A3E2B", .braun)
    // Winter. Slightly softer white and black than the comparison colours, as specified.
    static let kuehlesWeiss = cool("Reinweiß", "#F7F7F5", .weiss)
    static let tiefschwarz = cool("Schwarz", "#1A1A1A", .schwarz)
    static let koenigsblau = cool("Königsblau", "#2A4BA0", .blau)
    static let smaragd = cool("Smaragd", "#0F7A5C", .gruen)
    static let beere = cool("Beere", "#8E2A55", .rosa)
    // Only for comparison
    static let eisblau = cool("Eisblau", "#CFE3F0", .blau)
    static let fuchsia = cool("Fuchsia", "#B0306A", .rosa)
    static let reinweiss = cool("Reinweiß", "#FFFFFF", .weiss)
    static let schwarz = cool("Schwarz", "#111111", .schwarz)
    static let silbergrau = cool("Silbergrau", "#B8BCC2", .grau, .muted)
    static let pink = cool("Pink", "#E07AA8", .rosa)
    static let orange = warm("Orange", "#E07B2E", .orange, .clear)
}
