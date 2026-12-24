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
/// 2. Colours: it doesn't bring the outfit to three or more accent colours.
/// 3. The first one of the day stays. Otherwise those not worn in the last 28 days come first, then those not
///    worn in the last 3, and a stable per-day hash decides. It leaves out the clothes, so all outfits of a day
///    get the same accessory if their colours allow it.
extension OutfitEngine {
    /// The clothes with today's accessory, e.g. for the outfit chosen under "Andere Outfits".
    public static func complete(_ clothes: [EngineItem], from wardrobe: [EngineItem], request: OutfitRequest) -> OutfitSuggestion {
        complete([clothes], from: wardrobe, request: request)[0]
    }

    static func complete(_ outfits: [[EngineItem]], from wardrobe: [EngineItem], request: OutfitRequest) -> [OutfitSuggestion] {
        let accessories = accessories(in: wardrobe, request: request)
        return outfits.map { clothes in
            let accessory = accessory(for: clothes, from: accessories)
            return explain(accessory.map { clothes + [$0] } ?? clothes, request: request)
        }
    }

    /// All accessories that suit today, the best first.
    static func accessories(in wardrobe: [EngineItem], request: OutfitRequest) -> [EngineItem] {
        guard request.accessory != .without else { return [] }
        let seed = dayOrdinal(request)
        let suitable = wardrobe.filter { $0.category == .accessoire && isAccessory($0, suitableFor: request) }
        let ranked: [(item: EngineItem, order: Int, tie: UInt64)] = suitable.map { item in
            (item, order(of: item, request: request), tieBreaker([item], seed: seed))
        }
        return ranked.sorted { ($0.order, $0.tie) < ($1.order, $1.tie) }.map(\.item)
    }

    /// The first one that goes with the colours of the clothes, or none.
    static func accessory(for clothes: [EngineItem], from accessories: [EngineItem]) -> EngineItem? {
        let accents = accentFamilies(of: clothes)
        return accessories.first { isCalm($0, with: accents) }
    }

    /// Rule 2. An outfit that already has three accent colours may get one of these, or a neutral one.
    static func isCalm(_ accessory: EngineItem, with accents: Set<ColorFamily>) -> Bool {
        let all = accents.union(accentFamilies(of: [accessory]))
        return all.count < 3 || all.count == accents.count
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

    /// Rule 3, lowest first.
    private static func order(of item: EngineItem, request: OutfitRequest) -> Int {
        if request.accessory == .keep(item.id) { return 0 }
        if !request.wornLately.isEmpty, !request.wornLately.contains(item.id) { return 1 }
        return request.recentlyWorn.contains(item.id) ? 3 : 2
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
