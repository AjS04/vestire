import Foundation

/// German sentences for the colours on the colour profile (Flow-06). Templates only, no LLM.
public enum ColorExplanation {
    /// Shown under every sentence.
    public static let disclaimer = "Illustrative Einordnung, kein wissenschaftliches Ergebnis. Dein Stil bleibt frei."

    /// "Camel gehört zu deiner Palette. Warme, klare Töne harmonieren mit deinem warmen Unterton."
    public static func inPalette(_ color: PaletteColor, type: ColorType) -> String {
        let undertone = type.undertone == .warm ? "warmen" : "kühlen"
        return "\(color.name) gehört zu deiner Palette. \(type.character) Töne harmonieren mit deinem \(undertone) Unterton."
    }

    /// "Eisblau ist kühl und klar – an dir wirkt es eher härter."
    public static func comparison(_ color: PaletteColor) -> String {
        let undertone = color.undertone == .warm ? "warm" : "kühl"
        let (clarity, effect) = color.clarity == .clear ? ("klar", "härter") : ("gedeckt", "blasser")
        return "\(color.name) ist \(undertone) und \(clarity) – an dir wirkt es eher \(effect)."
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
