import Foundation

/// Search and filter state of the Kleiderschrank screen (K-05).
/// Pure value type: the matching logic is tested without SwiftData.
public struct WardrobeFilter: Equatable, Sendable {
    public var searchText: String = ""
    public var category: ClothingCategory?
    public var colorFamily: ColorFamily?
    public var season: Season?

    public init(
        searchText: String = "",
        category: ClothingCategory? = nil,
        colorFamily: ColorFamily? = nil,
        season: Season? = nil
    ) {
        self.searchText = searchText
        self.category = category
        self.colorFamily = colorFamily
        self.season = season
    }

    /// True if anything narrows the list.
    public var isActive: Bool {
        !trimmedQuery.isEmpty || category != nil || colorFamily != nil || season != nil
    }

    /// True if the colour or season filter (the toolbar menu) is set.
    public var hasMenuFilters: Bool {
        colorFamily != nil || season != nil
    }

    public mutating func reset() {
        self = WardrobeFilter()
    }

    /// Core matching rule. Search looks at the name, the category label and the colour family label,
    /// ignoring case and accents ("grun" finds "Grün").
    public func matches(name: String, category: ClothingCategory, colorHex: String, seasons: Set<Season>) -> Bool {
        if let wanted = self.category, wanted != category { return false }
        if let wanted = season, !seasons.contains(wanted) { return false }

        let family = ColorFamily(hex: colorHex)
        if let wanted = colorFamily, wanted != family { return false }

        let query = trimmedQuery
        guard !query.isEmpty else { return true }
        let haystack = [name, category.label, family?.label ?? ""]
        return haystack.contains { $0.localizedStandardContains(query) }
    }

    public func matches(_ item: ClothingItem) -> Bool {
        matches(name: item.name, category: item.category, colorHex: item.colorHex, seasons: item.seasons)
    }

    private var trimmedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

extension WardrobeFilter {
    /// German count label for the result line, e.g. "1 Teil", "12 Teile".
    public static func countLabel(_ count: Int) -> String {
        count == 1 ? "1 Teil" : "\(count) Teile"
    }
}
