import Foundation

/// Value snapshot of a clothing item — the engine never touches SwiftData.
public struct EngineItem: Identifiable, Hashable, Sendable {
    public let id: UUID
    public let category: ClothingCategory
    public let seasons: Set<Season>
    public let colorHex: String

    public init(id: UUID = UUID(), category: ClothingCategory, seasons: Set<Season>, colorHex: String) {
        self.id = id
        self.category = category
        self.seasons = seasons
        self.colorHex = colorHex
    }
}

/// Weather input, already reduced to what the engine needs.
public struct WeatherContext: Hashable, Sendable {
    public let temperatureC: Double
    public let isRaining: Bool

    public init(temperatureC: Double, isRaining: Bool) {
        self.temperatureC = temperatureC
        self.isRaining = isRaining
    }
}

public struct OutfitSuggestion: Hashable, Sendable {
    public let items: [EngineItem]
    /// German reason texts for the ReasonChips.
    public let reasons: [String]
}

/// Picks today's outfit. Pure function: same input → same output, no I/O.
///
/// Current rules (stub — to be extended in the Heute & engine issues):
/// 1. Only items that fit the season.
/// 2. Either a dress, or a top plus a bottom (Hose/Rock).
/// 3. Add a jacket below `jacketThresholdC` or when it rains.
/// 4. Add shoes if available.
public enum OutfitEngine {
    public static let jacketThresholdC = 12.0

    public static func suggest(
        from wardrobe: [EngineItem],
        weather: WeatherContext,
        season: Season
    ) -> OutfitSuggestion? {
        let available = wardrobe.filter { $0.seasons.contains(season) }
        func first(_ categories: ClothingCategory...) -> EngineItem? {
            available.first { categories.contains($0.category) }
        }

        var items: [EngineItem] = []
        var reasons: [String] = ["Passt zum \(season.label)"]

        if let dress = first(.kleid) {
            items.append(dress)
        } else if let top = first(.oberteil), let bottom = first(.hose, .rock) {
            items += [top, bottom]
        } else {
            return nil
        }

        let needsJacket = weather.temperatureC < jacketThresholdC || weather.isRaining
        if needsJacket, let jacket = first(.jacke) {
            items.append(jacket)
            reasons.append(weather.isRaining
                ? "Regen erwartet"
                : "Jacke, weil es unter \(Int(jacketThresholdC)) °C hat")
        }

        if let shoes = first(.schuhe) {
            items.append(shoes)
        }

        return OutfitSuggestion(items: items, reasons: reasons)
    }
}
