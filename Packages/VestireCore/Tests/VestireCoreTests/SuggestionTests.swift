import Testing
@testable import VestireCore

private func label(_ id: String, _ confidence: Float = 0.8) -> ClassificationLabel {
    ClassificationLabel(id, confidence: confidence)
}

@Suite("CategorySuggester")
struct CategorySuggesterTests {
    @Test("Known labels map to every category Vision can recognise", arguments: [
        ("hoodie", ClothingCategory.oberteil), ("polo", .oberteil),
        ("kilt", .rock),
        ("jeans", .hose),
        ("gown", .kleid), ("wedding_dress", .kleid), ("sari", .kleid),
        ("jacket", .jacke), ("poncho", .jacke), ("suit", .jacke), ("cloak", .jacke), ("lab_coat", .jacke),
        ("shoes", .schuhe), ("sneaker", .schuhe), ("boot", .schuhe), ("sandal", .schuhe), ("high_heel", .schuhe),
        ("moccasin", .schuhe),
        ("hat", .accessoire), ("scarf", .accessoire), ("bag", .accessoire), ("sunglasses", .accessoire),
        ("eyeglasses", .accessoire), ("tiara", .accessoire), ("briefcase", .accessoire), ("glove_other", .accessoire),
    ])
    func mapsLabel(identifier: String, expected: ClothingCategory) {
        #expect(CategorySuggester.suggest(from: [label("clothing", 0.95), label(identifier)]) == expected)
    }

    @Test("Every category has at least one label; Rock only \"kilt\"")
    func coverage() {
        let covered = Set(CategorySuggester.table.values)
        #expect(covered == Set(ClothingCategory.allCases))
        #expect(CategorySuggester.table.filter { $0.value == .rock }.keys.sorted() == ["kilt"])
    }

    @Test("Garments without a matching category stay unmapped", arguments: ["swimsuit", "bathrobe", "sock", "apron", "military_uniform", "costume"])
    func unmapped(identifier: String) {
        #expect(CategorySuggester.suggest(from: [label(identifier)]) == nil)
    }

    @Test("Junk and generic labels give no suggestion")
    func junk() {
        let labels = [label("clothing", 0.99), label("textile", 0.9), label("adult", 0.7), label("furniture", 0.5)]
        #expect(CategorySuggester.suggest(from: labels) == nil)
        #expect(CategorySuggester.suggest(from: []) == nil)
    }

    @Test("Labels below 0.3 confidence are ignored")
    func lowConfidence() {
        #expect(CategorySuggester.suggest(from: [label("jeans", 0.29)]) == nil)
        #expect(CategorySuggester.suggest(from: [label("jeans", 0.3)]) == .hose)
    }

    @Test("The most confident known label wins")
    func mostConfident() {
        let labels = [label("jacket", 0.4), label("jeans", 0.7), label("sneaker", 0.5)]
        #expect(CategorySuggester.suggest(from: labels) == .hose)
    }
}

@Suite("SeasonSuggester")
struct SeasonSuggesterTests {
    @Test("Jackets, coats and boots → Herbst + Winter")
    func cold() {
        #expect(SeasonSuggester.suggest(category: .jacke, labels: []) == [.herbst, .winter])
        #expect(SeasonSuggester.suggest(category: .schuhe, labels: [label("boot")]) == [.herbst, .winter])
        #expect(SeasonSuggester.suggest(category: .accessoire, labels: [label("scarf")]) == [.herbst, .winter])
    }

    @Test("Sandals and swimwear → Frühling + Sommer")
    func warm() {
        #expect(SeasonSuggester.suggest(category: .schuhe, labels: [label("sandal")]) == [.fruehling, .sommer])
        #expect(SeasonSuggester.suggest(category: nil, labels: [label("swimsuit")]) == [.fruehling, .sommer])
    }

    @Test("Anything else → all seasons")
    func neutral() {
        #expect(SeasonSuggester.suggest(category: .hose, labels: [label("jeans")]) == Set(Season.allCases))
        #expect(SeasonSuggester.suggest(category: nil, labels: []) == Set(Season.allCases))
        #expect(SeasonSuggester.suggest(category: .oberteil, labels: [label("boot", 0.1)]) == Set(Season.allCases))
    }

    @Test("Warm and cold labels together: the more confident wins")
    func conflict() {
        #expect(SeasonSuggester.suggest(category: .schuhe, labels: [label("sandal", 0.9), label("boot", 0.4)]) == [.fruehling, .sommer])
        #expect(SeasonSuggester.suggest(category: .schuhe, labels: [label("sandal", 0.4), label("boot", 0.9)]) == [.herbst, .winter])
    }
}

@Suite("NameSuggester")
struct NameSuggesterTests {
    @Test("Adjective ending follows the category's gender", arguments: [
        (ClothingCategory.oberteil, "Blaues Oberteil"),
        (.hose, "Blaue Hose"),
        (.rock, "Blauer Rock"),
        (.kleid, "Blaues Kleid"),
        (.jacke, "Blaue Jacke"),
        (.schuhe, "Blaue Schuhe"),
        (.accessoire, "Blaues Accessoire"),
    ])
    func everyCategory(category: ClothingCategory, expected: String) {
        #expect(NameSuggester.suggest(color: .blau, category: category) == expected)
    }

    @Test("Other colours inflect the same way")
    func colours() {
        #expect(NameSuggester.suggest(color: .weiss, category: .rock) == "Weißer Rock")
        #expect(NameSuggester.suggest(color: .gruen, category: .jacke) == "Grüne Jacke")
        #expect(NameSuggester.suggest(color: .schwarz, category: .schuhe) == "Schwarze Schuhe")
    }

    @Test("Beige, Orange, Rosa and Lila stay uninflected")
    func invariable() {
        #expect(NameSuggester.suggest(color: .rosa, category: .kleid) == "Rosa Kleid")
        #expect(NameSuggester.suggest(color: .lila, category: .rock) == "Lila Rock")
        #expect(NameSuggester.suggest(color: .beige, category: .hose) == "Beige Hose")
        #expect(NameSuggester.suggest(color: .orange, category: .schuhe) == "Orange Schuhe")
    }

    @Test("Without a category the noun is \"Teil\"")
    func noCategory() {
        #expect(NameSuggester.suggest(color: .rot, category: nil) == "Rotes Teil")
    }
}

@Suite("DominantColor")
struct DominantColorTests {
    typealias Pixel = (r: UInt8, g: UInt8, b: UInt8, a: UInt8)

    /// `size × size` image; `pixel(x, y)` decides each pixel.
    private func image(size: Int = 64, _ pixel: (Int, Int) -> Pixel) -> [UInt8] {
        var bytes: [UInt8] = []
        bytes.reserveCapacity(size * size * 4)
        for y in 0..<size {
            for x in 0..<size {
                let p = pixel(x, y)
                bytes += [p.r, p.g, p.b, p.a]
            }
        }
        return bytes
    }

    private let navy: Pixel = (0x2F, 0x4F, 0x86, 255)
    private let red: Pixel = (0xB8, 0x35, 0x2B, 255)
    private let grey: Pixel = (0xC8, 0xC8, 0xC8, 255)
    private let clear: Pixel = (0, 0, 0, 0)

    @Test("Single colour image returns that colour")
    func single() {
        let result = DominantColor.find(rgba: image { _, _ in navy }, width: 64, height: 64, ignoresBorder: false)
        #expect(result?.hex == "#2F4F86")
    }

    @Test("Two-colour split returns the larger part")
    func split() {
        // 70 % navy (left), 30 % red (right)
        let bytes = image { x, _ in x < 45 ? navy : red }
        let result = DominantColor.find(rgba: bytes, width: 64, height: 64, ignoresBorder: false)
        #expect(result?.hex == "#2F4F86")
        #expect(result.map(ColorFamily.init) == .blau)
    }

    @Test("Transparent background of a cut-out is ignored")
    func transparent() {
        // Small red garment (≈ 14 %) on a transparent background
        let bytes = image { x, y in (24..<48).contains(x) && (20..<30).contains(y) ? red : clear }
        let result = DominantColor.find(rgba: bytes, width: 64, height: 64, ignoresBorder: false)
        #expect(result?.hex == "#B8352B")
    }

    @Test("Semi-transparent edge pixels (alpha < 128) are ignored")
    func semiTransparent() {
        let bytes = image { x, _ in x < 16 ? red : (0x2F, 0x4F, 0x86, 127) }
        #expect(DominantColor.find(rgba: bytes, width: 64, height: 64, ignoresBorder: false)?.hex == "#B8352B")
    }

    @Test("Photos without cut-out ignore the outer 15 % border")
    func border() {
        // Grey background covers more than half the image, the garment sits in the centre.
        let bytes = image { x, y in (14..<50).contains(x) && (14..<50).contains(y) ? navy : grey }
        let withBorder = DominantColor.find(rgba: bytes, width: 64, height: 64, ignoresBorder: false)
        let withoutBorder = DominantColor.find(rgba: bytes, width: 64, height: 64, ignoresBorder: true)
        #expect(withBorder?.hex == "#C8C8C8")
        #expect(withoutBorder?.hex == "#2F4F86")
    }

    @Test("Fully transparent or invalid input gives nil")
    func empty() {
        #expect(DominantColor.find(rgba: image { _, _ in clear }, width: 64, height: 64, ignoresBorder: false) == nil)
        #expect(DominantColor.find(rgba: [1, 2, 3], width: 64, height: 64, ignoresBorder: false) == nil)
    }

    @Test("Result is deterministic")
    func deterministic() {
        let bytes = image { x, y in
            let v = UInt8((x * 7 + y * 13) % 256)
            return (v, UInt8(255 - Int(v)), UInt8((Int(v) * 3) % 256), 255)
        }
        let first = DominantColor.find(rgba: bytes, width: 64, height: 64, ignoresBorder: false)
        for _ in 0..<5 {
            #expect(DominantColor.find(rgba: bytes, width: 64, height: 64, ignoresBorder: false) == first)
        }
    }
}

@Suite("ItemSuggestion")
struct ItemSuggestionTests {
    private let blueSquare: [UInt8] = Array(repeating: [0x2F, 0x4F, 0x86, 255], count: 16 * 16).flatMap { $0 }

    @Test("Labels and pixels give category, colour, seasons and name")
    func full() {
        let suggestion = ItemSuggestion.make(
            labels: [ClassificationLabel("jacket", confidence: 0.8)],
            rgba: blueSquare, width: 16, height: 16, isCutout: true
        )
        #expect(suggestion.category == .jacke)
        #expect(suggestion.colorHex == "#2F4F86")
        #expect(suggestion.seasons == [.herbst, .winter])
        #expect(suggestion.name == "Blaue Jacke")
    }

    @Test("\"Art\" only from labels that clearly name one (#151)", arguments: [
        ("scarf", ClothingKind.schal), ("jeans", .jeans), ("sneaker", .sneaker), ("sunglasses", .sonnenbrille), ("hoodie", .hoodie),
        ("hat", nil), ("jacket", nil), ("shoes", nil), ("suit", nil), ("textile", nil),
    ] as [(String, ClothingKind?)])
    func kind(label: String, kind: ClothingKind?) {
        func suggest(_ labels: [ClassificationLabel]) -> ClothingKind? {
            ItemSuggestion.make(labels: labels, rgba: nil, width: 0, height: 0, isCutout: true).kind
        }
        #expect(suggest([ClassificationLabel(label, confidence: 0.8)]) == kind)
        #expect(suggest([ClassificationLabel(label, confidence: 0.2)]) == nil)
        // The most confident label that names a kind.
        #expect(suggest([ClassificationLabel("boot", confidence: 0.4), ClassificationLabel(label, confidence: 0.8)]) == kind ?? .stiefel)
    }

    @Test("Every kind from a label belongs to the category of the same label")
    func kindFitsCategory() {
        for (label, kind) in KindSuggester.table { #expect(CategorySuggester.table[label] == kind.category, "\(label)") }
    }

    @Test("Vision failed: colour only, no category or season guess")
    func noLabels() {
        let suggestion = ItemSuggestion.make(labels: nil, rgba: blueSquare, width: 16, height: 16, isCutout: false)
        #expect(suggestion.category == nil)
        #expect(suggestion.seasons == nil)
        #expect(suggestion.name == "Blaues Teil")
    }

    @Test("Nothing available: empty suggestion")
    func nothing() {
        let suggestion = ItemSuggestion.make(labels: nil, rgba: nil, width: 0, height: 0, isCutout: true)
        #expect(suggestion == ItemSuggestion())
        #expect(suggestion.name == nil)
    }
}
