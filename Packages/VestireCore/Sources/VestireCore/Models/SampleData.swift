import Foundation

extension ClothingItem {
    /// Twelve example items for previews and the debug "Beispieldaten" menu.
    /// Returns new instances on every call (SwiftData objects can only live in one context).
    public static func makeSamples(now: Date = .now) -> [ClothingItem] {
        let rows: [(String, ClothingCategory, String, Set<Season>)] = [
            ("Weißes Leinenhemd", .oberteil, "#F5F2EA", [.fruehling, .sommer]),
            ("Marine Strickpullover", .oberteil, "#1F2A44", [.herbst, .winter]),
            ("Salbeigrünes T-Shirt", .oberteil, "#9CAF88", [.fruehling, .sommer]),
            ("Dunkle Jeans", .hose, "#2E3A59", Set(Season.allCases)),
            ("Camel Chino", .hose, "#C19A6B", [.fruehling, .herbst]),
            ("Plisseerock", .rock, "#8E6C8A", [.fruehling, .herbst]),
            ("Terracotta-Kleid", .kleid, "#C4663B", [.fruehling, .sommer]),
            ("Wollmantel", .jacke, "#6B4E3D", [.herbst, .winter]),
            ("Regenjacke", .jacke, "#3E5C76", [.fruehling, .herbst]),
            ("Weiße Sneaker", .schuhe, "#F4F3EF", Set(Season.allCases)),
            ("Lederstiefel", .schuhe, "#4A3326", [.herbst, .winter]),
            ("Seidenschal", .accessoire, "#B5485D", Set(Season.allCases)),
        ]
        return rows.enumerated().map { index, row in
            ClothingItem(
                name: row.0,
                category: row.1,
                colorHex: row.2,
                seasons: row.3,
                createdAt: now.addingTimeInterval(Double(-index) * 86_400)
            )
        }
    }
}
