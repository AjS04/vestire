import Testing
@testable import VestireCore

@Suite("ColorFamily")
struct ColorFamilyTests {
    @Test("Classifies typical garment colours", arguments: [
        ("#000000", ColorFamily.schwarz),
        ("#FFFFFF", .weiss),
        ("#F5F2EA", .weiss),
        ("#808080", .grau),
        ("#2F4F86", .blau),
        ("#1F2A44", .blau),
        ("#C0392B", .rot),
        ("#3E7B5E", .gruen),
        ("#8B5A2B", .braun),
        ("#C19A6B", .braun),
        ("#E8D8B8", .beige),
        ("#E67E22", .orange),
        ("#F4C430", .gelb),
        ("#8E44AD", .lila),
        ("#FF69B4", .rosa),
        ("#F4C2C2", .rosa),
    ])
    func classify(hex: String, expected: ColorFamily) {
        #expect(ColorFamily(hex: hex) == expected)
    }

    /// A garment in exactly a palette colour must match that palette (O13).
    @Test("Palette and comparison colours classify as their explicit family", arguments: ColorType.allCases)
    func paletteColoursAreConsistent(type: ColorType) {
        for color in type.palette + type.comparison {
            #expect(ColorFamily(hex: color.hex) == color.family, "\(color.name) \(color.hex)")
        }
    }

    /// Colours close to the limits for muted and dark colours, so a palette fix doesn't pull in its neighbours.
    @Test("Neighbours of the muted and dark colours", arguments: [
        ("#3A3D3B", ColorFamily.grau), // anthracite with a hint of green, next to Waldgrün
        ("#9DA5A0", .grau), // light greenish grey
        ("#556B2F", .gruen), // olive drab
        ("#BDB76B", .gelb), // khaki: light enough to stay yellow
        ("#722F37", .rot), // burgundy
        ("#CD5C5C", .rot), // vivid, not dusty
        ("#C9A49B", .rosa), // dusty rose
        ("#0000FF", .blau),
        ("#4B0082", .lila), // indigo
        ("#FFA500", .orange),
        ("#B5651D", .braun), // cognac leather
        ("#8B4513", .braun), // saddle brown
        ("#6B4226", .braun),
    ])
    func neighbours(hex: String, expected: ColorFamily) {
        #expect(ColorFamily(hex: hex) == expected)
    }

    @Test("Rejects invalid hex strings", arguments: ["", "#12345", "#GGGGGG", "blue"])
    func invalid(hex: String) {
        #expect(ColorFamily(hex: hex) == nil)
    }

    @Test("Swatch colours classify as their own family")
    func swatchesAreConsistent() {
        for family in ColorFamily.allCases {
            #expect(ColorFamily(hex: family.swatchHex) == family, "\(family) swatch")
        }
    }
}

@Suite("WardrobeFilter")
struct WardrobeFilterTests {
    private func matches(
        _ filter: WardrobeFilter,
        name: String = "Dunkle Jeans",
        category: ClothingCategory = .hose,
        colorHex: String = "#2E3A59",
        seasons: Set<Season> = Set(Season.allCases)
    ) -> Bool {
        filter.matches(name: name, category: category, colorHex: colorHex, seasons: seasons)
    }

    @Test("Empty filter matches everything and is inactive")
    func emptyFilter() {
        let filter = WardrobeFilter()
        #expect(matches(filter))
        #expect(!filter.isActive)
    }

    @Test("Search ignores case, accents and surrounding spaces", arguments: ["jeans", "  JEANS ", "dunkle"])
    func searchName(query: String) {
        #expect(matches(WardrobeFilter(searchText: query)))
    }

    @Test("Search also finds category and colour labels")
    func searchLabels() {
        #expect(matches(WardrobeFilter(searchText: "hose")))
        #expect(matches(WardrobeFilter(searchText: "blau")))
        #expect(matches(WardrobeFilter(searchText: "grun"), name: "T-Shirt", category: .oberteil, colorHex: "#5E8B5A"))
        #expect(!matches(WardrobeFilter(searchText: "rock")))
    }

    @Test("Category, colour and season narrow the result")
    func attributeFilters() {
        #expect(!matches(WardrobeFilter(category: .oberteil)))
        #expect(matches(WardrobeFilter(category: .hose)))
        #expect(!matches(WardrobeFilter(colorFamily: .rot)))
        #expect(matches(WardrobeFilter(colorFamily: .blau)))
        #expect(!matches(WardrobeFilter(season: .winter), seasons: [.sommer]))
    }

    @Test("The green filter finds forest green and olive", arguments: ["#3D4944", "#6B6B3A"])
    func mutedGreens(hex: String) {
        #expect(matches(WardrobeFilter(colorFamily: .gruen), colorHex: hex))
        #expect(!matches(WardrobeFilter(colorFamily: .grau), colorHex: hex))
        #expect(!matches(WardrobeFilter(colorFamily: .gelb), colorHex: hex))
    }

    /// Pins what the Kleiderschrank filter and the tiles show for the sample wardrobe.
    @Test("Colour families of the sample items")
    func sampleFamilies() {
        let families = ClothingItem.makeSamples().map { ColorFamily(hex: $0.colorHex) }
        #expect(families == [
            .weiss, .blau, .gruen, .blau, .braun, .rosa, .braun, .braun, .blau, .weiss, .braun, .rot,
        ])
    }

    @Test("Reset clears every field")
    func reset() {
        var filter = WardrobeFilter(searchText: "x", category: .rock, colorFamily: .rot, season: .winter)
        #expect(filter.isActive && filter.hasMenuFilters)
        filter.reset()
        #expect(filter == WardrobeFilter())
    }

    @Test("Count label uses German singular and plural")
    func countLabel() {
        #expect(WardrobeFilter.countLabel(1) == "1 Teil")
        #expect(WardrobeFilter.countLabel(0) == "0 Teile")
        #expect(WardrobeFilter.countLabel(12) == "12 Teile")
    }

    @Test("Sample data covers every category")
    func samples() {
        let categories = Set(ClothingItem.makeSamples().map(\.category))
        #expect(categories == Set(ClothingCategory.allCases))
    }
}
