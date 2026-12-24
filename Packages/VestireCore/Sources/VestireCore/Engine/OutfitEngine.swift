import Foundation

/// Value snapshot of a clothing item — the engine never touches SwiftData.
public struct EngineItem: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let name: String
    public let category: ClothingCategory
    public let seasons: Set<Season>
    public let colorHex: String
    /// Art, Ausschnitt, Ärmel, Länge as far as they are given (#151).
    public let traits: GarmentTraits

    public init(
        id: UUID = UUID(),
        name: String = "",
        category: ClothingCategory,
        seasons: Set<Season>,
        colorHex: String,
        traits: GarmentTraits = GarmentTraits()
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.seasons = seasons
        self.colorHex = colorHex
        self.traits = traits
    }

    var colorFamily: ColorFamily? { ColorFamily(hex: colorHex) }
    /// The name, or the category while there is none.
    var displayName: String { name.isEmpty ? category.label : name }

    /// Dark, muted blue trousers. They go with everything, so the harmony rule treats them as neutral;
    /// for the colour profile they stay blue.
    var isDenim: Bool {
        guard category == .hose, colorFamily == .blau, let color = RGBColor(hex: colorHex)?.hsl else { return false }
        return color.lightness < 0.35 && color.saturation < 0.45
    }

    /// Shoes for Herbst or Winter that are not also marked for Sommer.
    var isColdSeasonShoe: Bool {
        category == .schuhe && !seasons.isDisjoint(with: [.herbst, .winter]) && !seasons.contains(.sommer)
    }

    /// The details say it is too light for the cold or too warm for the heat (V8). `false` without details.
    func isWrong(for temperatureC: Double) -> Bool {
        temperatureC < OutfitEngine.coldLimitC && traits.isAiry || temperatureC > OutfitEngine.warmLimitC && traits.isWarm
    }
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
    public static let longUnwornDays = 28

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
    /// Combinations worn in the last 7 days, compared without accessories (`WearTracker.recentOutfits`).
    public var recentOutfits: Set<Set<UUID>>
    /// Items worn in the last `longUnwornDays` days. Every other one counts as not worn for a long time.
    /// Empty without a wear history: then nothing stands out.
    public var wornLately: Set<UUID>
    /// The accessory of the day, if one was shown or taken off already (#152).
    public var accessory: AccessoryToday
    public var calendar: Calendar

    public init(
        date: Date = .now,
        weather: WeatherContext? = nil,
        occasion: String? = nil,
        palette: Set<ColorFamily> = [],
        paletteWeight: Int = OutfitRequest.defaultPaletteWeight,
        recentlyWorn: Set<UUID> = [],
        recentOutfits: Set<Set<UUID>> = [],
        wornLately: Set<UUID> = [],
        accessory: AccessoryToday = .open,
        calendar: Calendar = .current
    ) {
        self.date = date
        self.weather = weather
        self.occasion = occasion
        self.palette = palette
        self.paletteWeight = paletteWeight
        self.recentlyWorn = recentlyWorn
        self.recentOutfits = recentOutfits
        self.wornLately = wornLately
        self.accessory = accessory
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
    /// The clothes, the main piece first, then at most one accessory.
    public let items: [EngineItem]
    /// Short texts for the ReasonChips, e.g. ["9 °C", "Regen erwartet", "Passt zum Herbst"].
    public let reasons: [String]
    /// One explanatory sentence, e.g. "Für 9 °C und Regen: Regenjacke, Pullover und Jeans."
    public let sentence: String
    /// Short card title, e.g. "Bereit für den Regen" (see `OutfitEngine.title(for:)`).
    public let title: String
    /// Of the clothes. The accessory never counts.
    public let score: Int

    public var id: String { items.map(\.id.uuidString).joined(separator: "+") }
    public var clothes: [EngineItem] { items.filter { $0.category != .accessoire } }
    public var accessory: EngineItem? { items.first { $0.category == .accessoire } }
    /// What makes it the same outfit as another one: the clothes, whatever the accessory (#152).
    public var combination: Set<UUID> { items.combination }
}

/// Rule-based outfit selection (H-01). Pure and deterministic: the same wardrobe, request and
/// day always give the same result; a new day can give a different one. No LLM in v1.
///
/// Rules:
/// 1. At least `minimumWardrobeCount` items, otherwise no suggestion.
/// 2. Base outfit: a dress, or a top plus trousers/skirt. Which items are possible depends on the
///    temperature: below `coldLimitC` only items for Herbst or Winter, above `warmLimitC` only items for
///    Frühling or Sommer. Without weather only items of the current season. If that gives nothing, all items.
/// 3. Jacket below `jacketThresholdC`, when it rains or when rain is forecast for later today;
///    shoes when available.
/// 4. Score (decided in #129, measured in docs/beleg/engine-analyse.md):
///    +1 per item of the current season,
///    +2 per item in the colour profile (`paletteWeight`; +1 when unsure), for at most two items,
///    +2 for shoes for the cold season in jacket weather,
///    −3 per item worn recently, −4 more if exactly this outfit was worn in the last 7 days,
///    +3 once if a garment was not worn in the last 28 days (`isDue`, #150),
///    −3 per item whose details don't suit the temperature: sleeveless or short below `coldLimitC`, a turtleneck
///    above `warmLimitC` (`isWrong(for:)`, #151). Such an item can still win, but it is never due,
///    colour harmony +2 (at most one non-neutral colour) / −2 (three or more); denim counts as neutral.
/// 5. Outfits within `nearTie` points of the best take turns: first those with a garment not worn in the last
///    28 days, so every garment gets its turn, in or outside the colour profile, and of these the ones with
///    shoes for the weather and calm colours (`turn`). Then a stable per-day hash decides, so the outfit varies
///    day to day but not during a day. The rest follow by score.
/// 6. New weather would still change the outfit, so Heute keeps the first one of the day: `suggestion(keeping:)`.
/// 7. At most one accessory is added at the very end, so it never changes which clothes win (Accessories.swift, #152).
public enum OutfitEngine {
    public static let minimumWardrobeCount = 3
    public static let jacketThresholdC = 12.0
    static let coldLimitC = 12.0
    static let warmLimitC = 20.0
    /// Outfits at most this many points below the best count as equally good.
    static let nearTie = 2
    /// So many items of the colour profile give points; more don't make an outfit better.
    static let maximumPaletteItems = 2
    /// For an outfit that is due (`isDue`).
    static let dueBonus = 3
    static let neutralFamilies: Set<ColorFamily> = [.schwarz, .weiss, .grau, .beige, .braun]

    public static func suggest(from wardrobe: [EngineItem], request: OutfitRequest) -> OutfitSuggestion? {
        suggestions(from: wardrobe, request: request, limit: 1).first
    }

    /// The outfit suggested earlier today, adapted to the weather now: everything stays except the jacket, which
    /// is there exactly when one is needed (the same one, if the outfit had one). Without it, new weather that
    /// crosses `coldLimitC` or `warmLimitC` would often change the whole outfit during the day.
    /// Missing shoes are added. `nil` if an item is gone or the rest is no outfit; then `suggest` applies again.
    /// - Parameter itemIDs: its clothes. The accessory of the day is part of the request.
    public static func suggestion(
        keeping itemIDs: [UUID],
        from wardrobe: [EngineItem],
        request: OutfitRequest
    ) -> OutfitSuggestion? {
        let earlier = wardrobe.filter { itemIDs.contains($0.id) }
        guard wardrobe.count >= minimumWardrobeCount, earlier.count == itemIDs.count else { return nil }

        let kept = earlier.filter { $0.category != .jacke }
        var candidates = earlier
        for category in [ClothingCategory.jacke, .schuhe] where !earlier.contains(where: { $0.category == category }) {
            candidates += suitable(wardrobe, request: request).filter { $0.category == category }
        }
        return rank(candidates, request: request, containing: Set(kept.map(\.id))).first
            .map { complete($0, from: wardrobe, request: request) }
    }

    /// Ranked, distinct suggestions (best first). The first one is today's outfit,
    /// the others are alternatives for "Anderes Outfit" (H-02).
    public static func suggestions(
        from wardrobe: [EngineItem],
        request: OutfitRequest,
        limit: Int = 3
    ) -> [OutfitSuggestion] {
        complete(Array(clothes(from: wardrobe, request: request).prefix(limit)), from: wardrobe, request: request)
    }

    /// All outfits for today without accessories, best first.
    private static func clothes(from wardrobe: [EngineItem], request: OutfitRequest) -> [[EngineItem]] {
        guard wardrobe.count >= minimumWardrobeCount else { return [] }
        let ranked = rank(suitable(wardrobe, request: request), request: request)
        return ranked.isEmpty ? rank(wardrobe, request: request) : ranked
    }

    /// Ranked, distinct outfits that can be built with this item (K-07, decision R4).
    /// Only filters, with the same rules and scores as `suggestions(from:request:limit:)`: the item is the only
    /// candidate of its category, and it must be part of the result. So jackets and accessories appear only when
    /// the weather asks for them, and any other item that doesn't suit today is matched with all items.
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
        guard let chosenToday else { return outfits }
        let chosen = complete(chosenToday, from: wardrobe, request: request)
        guard chosen.items.contains(where: { $0.id == itemID }) else { return outfits }
        return [chosen] + outfits.filter { $0.combination != chosen.combination }
    }

    /// Same for several items at once, e.g. a colour pair (E-01). Empty if they can't be worn together.
    /// If one is an accessory, the outfits have this one, also when another one is today's or none.
    public static func suggestions(
        containingAll itemIDs: Set<UUID>,
        from wardrobe: [EngineItem],
        request: OutfitRequest
    ) -> [OutfitSuggestion] {
        let items = wardrobe.filter { itemIDs.contains($0.id) }
        guard wardrobe.count >= minimumWardrobeCount, !items.isEmpty, items.count == itemIDs.count else { return [] }

        let accessories = items.filter { $0.category == .accessoire }
        guard accessories.count < 2, accessories.allSatisfy({ isAccessory($0, suitableFor: request) }) else { return [] }
        let categories = Set(items.map(\.category)), required = itemIDs.subtracting(accessories.map(\.id))
        let candidates = wardrobe.filter { !categories.contains($0.category) || itemIDs.contains($0.id) }
        var ranked = rank(suitable(candidates, request: request), request: request, containing: required)
        if ranked.isEmpty { ranked = rank(candidates, request: request, containing: required) }

        guard let accessory = accessories.first else { return complete(ranked, from: wardrobe, request: request) }
        return ranked.filter { isCalm(accessory, with: accentFamilies(of: $0)) }
            .map { explain($0 + [accessory], request: request) }
    }

    /// Outfits for "Neu kombiniert" on Entdecken (E-01): the best ones whose clothes were never worn together.
    /// Outfits with another main piece come first, so the cards don't all show the same pullover.
    /// - Parameter worn: the combinations of all wear entries (`WearRecord.combination`).
    public static func newOutfits(
        from wardrobe: [EngineItem],
        worn: Set<Set<UUID>>,
        request: OutfitRequest,
        limit: Int = 3
    ) -> [OutfitSuggestion] {
        let new = clothes(from: wardrobe, request: request).filter { !worn.contains($0.combination) }
        var leads: Set<UUID> = []
        let isFirstOfLead = new.map { outfit in outfit.first.map { leads.insert($0.id).inserted } ?? false }
        let ordered = [true, false].flatMap { first in zip(new, isFirstOfLead).filter { $1 == first }.map(\.0) }
        return complete(Array(ordered.prefix(limit)), from: wardrobe, request: request)
    }

    /// Outfits for "Andere Outfits" (H-02), best first, without the one with exactly the `current` clothes.
    /// Same rules and scores as `suggestions(from:request:limit:)`, which gives up to `limit` outfits of
    /// today's suitable items. Only if those are fewer than `minimum`, it is filled up: first with other shoes
    /// or jackets that suit today, then with the whole wardrobe.
    public static func alternatives(
        to current: Set<UUID>,
        from wardrobe: [EngineItem],
        request: OutfitRequest,
        minimum: Int = 2,
        limit: Int = 3
    ) -> [OutfitSuggestion] {
        guard wardrobe.count >= minimumWardrobeCount else { return [] }
        let suitable = suitable(wardrobe, request: request)

        var seen: Set<Set<UUID>> = [wardrobe.filter { current.contains($0.id) }.combination]
        var result: [[EngineItem]] = []
        func add(_ ranked: [[EngineItem]], upTo count: Int) {
            for outfit in ranked where result.count < count && seen.insert(outfit.combination).inserted {
                result.append(outfit)
            }
        }
        add(rank(suitable, request: request), upTo: limit)
        let fallbacks: [([EngineItem], allAdditions: Bool)] = [(suitable, true), (wardrobe, false), (wardrobe, true)]
        for (items, allAdditions) in fallbacks where result.count < minimum {
            add(rank(items, request: request, allAdditions: allAdditions), upTo: minimum)
        }
        return complete(result, from: wardrobe, request: request)
    }

    /// Reasons and sentence for a fixed set of items, without ranking — used to show an outfit
    /// that was already worn today ("Angezogen" state on Heute).
    public static func explain(_ items: [EngineItem], request: OutfitRequest) -> OutfitSuggestion {
        OutfitSuggestion(
            items: items,
            reasons: reasons(for: items, request: request),
            sentence: sentence(for: items, request: request),
            title: title(for: request),
            score: score(items.filter { $0.category != .accessoire }, request: request)
        )
    }

    // MARK: - Ranking

    /// The items that can be worn today: by temperature, or by season as long as there is no weather.
    private static func suitable(_ items: [EngineItem], request: OutfitRequest) -> [EngineItem] {
        let seasons: Set<Season> = switch request.weather?.temperatureC {
        case nil: [request.season]
        case let temperature? where temperature < coldLimitC: [.herbst, .winter]
        case let temperature? where temperature > warmLimitC: [.fruehling, .sommer]
        default: Set(Season.allCases)
        }
        return items.filter { !$0.seasons.isDisjoint(with: seasons) }
    }

    /// - Parameters:
    ///   - required: only outfits with all of these items.
    ///   - allAdditions: one outfit for every jacket and pair of shoes, instead of only the best ones.
    /// - Returns: the clothes of every outfit, best first.
    private static func rank(
        _ items: [EngineItem], request: OutfitRequest, containing required: Set<UUID> = [], allAdditions: Bool = false
    ) -> [[EngineItem]] {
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
        let scored = outfits.filter { required.isSubset(of: $0.map(\.id)) }
            .map { outfit in
                (outfit: outfit, score: score(outfit, request: request), turn: turn(outfit, request: request),
                 tie: tieBreaker(outfit, seed: seed))
            }
        guard let best = scored.map(\.score).max() else { return [] }
        // All near-ties share the best score here, so only their turn and the hash order them.
        func rankingScore(_ score: Int) -> Int { score >= best - nearTie ? best : score }

        return scored
            .sorted {
                let (first, second) = (rankingScore($0.score), rankingScore($1.score))
                if first != second { return first > second }
                return $0.turn != $1.turn ? $0.turn < $1.turn : $0.tie < $1.tie
            }
            .map(\.outfit)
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
        var paletteItems = 0
        for item in outfit {
            if item.seasons.contains(request.season) { total += 1 }
            if let family = item.colorFamily, request.palette.contains(family) { paletteItems += 1 }
            if request.recentlyWorn.contains(item.id) { total -= 3 }
            if isWrongForWeather(item, request: request) { total -= 3 }
            // The forecast counts, too (`needsJacket`), so the shoes don't change when the rain starts.
            if request.needsJacket, item.isColdSeasonShoe { total += 2 }
        }
        total += min(paletteItems, maximumPaletteItems) * request.paletteWeight
        let accents = accentFamilies(of: outfit).count
        if isDue(outfit, accents: accents, request: request) { total += dueBonus }
        if !request.recentOutfits.isEmpty, request.recentOutfits.contains(outfit.combination) { total -= 4 }
        switch accents {
        case 0, 1: total += 2
        case 2: break
        default: total -= 2
        }
        return total
    }

    private static func isWrongForWeather(_ item: EngineItem, request: OutfitRequest) -> Bool {
        request.weather.map { item.isWrong(for: $0.temperatureC) } ?? false
    }

    /// The outfit has a garment that was not worn in the last 28 days (`OutfitRequest.wornLately`). Not with three
    /// or more accent colours: a garment gets its turn in a calm outfit, and in weather it is made for.
    private static func isDue(_ outfit: [EngineItem], accents: Int, request: OutfitRequest) -> Bool {
        !request.wornLately.isEmpty && accents < 3
            && outfit.contains { !request.wornLately.contains($0.id) && !isWrongForWeather($0, request: request) }
    }

    /// Order of equally good outfits, lowest first: 0 to 3 for one that is due (shoes for the weather before
    /// light ones, then at most one accent colour before two), 4 for all others.
    private static func turn(_ outfit: [EngineItem], request: OutfitRequest) -> Int {
        let accents = accentFamilies(of: outfit).count
        guard isDue(outfit, accents: accents, request: request) else { return 4 }
        let hasLightShoes = request.needsJacket && !outfit.contains(where: \.isColdSeasonShoe)
        return (hasLightShoes ? 2 : 0) + (accents > 1 ? 1 : 0)
    }

    /// The colours that count for the harmony rule: not neutral, and not denim.
    static func accentFamilies(of outfit: [EngineItem]) -> Set<ColorFamily> {
        Set(outfit.filter { !$0.isDenim }.compactMap(\.colorFamily)).subtracting(neutralFamilies)
    }

    // MARK: - Explanation

    private static func reasons(for outfit: [EngineItem], request: OutfitRequest) -> [String] {
        var chips: [String] = []
        if let weather = request.weather {
            chips.append(weather.temperatureLabel)
            if weather.isRaining {
                chips.append("\(weather.precipitationLabel) erwartet")
            } else if let laterRain = request.laterRainLabel {
                chips.append(laterRain)
            }
        }
        if isInSeason(outfit, request.season) { chips.append("Passt zum \(request.season.label)") }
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

    /// All clothes are marked for the season. An accessory has its own rules (Accessories.swift).
    static func isInSeason(_ outfit: [EngineItem], _ season: Season) -> Bool {
        outfit.allSatisfy { $0.category == .accessoire || $0.seasons.contains(season) }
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

    /// Taken at noon: Foundation counts the days in GMT, so the number would change at 1 or 2 o'clock
    /// in Germany instead of at midnight.
    static func dayOrdinal(_ request: OutfitRequest) -> Int {
        let noon = request.calendar.date(bySettingHour: 12, minute: 0, second: 0, of: request.date) ?? request.date
        return request.calendar.ordinality(of: .day, in: .era, for: noon) ?? 0
    }

    /// FNV-1a over the day and the sorted item IDs. Stable across launches
    /// (Swift's `Hasher` is randomly seeded per process, so it can't be used here).
    static func tieBreaker(_ outfit: [EngineItem], seed: Int) -> UInt64 {
        let key = "\(seed)|" + outfit.map(\.id.uuidString).sorted().joined(separator: ",")
        var hash: UInt64 = 0xcbf2_9ce4_8422_2325
        for byte in key.utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01B3
        }
        return hash
    }
}
