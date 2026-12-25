import Foundation

/// One outfit to choose on Andere Outfits (H-02), with its title and one short reason.
public struct OutfitOption: Identifiable, Hashable, Sendable {
    public let outfit: OutfitSuggestion
    public let title: String
    public let reason: String

    public var id: OutfitSuggestion.ID { outfit.id }
}

/// What Andere Outfits offers. Puts the engine's results together, never part of ranking.
extension OutfitEngine {
    /// The current outfit first, then alternatives to it. If one of its items is gone (archived
    /// meanwhile), it starts from today's suggestion.
    public static func options(
        alternativesTo currentIDs: [UUID],
        from wardrobe: [EngineItem],
        records: [WearRecord],
        request: OutfitRequest
    ) -> [OutfitOption] {
        let currentItems = currentIDs.compactMap { id in wardrobe.first { $0.id == id } }
        let isComplete = !currentItems.isEmpty && currentItems.count == currentIDs.count
        guard let current = isComplete
            ? explain(currentItems, request: request)
            : suggest(from: wardrobe, request: request) else { return [] }

        let currentSet = Set(current.items.map(\.id))
        let others = alternatives(to: currentSet, from: wardrobe, request: request)
        // Named by their clothes: the accessory is the same for all of them.
        let titles = alternativeTitles(for: others.map(\.clothes), comparedTo: currentSet)
        // A piece that is also in the current outfit says nothing about the alternative.
        return [option(current, title: current.title, ignoring: [], records: records, request: request)]
            + zip(others, titles).map { option($0, title: $1, ignoring: currentSet, records: records, request: request) }
    }

    /// Outfits with this item, best first ("Neu kombinieren" on Statistik, E-02).
    public static func options(
        with itemID: UUID,
        from wardrobe: [EngineItem],
        records: [WearRecord],
        request: OutfitRequest,
        limit: Int = 4
    ) -> [OutfitOption] {
        let outfits = suggestions(containing: itemID, from: wardrobe, request: request).prefix(limit)
        let titles = alternativeTitles(for: outfits.map(\.clothes), comparedTo: [itemID])
        return zip(outfits, titles).map { option($0, title: $1, ignoring: [itemID], records: records, request: request) }
    }

    /// - Parameter ignored: items that don't count for "seit 12 Tagen nicht getragen".
    private static func option(
        _ outfit: OutfitSuggestion, title: String, ignoring ignored: Set<UUID>, records: [WearRecord], request: OutfitRequest
    ) -> OutfitOption {
        let unworn = WearTracker.longestUnworn(
            of: outfit.items.filter { !ignored.contains($0.id) }, in: records, before: request.date, calendar: request.calendar
        )
        return OutfitOption(
            outfit: outfit, title: title, reason: shortReason(for: outfit.items, request: request, unworn: unworn)
        )
    }
}
