import Foundation

/// Value snapshot of a clothing item — the engine never touches SwiftData.
public struct EngineItem: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let name: String
    public let category: ClothingCategory
    public let seasons: Set<Season>
    public let colorHex: String

    public init(
        id: UUID = UUID(),
        name: String = "",
        category: ClothingCategory,
        seasons: Set<Season>,
        colorHex: String
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.seasons = seasons
        self.colorHex = colorHex
    }

    var colorFamily: ColorFamily? { ColorFamily(hex: colorHex) }
    /// The name, or the category while there is none.
    var displayName: String { name.isEmpty ? category.label : name }
}

/// Weather input, already reduced to what the engine needs.
public struct WeatherContext: Hashable, Sendable, Codable {
    public let temperatureC: Double
    /// It is raining right now.
    public let isRaining: Bool
    /// Start of the first hour with expected rain on the day of the forecast (see `RainForecast`).
    /// `nil` = no rain expected, or no forecast available. Optional so that readings cached
    /// before the forecast existed can still be decoded.
    public let rainStartsAt: Date?
    /// The precipitation right now is snow or sleet. Only the wording changes ("Schnee"):
    /// snow always comes with `isRaining`, so the engine treats it like rain (jacket rule).
    public let isSnowing: Bool

    public init(temperatureC: Double, isRaining: Bool, rainStartsAt: Date? = nil, isSnowing: Bool = false) {
        self.temperatureC = temperatureC
        self.isRaining = isRaining || isSnowing
        self.rainStartsAt = rainStartsAt
        self.isSnowing = isSnowing
    }

    private enum CodingKeys: String, CodingKey { case temperatureC, isRaining, rainStartsAt, isSnowing }

    /// Readings cached before snow existed have no `isSnowing`.
    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            temperatureC: try container.decode(Double.self, forKey: .temperatureC),
            isRaining: try container.decode(Bool.self, forKey: .isRaining),
            rainStartsAt: try container.decodeIfPresent(Date.self, forKey: .rainStartsAt),
            isSnowing: try container.decodeIfPresent(Bool.self, forKey: .isSnowing) ?? false
        )
    }

    /// "Schnee" or "Regen": the word for what falls right now.
    public var precipitationLabel: String { isSnowing ? "Schnee" : "Regen" }

    /// The forecast rain hour, but only on the day it was made for: a cached forecast from
    /// yesterday says nothing about today. `nil` while it already rains.
    public func laterRain(on date: Date, calendar: Calendar = .current) -> Date? {
        guard !isRaining, let rainStartsAt, calendar.isDate(rainStartsAt, inSameDayAs: date) else { return nil }
        return rainStartsAt
    }

    /// "Regen ab 15 Uhr", or `nil` when no rain is expected later that day.
    public func laterRainLabel(on date: Date, calendar: Calendar = .current) -> String? {
        laterRain(on: date, calendar: calendar).map {
            "Regen ab \(calendar.component(.hour, from: $0)) Uhr"
        }
    }

    /// "9 °C"
    public var temperatureLabel: String {
        "\(Int(temperatureC.rounded())) °C"
    }
}

/// Everything the engine may take into account. Missing inputs (no weather, no calendar,
/// no colour profile yet) are simply left out — the engine still returns an outfit.
public struct OutfitRequest: Sendable {
    public static let defaultPaletteWeight = 2

    public var date: Date
    public var weather: WeatherContext?
    /// Title of today's most relevant calendar event, e.g. "Meeting" (P-04).
    public var occasion: String?
    /// Colour families of the user's colour profile (A-06). Empty = no profile yet.
    public var palette: Set<ColorFamily>
    /// Points per item in the palette. Lower when the user is unsure about the profile (A-07).
    public var paletteWeight: Int
    /// Items worn in the last few days; the engine avoids repeating them.
    public var recentlyWorn: Set<UUID>
    public var calendar: Calendar

    public init(
        date: Date = .now,
        weather: WeatherContext? = nil,
        occasion: String? = nil,
        palette: Set<ColorFamily> = [],
        paletteWeight: Int = OutfitRequest.defaultPaletteWeight,
        recentlyWorn: Set<UUID> = [],
        calendar: Calendar = .current
    ) {
        self.date = date
        self.weather = weather
        self.occasion = occasion
        self.palette = palette
        self.paletteWeight = paletteWeight
        self.recentlyWorn = recentlyWorn
        self.calendar = calendar
    }

    public var season: Season { Season.current(for: date, calendar: calendar) }

    /// "Regen ab 15 Uhr" when it is dry now but rain is forecast for later today.
    public var laterRainLabel: String? { weather?.laterRainLabel(on: date, calendar: calendar) }

    /// Cold, raining, or rain later today. `false` without weather.
    public var needsJacket: Bool {
        weather.map { $0.temperatureC < OutfitEngine.jacketThresholdC || $0.isRaining || laterRainLabel != nil } ?? false
    }
}

public struct OutfitSuggestion: Identifiable, Hashable, Sendable {
    public let items: [EngineItem]
    /// Short texts for the ReasonChips, e.g. ["9 °C", "Regen erwartet", "Passt zum Herbst"].
    public let reasons: [String]
    /// One explanatory sentence, e.g. "Für 9 °C und Regen: Regenjacke, Pullover und Jeans."
    public let sentence: String
    /// Short card title, e.g. "Bereit für den Regen" (see `OutfitEngine.title(for:)`).
    public let title: String
    public let score: Int

    public var id: String { items.map(\.id.uuidString).joined(separator: "+") }
}

/// Rule-based outfit selection (H-01). Pure and deterministic: the same wardrobe, request and
/// day always give the same result; a new day can give a different one. No LLM in v1.
///
/// Rules:
/// 1. At least `minimumWardrobeCount` items, otherwise no suggestion.
/// 2. Base outfit: a dress, or a top plus trousers/skirt. Items of the current season first;
///    if that gives nothing, all items.
/// 3. Jacket below `jacketThresholdC`, when it rains or when rain is forecast for later today;
///    shoes when available.
/// 4. Score: +2 per item in the colour profile (`paletteWeight`; +1 when unsure),
///    −3 per item worn recently,
///    colour harmony +2 (at most one non-neutral colour) / −2 (three or more).
/// 5. Ties are broken by a stable per-day hash, so the outfit varies day to day.
public enum OutfitEngine {
    public static let minimumWardrobeCount = 3
    public static let jacketThresholdC = 12.0
    static let neutralFamilies: Set<ColorFamily> = [.schwarz, .weiss, .grau, .beige, .braun]

    public static func suggest(from wardrobe: [EngineItem], request: OutfitRequest) -> OutfitSuggestion? {
        suggestions(from: wardrobe, request: request, limit: 1).first
    }

    /// Ranked, distinct suggestions (best first). The first one is today's outfit,
    /// the others are alternatives for "Anderes Outfit" (H-02).
    public static func suggestions(
        from wardrobe: [EngineItem],
        request: OutfitRequest,
        limit: Int = 3
    ) -> [OutfitSuggestion] {
        guard wardrobe.count >= minimumWardrobeCount, limit > 0 else { return [] }

        let inSeason = wardrobe.filter { $0.seasons.contains(request.season) }
        var ranked = rank(inSeason, request: request, seasonMatched: true)
        if ranked.isEmpty {
            ranked = rank(wardrobe, request: request, seasonMatched: false)
        }
        return Array(ranked.prefix(limit))
    }

    /// Ranked, distinct outfits that can be built with this item (K-07, decision R4).
    /// Only filters, with the same rules and scores as `suggestions(from:request:limit:)`: the item is the only
    /// candidate of its category, and it must be part of the result. So jackets appear only when the
    /// weather asks for one, accessories never, and an item out of season is matched with all items.
    public static func suggestions(
        containing itemID: UUID,
        from wardrobe: [EngineItem],
        request: OutfitRequest
    ) -> [OutfitSuggestion] {
        suggestions(containingAll: [itemID], from: wardrobe, request: request)
    }

    /// Outfits with this item for Kleidungsdetail (K-07): if the outfit chosen for today (H-02) contains the
    /// item, it comes first, and the same combination is not listed again.
    public static func suggestions(
        containing itemID: UUID,
        from wardrobe: [EngineItem],
        request: OutfitRequest,
        chosenToday: [EngineItem]?
    ) -> [OutfitSuggestion] {
        let outfits = suggestions(containing: itemID, from: wardrobe, request: request)
        guard let chosen = chosenToday, chosen.contains(where: { $0.id == itemID }) else { return outfits }
        let chosenIDs = Set(chosen.map(\.id))
        return [explain(chosen, request: request)] + outfits.filter { Set($0.items.map(\.id)) != chosenIDs }
    }

    /// Same for several items at once, e.g. a colour pair (E-01). Empty if they can't be worn together.
    public static func suggestions(
        containingAll itemIDs: Set<UUID>,
        from wardrobe: [EngineItem],
        request: OutfitRequest
    ) -> [OutfitSuggestion] {
        let items = wardrobe.filter { itemIDs.contains($0.id) }
        guard wardrobe.count >= minimumWardrobeCount, !items.isEmpty, items.count == itemIDs.count else { return [] }

        func withAll(_ outfits: [OutfitSuggestion]) -> [OutfitSuggestion] {
            outfits.filter { itemIDs.isSubset(of: $0.items.map(\.id)) }
        }
        let categories = Set(items.map(\.category))
        let candidates = wardrobe.filter { !categories.contains($0.category) || itemIDs.contains($0.id) }
        let inSeason = candidates.filter { $0.seasons.contains(request.season) }
        let ranked = withAll(rank(inSeason, request: request, seasonMatched: true))
        if !ranked.isEmpty { return ranked }
        return withAll(rank(candidates, request: request, seasonMatched: false))
    }

    /// Outfits for "Neu kombiniert" on Entdecken (E-01): the best ones that were never worn exactly like this.
    /// Outfits with another main piece come first, so the cards don't all show the same pullover.
    public static func newOutfits(
        from wardrobe: [EngineItem],
        worn: Set<Set<UUID>>,
        request: OutfitRequest,
        limit: Int = 3
    ) -> [OutfitSuggestion] {
        let new = suggestions(from: wardrobe, request: request, limit: .max).filter { !worn.contains(Set($0.items.map(\.id))) }
        var leads: Set<UUID> = []
        let firstOfLead = new.filter { outfit in outfit.items.first.map { leads.insert($0.id).inserted } ?? false }
        let firstIDs = Set(firstOfLead.map(\.id))
        return Array((firstOfLead + new.filter { !firstIDs.contains($0.id) }).prefix(limit))
    }

    /// Outfits for "Andere Outfits" (H-02), best first, without the one with exactly the `current` items.
    /// Same rules and scores as `suggestions(from:request:limit:)`, which gives up to `limit` outfits of
    /// the season. Only if those are fewer than `minimum`, it is filled up: first with other shoes or
    /// jackets of the season, then with the whole wardrobe.
    public static func alternatives(
        to current: Set<UUID>,
        from wardrobe: [EngineItem],
        request: OutfitRequest,
        minimum: Int = 2,
        limit: Int = 3
    ) -> [OutfitSuggestion] {
        guard wardrobe.count >= minimumWardrobeCount else { return [] }
        let inSeason = wardrobe.filter { $0.seasons.contains(request.season) }

        var seen: Set<Set<UUID>> = [current]
        var result: [OutfitSuggestion] = []
        func add(_ ranked: [OutfitSuggestion], upTo count: Int) {
            for outfit in ranked where result.count < count && seen.insert(Set(outfit.items.map(\.id))).inserted {
                result.append(outfit)
            }
        }
        add(rank(inSeason, request: request, seasonMatched: true), upTo: limit)
        let fallbacks: [([EngineItem], allAdditions: Bool)] = [(inSeason, true), (wardrobe, false), (wardrobe, true)]
        for (items, allAdditions) in fallbacks where result.count < minimum {
            add(rank(items, request: request, seasonMatched: false, allAdditions: allAdditions), upTo: minimum)
        }
        return result.map { explain($0.items, request: request) }
    }

    /// Reasons and sentence for a fixed set of items, without ranking — used to show an outfit
    /// that was already worn today ("Angezogen" state on Heute).
    public static func explain(_ items: [EngineItem], request: OutfitRequest) -> OutfitSuggestion {
        let seasonMatched = items.allSatisfy { $0.seasons.contains(request.season) }
        return OutfitSuggestion(
            items: items,
            reasons: reasons(for: items, request: request, seasonMatched: seasonMatched),
            sentence: sentence(for: items, request: request),
            title: title(for: request),
            score: score(items, request: request)
        )
    }

    // MARK: - Ranking

    /// - Parameter allAdditions: one outfit for every jacket and pair of shoes, instead of only the best ones.
    private static func rank(
        _ items: [EngineItem], request: OutfitRequest, seasonMatched: Bool, allAdditions: Bool = false
    ) -> [OutfitSuggestion] {
        let byCategory = Dictionary(grouping: items, by: \.category)
        let bottoms = (byCategory[.hose] ?? []) + (byCategory[.rock] ?? [])

        var bases: [[EngineItem]] = (byCategory[.kleid] ?? []).map { [$0] }
        for top in byCategory[.oberteil] ?? [] {
            for bottom in bottoms {
                bases.append([top, bottom])
            }
        }
        guard !bases.isEmpty else { return [] }

        let jackets = request.needsJacket ? byCategory[.jacke] ?? [] : []
        let shoes = byCategory[.schuhe] ?? []
        let seed = dayOrdinal(request)

        let outfits = [jackets, shoes].reduce(bases) { outfits, candidates in
            guard !candidates.isEmpty else { return outfits }
            return outfits.flatMap { outfit in
                let additions = allAdditions
                    ? candidates
                    : [bestAddition(from: candidates, to: outfit, request: request, seed: seed)].compactMap { $0 }
                return additions.map { outfit + [$0] }
            }
        }
        let scored = outfits.map { outfit -> (outfit: [EngineItem], score: Int, tie: UInt64) in
            (outfit, score(outfit, request: request), tieBreaker(outfit, seed: seed))
        }
        .sorted { $0.score != $1.score ? $0.score > $1.score : $0.tie < $1.tie }

        return scored.map { entry in
            OutfitSuggestion(
                items: entry.outfit,
                reasons: reasons(for: entry.outfit, request: request, seasonMatched: seasonMatched),
                sentence: sentence(for: entry.outfit, request: request),
                title: title(for: request),
                score: entry.score
            )
        }
    }

    private static func bestAddition(
        from candidates: [EngineItem],
        to outfit: [EngineItem],
        request: OutfitRequest,
        seed: Int
    ) -> EngineItem? {
        candidates
            .map { ($0, score(outfit + [$0], request: request), tieBreaker(outfit + [$0], seed: seed)) }
            .min { $0.1 != $1.1 ? $0.1 > $1.1 : $0.2 < $1.2 }?
            .0
    }

    static func score(_ outfit: [EngineItem], request: OutfitRequest) -> Int {
        var total = 0
        for item in outfit {
            if let family = item.colorFamily, request.palette.contains(family) { total += request.paletteWeight }
            if request.recentlyWorn.contains(item.id) { total -= 3 }
        }
        let accents = Set(outfit.compactMap(\.colorFamily).filter { !neutralFamilies.contains($0) })
        switch accents.count {
        case 0, 1: total += 2
        case 2: break
        default: total -= 2
        }
        return total
    }

    // MARK: - Explanation

    private static func reasons(for outfit: [EngineItem], request: OutfitRequest, seasonMatched: Bool) -> [String] {
        var chips: [String] = []
        if let weather = request.weather {
            chips.append(weather.temperatureLabel)
            if weather.isRaining {
                chips.append("\(weather.precipitationLabel) erwartet")
            } else if let laterRain = request.laterRainLabel {
                chips.append(laterRain)
            }
        }
        if seasonMatched { chips.append("Passt zum \(request.season.label)") }
        if isInPalette(outfit, request: request) { chips.append("In deinen Farben") }
        return chips
    }

    private static func sentence(for outfit: [EngineItem], request: OutfitRequest) -> String {
        var context: [String] = []
        if let weather = request.weather {
            let rain = weather.isRaining ? weather.precipitationLabel : request.laterRainLabel
            context.append(weather.temperatureLabel + (rain.map { " und \($0)" } ?? ""))
        }
        if let occasion = request.occasion, !occasion.isEmpty {
            context.append("deinen Termin „\(occasion)“")
        }
        let lead = context.isEmpty ? "Für heute" : "Für " + context.joined(separator: " und ")
        let names = germanList(outfit.map(\.displayName))
        let tail = isInPalette(outfit, request: request) ? " – in deinen Farben." : "."
        return "\(lead): \(names)\(tail)"
    }

    /// Card title from templates. Deterministic; first match wins:
    /// appointment → rain → temperature band → season (when there is no weather).
    /// Explanation only — it never affects ranking or scoring.
    public static func title(for request: OutfitRequest) -> String {
        if let occasion = request.occasion, !occasion.isEmpty {
            return "Bereit für deinen Termin"
        }
        if let weather = request.weather {
            if weather.isRaining { return "Bereit für den \(weather.precipitationLabel)" }
            switch weather.temperatureC {
            case ..<5: return "Warm eingepackt"
            case ..<jacketThresholdC: return "Gut geschichtet"
            case ..<18: return "Angenehm durch deinen Tag"
            case ..<25: return "Leicht durch deinen Tag"
            default: return "Luftig durch die Hitze"
            }
        }
        switch request.season {
        case .fruehling: return "Frisch in den Frühling"
        case .sommer: return "Leicht durch den Sommer"
        case .herbst: return "Bereit für den Herbst"
        case .winter: return "Warm durch den Winter"
        }
    }

    /// At least half of the items are in the palette. `false` without a profile.
    public static func isInPalette(_ outfit: [EngineItem], request: OutfitRequest) -> Bool {
        guard !request.palette.isEmpty else { return false }
        let matching = outfit.filter { $0.colorFamily.map(request.palette.contains) ?? false }.count
        return matching * 2 >= outfit.count
    }

    /// "A", "A und B", "A, B und C"
    static func germanList(_ parts: [String]) -> String {
        switch parts.count {
        case 0: ""
        case 1: parts[0]
        default: parts.dropLast().joined(separator: ", ") + " und " + parts[parts.count - 1]
        }
    }

    // MARK: - Determinism

    private static func dayOrdinal(_ request: OutfitRequest) -> Int {
        request.calendar.ordinality(of: .day, in: .era, for: request.date) ?? 0
    }

    /// FNV-1a over the day and the sorted item IDs. Stable across launches
    /// (Swift's `Hasher` is randomly seeded per process, so it can't be used here).
    private static func tieBreaker(_ outfit: [EngineItem], seed: Int) -> UInt64 {
        let key = "\(seed)|" + outfit.map(\.id.uuidString).sorted().joined(separator: ",")
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in key.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01B3
        }
        return hash
    }
}
