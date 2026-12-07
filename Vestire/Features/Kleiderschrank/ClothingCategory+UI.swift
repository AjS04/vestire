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

    /// Plural label for the category chips.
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

extension RGBColor {
    var swiftUIColor: Color {
        Color(red: red, green: green, blue: blue)
    }
}
