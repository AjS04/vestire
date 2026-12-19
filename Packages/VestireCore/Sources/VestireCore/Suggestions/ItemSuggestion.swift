import Foundation

/// Pre-filled values for the details form (K-03). Every field may be missing.
public struct ItemSuggestion: Equatable, Sendable {
    public var category: ClothingCategory?
    /// Detected main colour as "#RRGGBB".
    public var colorHex: String?
    /// `nil` when there were no classifier labels to base a guess on.
    public var seasons: Set<Season>?

    public init(category: ClothingCategory? = nil, colorHex: String? = nil, seasons: Set<Season>? = nil) {
        self.category = category
        self.colorHex = colorHex
        self.seasons = seasons
    }

    public var colorFamily: ColorFamily? { colorHex.flatMap(ColorFamily.init(hex:)) }

    /// Name from the suggested colour and category, or `nil` without a colour.
    public var name: String? {
        colorFamily.map { NameSuggester.suggest(color: $0, category: category) }
    }

    /// Combines classifier labels (`nil` when Vision failed) and pixels into one suggestion.
    /// A category the user taught (`learning`) wins over the lookup table.
    public static func make(
        labels: [ClassificationLabel]?,
        rgba: [UInt8]?, width: Int, height: Int,
        isCutout: Bool,
        learning: CategoryLearning = CategoryLearning()
    ) -> ItemSuggestion {
        let category = labels.flatMap(learning.suggest(from:))
        let color = rgba.flatMap { DominantColor.find(rgba: $0, width: width, height: height, ignoresBorder: !isCutout) }
        let seasons = labels.map { SeasonSuggester.suggest(category: category, labels: $0) }
        return ItemSuggestion(category: category, colorHex: color?.hex, seasons: seasons)
    }
}
