import Foundation
import Testing
@testable import VestireCore

/// The four optional details of an item: Art, Ausschnitt, Ärmel, Länge (#151).
@Suite("GarmentTraits (K-03)")
struct GarmentTraitsTests {
    @Test("Every category offers its own kinds", arguments: [
        (ClothingCategory.oberteil, ["T-Shirt", "Top", "Bluse", "Hemd", "Poloshirt", "Pullover", "Hoodie", "Strickjacke", "Body"]),
        (.hose, ["Jeans", "Stoffhose", "Chino", "Leggings", "Jogginghose", "Shorts"]),
        (.rock, ["Faltenrock", "Bleistiftrock", "A-Linie", "Wickelrock", "Jeansrock"]),
        (.kleid, ["Sommerkleid", "Etuikleid", "Wickelkleid", "Blusenkleid", "Strickkleid", "Abendkleid", "Jumpsuit", "Traditionell"]),
        (.jacke, ["Mantel", "Blazer", "Jeansjacke", "Lederjacke", "Daunenjacke", "Regenjacke", "Weste"]),
        (.schuhe, ["Sneaker", "Stiefel", "Stiefeletten", "Halbschuhe", "Ballerinas", "Pumps", "Sandalen"]),
        (.accessoire, [
            "Schal", "Tuch", "Mütze", "Hut", "Handschuhe", "Sonnenbrille", "Tasche", "Gürtel", "Schmuck", "Uhr", "Krawatte",
        ]),
    ])
    func kinds(category: ClothingCategory, labels: [String]) {
        #expect(ClothingKind.options(for: category).map(\.label) == labels)
    }

    @Test("Ausschnitt and Ärmel only for tops and dresses", arguments: ClothingCategory.allCases)
    func necklineAndSleeve(category: ClothingCategory) {
        let hasThem = category == .oberteil || category == .kleid
        #expect(Neckline.options(for: category).map(\.label) == (hasThem ? [
            "Rundhals", "V-Ausschnitt", "U-Ausschnitt", "Karree", "Rollkragen", "Stehkragen", "Hemdkragen", "Neckholder",
            "Schulterfrei", "Trägerlos",
        ] : []))
        #expect(SleeveLength.options(for: category).map(\.label)
            == (hasThem ? ["Ärmellos", "Träger", "Kurzarm", "Dreiviertelarm", "Langarm"] : []))
    }

    @Test("Every category has its own lengths, or none", arguments: [
        (ClothingCategory.oberteil, ["Cropped", "Normal", "Lang"]),
        (.hose, ["Kurz", "7/8", "Lang"]),
        (.rock, ["Mini", "Knielang", "Midi", "Maxi"]),
        (.kleid, ["Mini", "Knielang", "Midi", "Maxi"]),
        (.jacke, []), (.schuhe, []), (.accessoire, []),
    ] as [(ClothingCategory, [String])])
    func lengths(category: ClothingCategory, labels: [String]) {
        #expect(GarmentLength.options(for: category).map(\.label) == labels)
    }

    @Test("Another category drops only the details it doesn't have")
    func fitting() {
        let traits = GarmentTraits(kind: .pullover, neckline: .rollkragen, sleeve: .langarm, length: .cropped)
        #expect(traits.fitting(.oberteil) == traits)
        #expect(traits.fitting(.kleid) == GarmentTraits(neckline: .rollkragen, sleeve: .langarm))
        #expect(traits.fitting(.jacke).isEmpty)
        #expect(traits.fitting(nil).isEmpty)
        // "Lang" exists for tops and trousers.
        #expect(GarmentTraits(length: .lang).fitting(.hose) == GarmentTraits(length: .lang))
        #expect(GarmentTraits(length: .lang).fitting(.rock).isEmpty)
    }

    @Test("The summary names what is given, in the order of the form")
    func summary() {
        #expect(GarmentTraits().summary == nil)
        #expect(GarmentTraits(neckline: .rollkragen, sleeve: .langarm).summary == "Rollkragen · Langarm")
        #expect(GarmentTraits(kind: .pullover, neckline: .rollkragen, sleeve: .langarm, length: .cropped).summary
            == "Pullover · Rollkragen · Langarm · Cropped")
        // Alone, "Normal" and "7/8" would not say what they mean.
        #expect(GarmentTraits(kind: .tshirt, length: .normal).summary == "T-Shirt · Normale Länge")
        #expect(GarmentTraits(length: .siebenAchtel).summary == "7/8-Länge")
    }

    @Test("Stored as raw values; unknown ones and ones that don't fit the category read as nil")
    func storage() {
        let item = ClothingItem(
            name: "Pullover", category: .oberteil, colorHex: "#1F2A44",
            traits: GarmentTraits(kind: .pullover, neckline: .rollkragen, sleeve: .langarm, length: .normal)
        )
        #expect([item.kindRaw, item.necklineRaw, item.sleeveRaw, item.lengthRaw] == ["pullover", "rollkragen", "langarm", "normal"])
        #expect(item.engineItem.traits == item.traits)

        item.kindRaw = "poncho-2030"
        item.necklineRaw = ""
        #expect(item.traits == GarmentTraits(sleeve: .langarm, length: .normal))
        item.categoryRaw = "schuhe"
        #expect(item.traits.isEmpty)

        let plain = ClothingItem(name: "Hemd", category: .oberteil, colorHex: "#F5F2EA")
        #expect(plain.traits.isEmpty)
        #expect([plain.kindRaw, plain.necklineRaw, plain.sleeveRaw, plain.lengthRaw] == [nil, nil, nil, nil])
    }

    /// The raw values are in people's wardrobes. If this test fails, a value was renamed: old items would lose it.
    @Test("Raw values never change")
    func rawValues() {
        #expect(ClothingKind.allCases.map(\.rawValue) == [
            "tshirt", "top", "bluse", "hemd", "poloshirt", "pullover", "hoodie", "strickjacke", "body",
            "jeans", "stoffhose", "chino", "leggings", "jogginghose", "shorts",
            "faltenrock", "bleistiftrock", "alinie", "wickelrock", "jeansrock",
            "sommerkleid", "etuikleid", "wickelkleid", "blusenkleid", "strickkleid", "abendkleid", "jumpsuit", "traditionell",
            "mantel", "blazer", "jeansjacke", "lederjacke", "daunenjacke", "regenjacke", "weste",
            "sneaker", "stiefel", "stiefeletten", "halbschuhe", "ballerinas", "pumps", "sandalen",
            "schal", "tuch", "muetze", "hut", "handschuhe", "sonnenbrille", "tasche", "guertel", "schmuck", "uhr", "krawatte",
        ])
        #expect(Neckline.allCases.map(\.rawValue) == [
            "rundhals", "v", "u", "karree", "rollkragen", "stehkragen", "hemdkragen", "neckholder", "schulterfrei", "traegerlos",
        ])
        #expect(SleeveLength.allCases.map(\.rawValue) == ["aermellos", "traeger", "kurzarm", "dreiviertelarm", "langarm"])
        #expect(GarmentLength.allCases.map(\.rawValue) == [
            "cropped", "normal", "kurz", "siebenachtel", "lang", "mini", "knielang", "midi", "maxi",
        ])
    }
}
