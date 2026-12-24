import Foundation

/// German sentences for the colours on the colour profile (Flow-06) and Kleidungsdetail (Flow-16). Templates only, no LLM.
/// They say what a colour goes with, never that it doesn't suit someone (#150, checked by `NoJudgingTests`).
public enum ColorExplanation {
    /// Shown under every sentence. The engine has to keep the second part: `EngineAnalysisTests.everyGarmentGetsItsTurn`.
    public static let disclaimer =
        "Illustrative Einordnung, kein wissenschaftliches Ergebnis. Alle deine Teile bleiben in den Vorschlägen."

    /// "Camel gehört zu deiner Palette. Warme, klare Töne harmonieren mit deinem warmen Unterton."
    public static func inPalette(_ color: PaletteColor, type: ColorType) -> String {
        let undertone = type.undertone == .warm ? "warmen" : "kühlen"
        return "\(color.name) gehört zu deiner Palette. \(type.character) Töne harmonieren mit deinem \(undertone) Unterton."
    }

    /// "Eisblau ist kühl und klar. Trag es, wie du magst – besonders schön mit Waldgrün dazu."
    public static func comparison(_ color: PaletteColor, type: ColorType) -> String {
        let undertone = color.undertone == .warm ? "warm" : "kühl"
        let clarity = color.clarity == .clear ? "klar" : "gedeckt"
        let partner = OutfitEngine.germanList(partners(for: color.hex, type: type, count: 1).map(\.name))
        return "\(color.name) ist \(undertone) und \(clarity). Trag es, wie du magst – besonders schön mit \(partner) dazu."
    }

    /// Kleidungsdetail (K-07): the heading for the item's colour and, outside the palette, what goes with it.
    public static func item(hex: String, type: ColorType) -> (title: String, text: String?) {
        guard let family = ColorFamily(hex: hex) else { return ("Deine Farben", nil) }
        if type.colorFamilies.contains(family) { return ("Passt zu deinen Farben", nil) }
        let partners = OutfitEngine.germanList(partners(for: hex, type: type, count: 2).map(\.name))
        return ("So kombinierst du \(family.label)", "Besonders schön mit \(partners) aus deiner Palette.")
    }

    /// The palette colours that differ most from this one in lightness (CIELAB), in the order of the palette.
    private static func partners(for hex: String, type: ColorType, count: Int) -> [PaletteColor] {
        func lightness(_ hex: String) -> Double { RGBColor(hex: hex).map { LabColor($0).l } ?? 50 }
        let own = lightness(hex)
        let best = type.palette.sorted { abs(lightness($0.hex) - own) > abs(lightness($1.hex) - own) }.prefix(count)
        return type.palette.filter(best.contains)
    }
}

extension ColorType {
    /// Before "Töne" or "Nuancen".
    public var character: String {
        switch self {
        case .fruehling: "Warme, klare"
        case .sommer: "Kühle, sanfte"
        case .herbst: "Warme, erdige"
        case .winter: "Kühle, klare"
        }
    }
}
