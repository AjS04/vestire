import Foundation

/// Heuristic season suggestion — deliberately simple, the user can always change it.
///
/// - Jackets (category or label), coats, boots and cold-weather accessories → Herbst + Winter.
/// - Sandals, swimwear and sun hats → Frühling + Sommer.
/// - Everything else → all seasons.
///
/// Vision's taxonomy has no labels for shorts or tank tops, so warm-weather detection
/// relies on the labels above. When warm and cold labels both appear, the more confident wins.
public enum SeasonSuggester {
    public static let cold: Set<Season> = [.herbst, .winter]
    public static let warm: Set<Season> = [.fruehling, .sommer]

    static let coldLabels: Set<String> = [
        "jacket", "poncho", "boot", "ski_boot", "beanie", "scarf", "glove", "mitten",
    ]
    static let warmLabels: Set<String> = ["sandal", "swimsuit", "sunhat"]

    public static func suggest(category: ClothingCategory?, labels: [ClassificationLabel]) -> Set<Season> {
        let confident = labels.filter { $0.confidence >= CategorySuggester.minimumConfidence }
        let coldScore = confident.filter { coldLabels.contains($0.identifier) }.map(\.confidence).max() ?? 0
        let warmScore = confident.filter { warmLabels.contains($0.identifier) }.map(\.confidence).max() ?? 0

        if warmScore > coldScore { return warm }
        if coldScore > 0 || category == .jacke { return cold }
        return Set(Season.allCases)
    }
}
