import Foundation

/// Builds a German item name from colour and category, e.g. "Blaues Oberteil", "Blauer Rock".
///
/// The name has no article, so the adjective takes the strong ending for the noun's gender:
/// neuter "-es", feminine "-e", masculine "-er", plural "-e".
/// Beige, orange, rosa and lila are not inflected in standard German ("Rosa Kleid").
public enum NameSuggester {
    enum Gender { case masculine, feminine, neuter, plural }

    /// `nil` category → "… Teil" (das Teil).
    public static func suggest(color: ColorFamily, category: ClothingCategory?) -> String {
        let noun = category?.label ?? "Teil"
        let gender = category.map(gender(of:)) ?? .neuter
        return "\(adjective(for: color, gender: gender)) \(noun)"
    }

    static func gender(of category: ClothingCategory) -> Gender {
        switch category {
        case .oberteil, .kleid, .accessoire: .neuter
        case .hose, .jacke: .feminine
        case .rock: .masculine
        case .schuhe: .plural
        }
    }

    static func adjective(for color: ColorFamily, gender: Gender) -> String {
        let stem: String
        switch color {
        case .schwarz: stem = "Schwarz"
        case .weiss: stem = "Weiß"
        case .grau: stem = "Grau"
        case .braun: stem = "Braun"
        case .rot: stem = "Rot"
        case .gelb: stem = "Gelb"
        case .gruen: stem = "Grün"
        case .blau: stem = "Blau"
        case .beige, .orange, .rosa, .lila: return color.label
        }
        switch gender {
        case .neuter: return stem + "es"
        case .feminine, .plural: return stem + "e"
        case .masculine: return stem + "er"
        }
    }
}
