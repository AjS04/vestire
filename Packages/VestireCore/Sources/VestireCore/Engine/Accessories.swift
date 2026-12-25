import Foundation

/// What is known about the accessory of the day (#152).
public enum AccessoryToday: Hashable, Sendable {
    /// None was shown yet, so the engine picks one.
    case open
    /// The first one of the day. It stays as long as it suits the weather and the colours.
    case keep(UUID)
    /// Taken off for today ("Ohne Accessoire").
    case without
}

/// At most one accessory, added after the clothes are chosen (#152). So accessories never change which clothes
/// win, and the same clothes with another accessory are the same outfit (`combination`).
///
/// Rules:
/// 1. Weather: Schal, Mütze and Handschuhe below `coldLimitC`; Sonnenbrille and Hut above `warmLimitC` while no
///    rain is expected today; every other Art in any weather. Without an Art, the seasons of the item decide, and
///    without weather they also decide for the kinds that depend on it.
/// 2. Clothes: a Krawatte only with a top that is a Hemd or has a Hemdkragen, a Gürtel never with Leggings,
///    Jogginghose or Jumpsuit.
/// 3. Colours: it keeps the outfit at one accent colour or repeats one that is already there. Only one that was not
///    worn in the last 28 days (`isDue`) may bring in a second, while no calmer one is due. Never a third.
/// 4. The first one of the day stays. Otherwise those that are due come first, and of these the ones that go with
///    few outfits (`choice`), so they don't miss their chance. Then those not worn in the last 3 days, and a stable
///    per-day hash decides. It leaves out the clothes, so all outfits of a day get the same accessory if it goes with them.
///
/// If none fits, the outfit has no accessory.
extension OutfitEngine {
    /// The outfit of the day from these clothes, e.g. the one chosen under "Andere Outfits". It keeps the accessory
    /// of the day also when a calmer one is due by now, because it was added to the wardrobe meanwhile.
    public static func complete(_ clothes: [EngineItem], from wardrobe: [EngineItem], request: OutfitRequest) -> OutfitSuggestion {
        let accessories = accessories(in: wardrobe, request: request)
        if let kept = accessories.first, request.accessory == .keep(kept.id), goes(kept, with: clothes),
           isDue(kept, request: request), isBelowThreeAccents(kept, with: accentFamilies(of: clothes)) {
            return explain(clothes + [kept], request: request)
        }
        return complete([clothes], from: wardrobe, request: request)[0]
    }

    static func complete(_ outfits: [[EngineItem]], from wardrobe: [EngineItem], request: OutfitRequest) -> [OutfitSuggestion] {
        let accessories = accessories(in: wardrobe, request: request)
        return outfits.map { clothes in
            let accessory = accessory(for: clothes, from: accessories, request: request)
            return explain(accessory.map { clothes + [$0] } ?? clothes, request: request)
        }
    }

    /// All accessories that suit today's weather, in the order of rule 4.
    static func accessories(in wardrobe: [EngineItem], request: OutfitRequest) -> [EngineItem] {
        guard request.accessory != .without else { return [] }
        let seed = dayOrdinal(request)
        let suitable = wardrobe.filter { $0.category == .accessoire && isAccessory($0, suitableFor: request) }
        let ranked: [(item: EngineItem, order: Int, tie: UInt64)] = suitable.map { item in
            (item, order(of: item, request: request), tieBreaker([item], seed: seed))
        }
        return ranked.sorted { ($0.order, $0.tie) < ($1.order, $1.tie) }.map(\.item)
    }

    /// The first one that goes with the clothes and their colours, or none.
    /// - Parameter accessories: in the order of rule 4.
    static func accessory(for clothes: [EngineItem], from accessories: [EngineItem], request: OutfitRequest) -> EngineItem? {
        let accents = accentFamilies(of: clothes)
        let matching = accessories.filter { goes($0, with: clothes) }
        let calm = matching.first { isCalm($0, with: accents) }
        if let calm, isDue(calm, request: request) || request.accessory == .keep(calm.id) { return calm }
        return matching.first { isDue($0, request: request) && isBelowThreeAccents($0, with: accents) } ?? calm
    }

    /// Outfits with exactly this accessory (Kleidungsdetail, Entdecken). The user looks at this item, so two accent
    /// colours are better than nothing, but only if there is no calmer outfit with it.
    static func outfits(_ clothes: [[EngineItem]], with accessory: EngineItem) -> [[EngineItem]] {
        let matching = clothes.filter { goes(accessory, with: $0) }
        let calm = matching.filter { isCalm(accessory, with: accentFamilies(of: $0)) }
        let shown = calm.isEmpty ? matching.filter { isBelowThreeAccents(accessory, with: accentFamilies(of: $0)) } : calm
        return shown.map { $0 + [accessory] }
    }

    /// Rule 1.
    static func isAccessory(_ item: EngineItem, suitableFor request: OutfitRequest) -> Bool {
        let isInSeason = item.seasons.contains(request.season)
        switch item.traits.kind {
        case .schal, .muetze, .handschuhe:
            return request.weather.map { $0.temperatureC < coldLimitC } ?? isInSeason
        case .sonnenbrille, .hut:
            return request.weather.map { $0.temperatureC > warmLimitC && !$0.isRaining && request.laterRainLabel == nil } ?? isInSeason
        case .tasche, .guertel, .schmuck, .uhr, .tuch, .krawatte:
            return true
        default:
            return isInSeason
        }
    }

    /// Rule 2.
    static func goes(_ accessory: EngineItem, with clothes: [EngineItem]) -> Bool {
        switch accessory.traits.kind {
        case .krawatte:
            return clothes.contains { $0.category == .oberteil && ($0.traits.kind == .hemd || $0.traits.neckline == .hemdkragen) }
        case .guertel:
            return !clothes.contains { [.leggings, .jogginghose, .jumpsuit].contains($0.traits.kind) }
        default:
            return true
        }
    }

    /// Rule 3: no accent colour, the only one, or one of those that the clothes have.
    static func isCalm(_ accessory: EngineItem, with accents: Set<ColorFamily>) -> Bool {
        let all = accents.union(accentFamilies(of: [accessory]))
        return all.count < 2 || all.count == accents.count
    }

    private static func isBelowThreeAccents(_ accessory: EngineItem, with accents: Set<ColorFamily>) -> Bool {
        accents.union(accentFamilies(of: [accessory])).count < 3
    }

    /// Not worn in the last 28 days. Without any wear history nothing stands out.
    private static func isDue(_ accessory: EngineItem, request: OutfitRequest) -> Bool {
        !request.wornLately.isEmpty && !request.wornLately.contains(accessory.id)
    }

    /// Rule 4, lowest first.
    private static func order(of item: EngineItem, request: OutfitRequest) -> Int {
        if request.accessory == .keep(item.id) { return 0 }
        if isDue(item, request: request) { return 1 + choice(of: item) }
        return request.recentlyWorn.contains(item.id) ? 5 : 4
    }

    /// With how many outfits it goes: 0 for a tie, 1 for an accent colour, 2 for a neutral one, which always fits.
    private static func choice(of item: EngineItem) -> Int {
        item.traits.kind == .krawatte ? 0 : accentFamilies(of: [item]).isEmpty ? 2 : 1
    }
}

// MARK: - Comparing outfits

/// Something worn: an item of the wardrobe or its snapshot.
public protocol Wearable {
    var id: UUID { get }
    var category: ClothingCategory { get }
}

extension EngineItem: Wearable {}
extension ClothingItem: Wearable {}

extension Collection where Element: Wearable {
    /// The IDs that count when two outfits are compared: the clothes. With another scarf it is still the same
    /// outfit. An entry with accessories only (one marked on its own) is compared by these.
    public var combination: Set<UUID> {
        let clothes = filter { $0.category != .accessoire }
        return Set(clothes.isEmpty ? map(\.id) : clothes.map(\.id))
    }
}
