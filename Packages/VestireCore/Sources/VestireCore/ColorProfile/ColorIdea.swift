import Foundation

/// "Creme trifft Camel" (Flow-18, Flow-19, E-01): two colours of the palette that the user can wear
/// together, only with items they already have. Templates only, no LLM; illustrative.
///
/// Rules:
/// - An item has a palette colour when its `ColorFamily` is the explicit family of that colour. If the palette
///   has two colours of one family, the nearer one counts.
/// - The two colours have different families, because the family can't tell two browns apart reliably.
/// - There must be an outfit with both items. One of them can be an accessory that suits today and doesn't add a
///   second accent colour; no other accessory is added.
public struct ColorIdea: Hashable, Sendable, Identifiable {
    public let type: ColorType
    public let first: PaletteColor
    public let second: PaletteColor
    /// What "Diese Kombination anziehen" records.
    public let outfit: [EngineItem]
    /// The items of the outfit in one of the two colours.
    public let matching: [EngineItem]
    /// Today's season.
    public let season: Season

    public var id: String { first.id + second.id }

    /// The items that only complete the outfit.
    public var added: [EngineItem] { outfit.filter { !matching.contains($0) } }
    /// See `OutfitSuggestion.combination`.
    public var combination: Set<UUID> { outfit.combination }
    var isInSeason: Bool { OutfitEngine.isInSeason(outfit, season) }

    // MARK: - Finding

    /// Best ideas first: those for the current season, then in the order of the palette.
    public static func ideas(
        from wardrobe: [EngineItem], type: ColorType, request: OutfitRequest, limit: Int = 3
    ) -> [ColorIdea] {
        guard wardrobe.count >= OutfitEngine.minimumWardrobeCount else { return [] }
        // Before the shortlist: a hat for the summer must not take the place of a scarf in winter.
        let wardrobe = wardrobe.filter { $0.category != .accessoire || OutfitEngine.isAccessory($0, suitableFor: request) }
        // The idea is about its two colours, so none of the outfits gets the day's accessory.
        var request = request
        request.accessory = .without
        let palette = type.palette
        let colors = Dictionary(uniqueKeysWithValues: wardrobe.compactMap { item in
            color(of: item, in: palette).map { (item.id, $0) }
        })
        let candidates = palette.map { color in
            (color, shortlist(wardrobe.filter { colors[$0.id] == color }, perCategory: 1, request: request))
        }
        let fillers = shortlist(wardrobe, perCategory: 3, request: request)

        var ideas: [ColorIdea] = []
        for (index, (first, firstItems)) in candidates.enumerated() {
            for (second, secondItems) in candidates.dropFirst(index + 1) where first.family != second.family {
                let outfits = firstItems.flatMap { a in
                    secondItems.compactMap { b in outfit(with: a, b, fillers: fillers, request: request) }
                }
                guard let best = best(outfits, request: request) else { continue }
                ideas.append(ColorIdea(
                    type: type, first: first, second: second, outfit: best,
                    matching: best.filter { colors[$0.id] == first || colors[$0.id] == second }, season: request.season
                ))
            }
        }
        return Array((ideas.filter(\.isInSeason) + ideas.filter { !$0.isInSeason }).prefix(limit))
    }

    static func color(of item: EngineItem, in palette: [PaletteColor]) -> PaletteColor? {
        guard let family = item.colorFamily, let lab = RGBColor(hex: item.colorHex).map(LabColor.init) else { return nil }
        func distance(_ color: PaletteColor) -> Double {
            guard let other = RGBColor(hex: color.hex).map(LabColor.init) else { return .infinity }
            return hypot(hypot(lab.l - other.l, lab.a - other.a), lab.b - other.b)
        }
        return palette.filter { $0.family == family }.min { distance($0) < distance($1) }
    }

    /// A few items per category, because the engine scores every combination and this runs on every redraw:
    /// of this season, not worn recently, then by name.
    private static func shortlist(_ items: [EngineItem], perCategory count: Int, request: OutfitRequest) -> [EngineItem] {
        func rank(_ item: EngineItem) -> (Int, Int, String, String) {
            (item.seasons.contains(request.season) ? 0 : 1, request.recentlyWorn.contains(item.id) ? 1 : 0,
             item.name, item.id.uuidString)
        }
        return ClothingCategory.allCases.flatMap { category in
            items.filter { $0.category == category }.sorted { rank($0) < rank($1) }.prefix(count)
        }
    }

    private static func outfit(
        with a: EngineItem, _ b: EngineItem, fillers: [EngineItem], request: OutfitRequest
    ) -> [EngineItem]? {
        let wardrobe = [a, b] + fillers.filter { $0 != a && $0 != b }
        // The season is only a preference for the engine; an idea is completed with items of the season if possible.
        let outfits = OutfitEngine.suggestions(containingAll: [a.id, b.id], from: wardrobe, request: request)
            .filter { outfit in outfit.accessory.map { OutfitEngine.isCalm($0, with: OutfitEngine.accentFamilies(of: outfit.clothes)) } ?? true }
            .map(\.items)
        return outfits.first { OutfitEngine.isInSeason($0, request.season) } ?? outfits.first
    }

    /// In season before out of season, garments before accessories, then the score of the engine.
    private static func best(_ outfits: [[EngineItem]], request: OutfitRequest) -> [EngineItem]? {
        func rank(_ outfit: [EngineItem]) -> (Int, Int, Int) {
            (OutfitEngine.isInSeason(outfit, request.season) ? 0 : 1,
             outfit.contains { $0.category == .accessoire } ? 1 : 0,
             -OutfitEngine.score(outfit, request: request))
        }
        return outfits.min { rank($0) < rank($1) }
    }

    // MARK: - Texts

    /// "Creme trifft Camel"
    public var title: String { "\(first.name) trifft \(second.name)" }
    /// "Passt zum warmen Frühling"
    public var badge: String { "Passt zum \(type.accusativeName)" }
    public var explanation: String { Self.explanation(first, second) }

    public var completionNote: String? {
        added.isEmpty ? nil : "Für ein ganzes Outfit ergänzt: \(OutfitEngine.germanList(added.map(\.displayName)))."
    }

    public var seasonNote: String? {
        isInSeason ? nil : "Nicht alle Teile sind für den \(season.label) eingetragen."
    }

    public static func subtitle(_ type: ColorType) -> String {
        "Eine \(type.undertone == .warm ? "warme" : "kühle") Basis. Ganz ohne neue Teile."
    }

    public static func teaser(_ type: ColorType) -> String {
        let mood = switch type {
        case .fruehling: "Sanfte Wärme."
        case .sommer: "Sanfte Kühle."
        case .herbst: "Erdige Wärme."
        case .winter: "Klare Farben."
        }
        return mood + " Mit deinen eigenen Lieblingsteilen."
    }

    /// Lightness of the two colours, then how calm they are. From this difference in CIELAB lightness
    /// one colour clearly looks light and the other dark.
    private static let lightnessContrast = 35.0

    static func explanation(_ first: PaletteColor, _ second: PaletteColor) -> String {
        func lightness(_ color: PaletteColor) -> Double { RGBColor(hex: color.hex).map { LabColor($0).l } ?? 50 }
        let (light, dark) = lightness(first) >= lightness(second) ? (first, second) : (second, first)
        let contrast = lightness(light) - lightness(dark) >= lightnessContrast
            ? "\(light.name) bringt Licht, \(dark.name) gibt dem Look Tiefe."
            : "Die \(first.undertone == .warm ? "warmen" : "kühlen") Nuancen liegen nah beieinander."

        let neutral = [first, second].filter { OutfitEngine.neutralFamilies.contains($0.family) }
        let accents = [first, second].filter { !neutral.contains($0) }
        let mood = if accents.isEmpty {
            "So bleibt der Look ruhig."
        } else if neutral.isEmpty {
            "Beide Farben dürfen auffallen."
        } else {
            "\(neutral[0].name) hält sich zurück, \(accents[0].name) setzt den Akzent."
        }
        return "\(contrast) \(mood) Beide gehören zu deiner Palette."
    }
}
