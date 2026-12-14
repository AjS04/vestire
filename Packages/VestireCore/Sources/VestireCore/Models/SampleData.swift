import Foundation
import SwiftData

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

extension WearTracker {
    /// Wears the sample items as if Vestire had been used for two months. For previews and UI tests of
    /// Statistik. Gives 14 entries in the last 30 days, and the boots and the coat as rediscovered.
    public static func wearSampleHistory(
        _ samples: [ClothingItem], now: Date = .now, calendar: Calendar = .current, in context: ModelContext
    ) throws {
        let pullover = samples[1], jeans = samples[3], chino = samples[4], skirt = samples[5]
        let coat = samples[7], sneakers = samples[9], boots = samples[10]
        let history: [(daysAgo: Int, items: [ClothingItem])] = [
            (60, [samples[2], skirt, boots, coat]),
            (27, [pullover, jeans, sneakers]), (25, [pullover, chino, sneakers]), (23, [jeans]),
            (19, [pullover, jeans, sneakers]), (17, [pullover, jeans, sneakers]), (16, [chino]),
            (15, [pullover, jeans, boots]), (12, [pullover, jeans, sneakers]), (10, [jeans]),
            (8, [pullover, jeans, boots, coat]), (5, [pullover, jeans, sneakers]), (4, [pullover, chino, boots]),
            (2, [pullover, jeans, sneakers]), (1, [jeans, samples[0], sneakers]),
        ]
        for entry in history {
            guard let date = calendar.date(byAdding: .day, value: -entry.daysAgo, to: now) else { continue }
            try wear(entry.items, on: date, calendar: calendar, in: context)
        }
    }
}
