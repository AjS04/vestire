import Foundation

/// Greeting on Heute by time of day (decision D7). No name until onboarding stores one.
public enum Greeting {
    /// 05:00–10:59 "Guten Morgen", 11:00–17:59 "Guten Tag", otherwise "Guten Abend".
    public static func text(for date: Date, calendar: Calendar = .current) -> String {
        switch calendar.component(.hour, from: date) {
        case 5..<11: "Guten Morgen"
        case 11..<18: "Guten Tag"
        default: "Guten Abend"
        }
    }
}

/// First-run checklist on Heute (Flow-07b/07c): guidance only — the engine still needs
/// a top + bottom (or a dress) and `OutfitEngine.minimumWardrobeCount` items.
public struct StarterChecklist: Equatable, Sendable {
    public var hasTop: Bool
    public var hasBottom: Bool
    public var hasShoes: Bool

    /// A dress counts as top and bottom.
    public init(categories: [ClothingCategory]) {
        let set = Set(categories)
        hasTop = set.contains(.oberteil) || set.contains(.kleid)
        hasBottom = set.contains(.hose) || set.contains(.rock) || set.contains(.kleid)
        hasShoes = set.contains(.schuhe)
    }

    public var doneCount: Int { [hasTop, hasBottom, hasShoes].filter { $0 }.count }
    public static let total = 3

    /// Items still missing from the starter set (at least 1 while the checklist is shown).
    public var remaining: Int { max(1, Self.total - doneCount) }

    /// "Dein erstes Outfit ist 3 Teile entfernt." / "… 1 Teil entfernt."
    public var headline: String {
        "Dein erstes Outfit ist \(remaining) \(remaining == 1 ? "Teil" : "Teile") entfernt."
    }
}
