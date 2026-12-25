import Foundation

/// An item of an outfit that has been in the wardrobe for a while ("ABWECHSLUNG", Flow-07.1).
public struct UnwornItem: Hashable, Sendable {
    public let item: EngineItem
    /// Calendar days since it was last worn.
    public let days: Int

    /// "Wollmantel seit 12 Tagen nicht getragen"
    public var text: String { "\(item.displayName) seit \(days) Tagen nicht getragen" }
}

extension WearTracker {
    /// From this many days on, an item counts as "lange nicht getragen".
    public static let longUnwornDays = 7

    /// The item that was not worn for the longest time, if that is at least `longUnwornDays`.
    /// Items without any entry are left out: Vestire doesn't know since when. Entries from `date`'s own
    /// day don't count, so the reasons stay the same after "Anziehen".
    public static func longestUnworn(
        of items: [EngineItem],
        in records: [WearRecord],
        before date: Date,
        calendar: Calendar
    ) -> UnwornItem? {
        let today = calendar.startOfDay(for: date)
        let dates = lastWorn(records.filter { $0.date < today })
        return items.compactMap { item -> UnwornItem? in
            guard let last = dates[item.id],
                  let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: last), to: today).day,
                  days >= longUnwornDays else { return nil }
            return UnwornItem(item: item, days: days)
        }
        .max { $0.days < $1.days }
    }
}

/// Short texts about one outfit for Andere Outfits (H-02). Explanation only, never part of ranking.
extension OutfitEngine {
    /// One reason, the most specific that applies: "Wollmantel seit 12 Tagen nicht getragen",
    /// "In deinen Farben", "Mit Jacke bei Regen", "Passt zum Winter", "Ruhige Farben".
    public static func shortReason(
        for items: [EngineItem], request: OutfitRequest, unworn: UnwornItem? = nil
    ) -> String {
        guard isInSeason(items, request.season) else {
            return "Nicht alles für den \(request.season.label) markiert"
        }
        if let unworn { return unworn.text }
        if isInPalette(items, request: request) { return "In deinen Farben" }
        if request.needsJacket, items.contains(where: { $0.category == .jacke }), let weather = request.weather {
            return weather.temperatureC < jacketThresholdC && !weather.isRaining && request.laterRainLabel == nil
                ? "Mit Jacke gegen die Kälte" : "Mit Jacke bei Regen"
        }
        let accents = ColorHarmony(items: items, type: nil).accents.count
        return accents < 2 ? "Ruhige Farben" : "Passt zum \(request.season.label)"
    }

    /// Names for the alternatives: the main piece and the first piece that is new compared to
    /// `current`, e.g. "Marine Strickpullover und Lederstiefel". All outfits of one day share the
    /// motto of `title(for:)`, so it could not tell them apart.
    public static func alternativeTitles(for outfits: [[EngineItem]], comparedTo current: Set<UUID>) -> [String] {
        var used: Set<String> = []
        return outfits.map { items in
            guard let lead = items.first else { return "" }
            let rest = items.dropFirst()
            let ordered = rest.filter { !current.contains($0.id) } + rest.filter { current.contains($0.id) }
            let titles = ordered.map { germanList([lead.displayName, $0.displayName]) }
            let title = titles.first { !used.contains($0) } ?? titles.first ?? lead.displayName
            used.insert(title)
            return title
        }
    }

    /// Why there is no outfit with this item today (K-07). One sentence for Kleidungsdetail.
    public static func noOutfitHint(for item: EngineItem, request: OutfitRequest) -> String {
        if item.category == .accessoire, !isAccessory(item, suitableFor: request) {
            switch item.traits.kind {
            case .schal, .muetze, .handschuhe: return "Schals, Mützen und Handschuhe schlägt Vestire bei Kälte vor."
            case .sonnenbrille, .hut: return "Sonnenbrillen und Hüte schlägt Vestire bei Wärme ohne Regen vor."
            default: return "Vestire schlägt es in den Jahreszeiten vor, für die du es markiert hast."
            }
        }
        if item.traits.kind == .krawatte { return "Krawatten schlägt Vestire zu Hemden vor." }
        if item.category == .jacke, !request.needsJacket { return "Jacken schlägt Vestire bei Kälte oder Regen vor." }
        return "Dafür fehlen noch passende Teile in deinem Kleiderschrank."
    }

    /// Whether the outfit fits today's weather, i.e. has a jacket exactly when one is needed.
    /// `nil` without weather.
    public static func suitsWeather(_ items: [EngineItem], request: OutfitRequest) -> Bool? {
        request.weather.map { _ in items.contains { $0.category == .jacke } == request.needsJacket }
    }
}
