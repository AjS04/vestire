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

    /// Pale neutrals and muted purples (bekannte-fehler: "Eierschale zählt als Gelb, Flieder als Rosa").
    /// Hex values from the CSS named colours and Wikipedia's lists of colours. Before the fix the first
    /// eleven were yellow, orange or pink; every other colour here kept its family.
    @Test("Named colours: pale neutrals are beige, muted purples lilac, vivid colours unchanged", arguments: [
        // Pale warm neutrals → beige (before: yellow or orange)
        ("eggshell", "#F0EAD6", ColorFamily.beige),
        ("cream", "#FFFDD0", .beige),
        ("beige", "#F5F5DC", .beige),
        ("champagne", "#F7E7CE", .beige),
        ("antique white", "#FAEBD7", .beige),
        ("lemon chiffon", "#FFFACD", .beige),
        // Muted purple-pinks → lilac (before: pink)
        ("lilac", "#C8A2C8", .lila),
        ("plum", "#DDA0DD", .lila),
        ("thistle", "#D8BFD8", .lila),
        ("pastel purple", "#B39EB5", .lila),
        ("mauve skirt (sample)", "#8E6C8A", .lila),
        // Unchanged neighbours
        ("ivory", "#FFFFF0", .weiss),
        ("lavender (CSS, nearly white)", "#E6E6FA", .weiss),
        ("lavender (floral)", "#B57EDC", .lila),
        ("mauve", "#E0B0FF", .lila),
        ("wisteria", "#C9A0DC", .lila),
        ("tan", "#D2B48C", .beige),
        ("bone", "#E3DAC9", .beige),
        ("khaki", "#F0E68C", .gelb),
        ("pale yellow", "#FFFF99", .gelb),
        ("gold", "#FFD700", .gelb),
        ("mustard", "#E1AD01", .gelb),
        ("navajo white", "#FFDEAD", .orange),
        ("fuchsia", "#FF00FF", .rosa),
        ("orchid", "#DA70D6", .rosa),
        ("hot pink", "#FF69B4", .rosa),
        ("medium violet red", "#C71585", .rosa),
        ("pink", "#FFC0CB", .rosa),
        ("dusty rose", "#C9A49B", .rosa),
    ])
    func namedColours(name: String, hex: String, expected: ColorFamily) {
        #expect(ColorFamily(hex: hex) == expected, "\(name) \(hex)")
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
        seasons: Set<Season> = Set(Season.allCases),
        traits: GarmentTraits = GarmentTraits()
    ) -> Bool {
        filter.matches(name: name, category: category, colorHex: colorHex, seasons: seasons, traits: traits)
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

    @Test("Search finds the details (#151)", arguments: [
        ("Rollkragen", true), ("rollkr", true), ("langarm", true), ("pullover", true), ("cropped", true), ("Kurzarm", false),
    ])
    func searchDetails(query: String, isFound: Bool) {
        let traits = GarmentTraits(kind: .pullover, neckline: .rollkragen, sleeve: .langarm, length: .cropped)
        #expect(matches(WardrobeFilter(searchText: query), name: "Lieblingsteil", category: .oberteil, traits: traits) == isFound)
        #expect(!matches(WardrobeFilter(searchText: query), name: "Lieblingsteil", category: .oberteil))
    }

    @Test("\"Art\" narrows the category; items without one are left out")
    func kindFilter() {
        let filter = WardrobeFilter(category: .hose, kind: .jeans)
        #expect(filter.isActive && filter.hasMenuFilters)
        #expect(matches(filter, traits: GarmentTraits(kind: .jeans)))
        #expect(!matches(filter, traits: GarmentTraits(kind: .chino)))
        #expect(!matches(filter))
    }

    @Test("Another category, or none, clears \"Art\"")
    func kindFollowsCategory() {
        var filter = WardrobeFilter(category: .hose, kind: .jeans)
        filter.category = .hose
        #expect(filter.kind == .jeans)
        filter.category = .rock
        #expect(filter.kind == nil)
        filter.kind = .jeansrock
        filter.category = nil
        #expect(filter.kind == nil && !filter.isActive)
        #expect(WardrobeFilter(kind: .jeans).kind == nil)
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
            // Plisseerock (#8E6C8A, muted mauve) is lilac since the muted-purple rule; before it was pink.
            .weiss, .blau, .gruen, .blau, .braun, .lila, .braun, .braun, .blau, .weiss, .braun, .rot,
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
