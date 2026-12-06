import Foundation

/// Clothing categories offered in the Kategoriewahl sheet.
/// Stored as raw strings in SwiftData so predicates and migrations stay simple.
public enum ClothingCategory: String, Codable, CaseIterable, Sendable {
    case oberteil, hose, rock, kleid, jacke, schuhe, accessoire

    /// German UI label.
    public var label: String {
        switch self {
        case .oberteil: "Oberteil"
        case .hose: "Hose"
        case .rock: "Rock"
        case .kleid: "Kleid"
        case .jacke: "Jacke"
        case .schuhe: "Schuhe"
        case .accessoire: "Accessoire"
        }
    }
}

public enum Season: String, Codable, CaseIterable, Sendable {
    case fruehling, sommer, herbst, winter

    public var label: String {
        switch self {
        case .fruehling: "Frühling"
        case .sommer: "Sommer"
        case .herbst: "Herbst"
        case .winter: "Winter"
        }
    }

    /// Meteorological season for a date (Mar–May spring, Jun–Aug summer, …).
    public static func current(for date: Date, calendar: Calendar = .current) -> Season {
        switch calendar.component(.month, from: date) {
        case 3...5: .fruehling
        case 6...8: .sommer
        case 9...11: .herbst
        default: .winter
        }
    }
}
