import Foundation

/// Why the colours of an outfit go together (H-05, Flow-17 and Flow-07.1). Templates from the colour
/// families of the garments and of the colour profile; illustrative, and it never affects ranking.
public struct ColorHarmony: Hashable, Sendable {
    /// Families of the outfit that are in the palette.
    public let inPalette: [ColorFamily]
    /// Neutral families outside the palette. Without a profile: all neutral families. Also the blue of dark jeans.
    public let calm: [ColorFamily]
    /// Other families outside the palette. Without a profile: all that are not neutral. Counted like in the engine.
    public let accents: [ColorFamily]
    public let title: String
    /// One or two full sentences for Outfitdetail. Never that a colour is outside the palette (#150).
    public let text: String
    /// Short version for "Warum dieses Outfit?". `nil` without a profile or without a palette colour.
    public let paletteReason: String?

    /// - Parameter type: colour type of the profile, `nil` without one.
    public init(items: [EngineItem], type: ColorType?) {
        var families: [ColorFamily] = []
        for family in items.compactMap(\.colorFamily) where !families.contains(family) { families.append(family) }
        let palette = type?.colorFamilies ?? []
        let others = families.filter { !palette.contains($0) }
        inPalette = families.filter(palette.contains)
        let accentFamilies = OutfitEngine.accentFamilies(of: items)
        calm = others.filter { !accentFamilies.contains($0) }
        accents = others.filter(accentFamilies.contains)

        guard let type else {
            let count = accents.count
            let mood = count > 2 ? "Lebendige" : "Ruhige"
            title = switch count {
            case 0: "Ruhige Kombination ohne Akzentfarbe"
            case 1: "Ruhige Kombination mit 1 Akzentfarbe"
            default: "\(mood) Kombination mit \(count) Akzentfarben"
            }
            text = Self.others(calm: calm, accents: accents)
            paletteReason = nil
            return
        }

        guard !inPalette.isEmpty else {
            title = "Dein eigener Mix"
            text = Self.others(calm: calm, accents: accents)
            paletteReason = nil
            return
        }

        // Same share as the engine's reason "In deinen Farben".
        let matching = items.filter { $0.colorFamily.map(palette.contains) ?? false }.count
        title = matching * 2 >= items.count
            ? "Harmonisch für deinen \(type.accusativeName)"
            : "Mit \(inPalette.count == 1 ? "einer Farbe" : "Farben") aus deiner Palette"
        let undertone = type.undertone == .warm ? "warmen" : "kühlen"
        let verbs = inPalette.count == 1 ? ("gehört", "passt") : ("gehören", "passen")
        text = ["\(Self.list(inPalette)) \(verbs.0) zu deiner Palette und \(verbs.1) zu deinem \(undertone) Unterton.",
                Self.others(calm: calm, accents: accents)]
            .filter { !$0.isEmpty }.joined(separator: " ")
        paletteReason = [
            "\(Self.list(inPalette)) aus deiner Palette",
            calm.isEmpty ? nil : "\(Self.list(calm)) als ruhiger Kontrast",
            accents.isEmpty ? nil : "\(Self.list(accents)) als Akzent",
        ].compactMap { $0 }.joined(separator: ", ") + "."
    }

    /// "Schwarz sorgt für Ruhe. Rot setzt einen Akzent."
    private static func others(calm: [ColorFamily], accents: [ColorFamily]) -> String {
        [
            calm.isEmpty ? nil : "\(list(calm)) \(calm.count == 1 ? "sorgt" : "sorgen") für Ruhe.",
            accents.isEmpty ? nil : "\(list(accents)) \(accents.count == 1 ? "setzt einen Akzent" : "setzen Akzente").",
        ].compactMap { $0 }.joined(separator: " ")
    }

    private static func list(_ families: [ColorFamily]) -> String {
        OutfitEngine.germanList(families.map(\.label))
    }
}

extension ColorType {
    /// After "für deinen": "warmen Frühling".
    var accusativeName: String {
        switch self {
        case .fruehling: "warmen Frühling"
        case .sommer: "kühlen Sommer"
        case .herbst: "warmen Herbst"
        case .winter: "klaren Winter"
        }
    }
}
