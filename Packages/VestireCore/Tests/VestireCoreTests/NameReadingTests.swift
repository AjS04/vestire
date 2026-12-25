import Testing
@testable import VestireCore

/// Category and details from the name the user types (#151).
@Suite("NameReading (K-03)")
struct NameReadingTests {
    /// What the form would suggest: only details that the category has.
    private func read(_ name: String) -> (category: ClothingCategory?, traits: GarmentTraits) {
        let reading = NameReading(name)
        return (reading.category, reading.traits.fitting(reading.category))
    }

    @Test("In a German compound the last part decides", arguments: [
        ("Rollkragenpullover", ClothingCategory.oberteil, GarmentTraits(kind: .pullover, neckline: .rollkragen)),
        ("Jeansjacke", .jacke, GarmentTraits(kind: .jeansjacke)),
        ("Jeansrock", .rock, GarmentTraits(kind: .jeansrock)),
        ("Blusenkleid", .kleid, GarmentTraits(kind: .blusenkleid)),
        ("Strickjacke", .oberteil, GarmentTraits(kind: .strickjacke)),
        ("Handtasche", .accessoire, GarmentTraits(kind: .tasche)),
        ("Armbanduhr", .accessoire, GarmentTraits(kind: .uhr)),
        ("Langarmshirt", .oberteil, GarmentTraits(kind: .tshirt, sleeve: .langarm)),
        ("Rockkonzert T-Shirt", .oberteil, GarmentTraits(kind: .tshirt)),
        ("Hemdbluse", .oberteil, GarmentTraits(kind: .bluse)),
        ("Hosenrock", .rock, GarmentTraits()),
        ("Handschuhe", .accessoire, GarmentTraits(kind: .handschuhe)),
        ("Turnschuhe", .schuhe, GarmentTraits(kind: .sneaker)),
        ("Stiefeletten", .schuhe, GarmentTraits(kind: .stiefeletten)),
        ("Sweatshirt", .oberteil, GarmentTraits(kind: .pullover)),
        ("Trägertop", .oberteil, GarmentTraits(kind: .top, sleeve: .traeger)),
        ("Minirock", .rock, GarmentTraits(length: .mini)),
        ("Wollmütze", .accessoire, GarmentTraits(kind: .muetze)),
    ])
    func compounds(name: String, category: ClothingCategory, traits: GarmentTraits) {
        let result = read(name)
        #expect(result.category == category)
        #expect(result.traits == traits)
    }

    @Test("Every way to write it: hyphens, spaces, case, umlauts", arguments: [
        "T-Shirt", "t-shirt", "T Shirt", "TShirt", "  Blaues T-Shirt  ", "T–Shirt",
    ])
    func spelling(name: String) {
        #expect(read(name).category == .oberteil)
        #expect(read(name).traits.kind == .tshirt)
    }

    @Test("A compound written as two words is still one", arguments: [
        ("Blaue Jeans Jacke", ClothingKind.jeansjacke), ("Jeans Rock", .jeansrock), ("Leder Jacke", .lederjacke),
        ("Blusen Kleid", .blusenkleid), ("High Heels", .pumps), ("Chelsea Boots", .stiefeletten),
    ])
    func splitCompounds(name: String, kind: ClothingKind) {
        #expect(read(name).category == kind.category)
        #expect(read(name).traits.kind == kind)
    }

    @Test("Details anywhere in the name", arguments: [
        ("Pullover mit V-Ausschnitt", GarmentTraits(kind: .pullover, neckline: .v)),
        ("Schwarzer Rolli", GarmentTraits(kind: .pullover, neckline: .rollkragen)),
        ("Bluse langärmelig, Stehkragen", GarmentTraits(kind: .bluse, neckline: .stehkragen, sleeve: .langarm)),
        ("Kurzärmliges Hemd", GarmentTraits(kind: .hemd, sleeve: .kurzarm)),
        ("Shirt mit kurzen Ärmeln", GarmentTraits(kind: .tshirt, sleeve: .kurzarm)),
        ("3/4-Arm-Shirt", GarmentTraits(kind: .tshirt, sleeve: .dreiviertelarm)),
        ("Ärmelloses Top", GarmentTraits(kind: .top, sleeve: .aermellos)),
        ("Neckholder-Top", GarmentTraits(kind: .top, neckline: .neckholder)),
        ("Off-Shoulder-Bluse", GarmentTraits(kind: .bluse, neckline: .schulterfrei)),
        ("Trägerloses Top", GarmentTraits(kind: .top, neckline: .traegerlos)),
        ("Crop Top", GarmentTraits(kind: .top, length: .cropped)),
        ("Lange Strickjacke", GarmentTraits(kind: .strickjacke, length: .lang)),
        ("Midikleid", GarmentTraits(length: .midi)),
        ("Knielanger Bleistiftrock", GarmentTraits(kind: .bleistiftrock, length: .knielang)),
        ("Rock in A-Linie", GarmentTraits(kind: .alinie)),
        ("Traditionelles Kleid", GarmentTraits(kind: .traditionell)),
        ("Kurze Jeans", GarmentTraits(kind: .jeans, length: .kurz)),
        ("7/8-Hose", GarmentTraits(length: .siebenAchtel)),
    ])
    func details(name: String, traits: GarmentTraits) {
        #expect(read(name).category != nil)
        #expect(read(name).traits == traits)
    }

    @Test("What comes after \"mit\", \"für\" or \"zu\" only describes the piece", arguments: [
        ("Kleid mit Gürtel", ClothingCategory.kleid), ("Tuch zum Kleid", .accessoire), ("Schuhe für Rock und Bluse", .schuhe),
        ("Hose ohne Gürtel", .hose), ("T-Shirt von Rock im Park", .oberteil),
    ])
    func prepositions(name: String, category: ClothingCategory) {
        #expect(read(name).category == category)
    }

    @Test("\"ohne\" turns a detail round")
    func without() {
        #expect(read("Kleid ohne Träger").traits == GarmentTraits(neckline: .traegerlos))
        #expect(read("Top ohne Ärmel").traits == GarmentTraits(kind: .top, sleeve: .aermellos))
        #expect(read("Pullover ohne Rollkragen").traits == GarmentTraits(kind: .pullover))
    }

    /// It is worn over something, so "Ärmellos" would wrongly keep it out of the cold (V8).
    @Test("A Pullunder has no sleeve length, whatever the name says", arguments: [
        "Pullunder", "Grauer Strickpullunder", "Ärmelloser Pullunder", "Pullunder ohne Ärmel",
    ])
    func pullunder(name: String) {
        #expect(read(name).category == .oberteil)
        #expect(read(name).traits == GarmentTraits(kind: .pullover))
        #expect(!read(name).traits.isAiry)
    }

    @Test("Unclear names suggest nothing", arguments: [
        "", "Lieblingsteil", "Blau", "Rockkonzert", "Barock", "Rock am Ring T-Shirt", "Jeans Nike Pullover",
        "Socken", "Strumpfhose", "Badehose", "Hosenanzug", "Minimalistisch",
    ])
    func unclear(name: String) {
        #expect(read(name).category == nil)
        #expect(read(name).traits.isEmpty)
    }

    @Test("Several accessories: the category is clear, the kind is not")
    func sameCategory() {
        #expect(read("Schal und Mütze").category == .accessoire)
        #expect(read("Schal und Mütze").traits.kind == nil)
    }

    @Test("Without a known garment the details are kept for the category chosen in the form")
    func detailsWithoutCategory() {
        let reading = NameReading("Rollkragen, langarm")
        #expect(reading.category == nil)
        #expect(reading.traits.fitting(.oberteil) == GarmentTraits(neckline: .rollkragen, sleeve: .langarm))
    }

    @Test("Every kind is found by its own label", arguments: ClothingKind.allCases)
    func labels(kind: ClothingKind) {
        // "A-Linie" and "Traditionell" describe a garment, they don't name one.
        let name = switch kind {
        case .alinie: "Rock A-Linie"
        case .traditionell: "Kleid traditionell"
        default: kind.label
        }
        #expect(read(name).category == kind.category)
        #expect(read(name).traits.kind == kind)
    }

    @Test("The sample items are read as what they are")
    func samples() {
        for item in ClothingItem.makeSamples() {
            #expect(read(item.name).category == item.category, "\(item.name)")
        }
    }
}
