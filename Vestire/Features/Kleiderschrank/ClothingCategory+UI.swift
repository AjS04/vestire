import SwiftUI
import VestireCore

extension ClothingCategory {
    /// SF Symbol shown on a tile while an item has no photo yet.
    var symbolName: String {
        switch self {
        case .oberteil: "tshirt"
        case .hose: "figure.walk"
        case .rock: "triangle"
        case .kleid: "figure.stand.dress"
        case .jacke: "hanger"
        case .schuhe: "shoe"
        case .accessoire: "bag"
        }
    }

    /// Order of the category chips (Flow-10); Röcke and Kleider are not in Figma and come last.
    static let chipOrder: [ClothingCategory] = [.oberteil, .hose, .schuhe, .jacke, .accessoire, .rock, .kleid]

    /// Plural label for chips, the details row and "Automatisch erkannt".
    var pluralLabel: String {
        switch self {
        case .oberteil: "Oberteile"
        case .hose: "Hosen"
        case .rock: "Röcke"
        case .kleid: "Kleider"
        case .jacke: "Jacken"
        case .schuhe: "Schuhe"
        case .accessoire: "Accessoires"
        }
    }
}

extension Set<Season> {
    /// "Herbst / Winter"; all four read "Ganzjährig". Empty when none is chosen.
    var label: String {
        count == Season.allCases.count
            ? "Ganzjährig"
            : Season.allCases.filter(contains).map(\.label).joined(separator: " / ")
    }
}

extension RGBColor {
    var swiftUIColor: Color {
        Color(red: red, green: green, blue: blue)
    }
}
