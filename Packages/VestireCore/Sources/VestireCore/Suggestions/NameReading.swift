import Foundation

/// Category and details read from the name of an item, e.g. "Rollkragenpullover" (K-03, #151).
///
/// In a German compound the last part decides: a Jeansjacke is a Jacke, and so is a "Jeans Jacke". What comes
/// after "mit", "für" or "zu" only describes the piece, so it counts for the details but not for the category.
/// Unclear names give nothing: no suggestion beats a wrong one (as in `CategorySuggester`).
public struct NameReading: Equatable, Sendable {
    public private(set) var category: ClothingCategory?
    /// Everything the name says, also details that the category doesn't have (see `GarmentTraits.fitting`).
    public private(set) var traits: GarmentTraits

    public init(_ name: String) {
        let words = Self.words(in: name)
        traits = GarmentTraits(neckline: Self.neckline(in: words), sleeve: Self.sleeve(in: words), length: Self.length(in: words))

        let head = Array(words.prefix { !Self.prepositions.contains($0) })
        let garments = head.indices.compactMap { index in Self.garment(at: index, in: head).map { (index: index, value: $0) } }
        guard let last = garments.last else { return }
        // The word right before belongs to it ("Jeans Jacke"). Anything else means there are several garments.
        let others = garments.dropLast().filter { $0.index < last.index - 1 }.map(\.value)
        guard others.allSatisfy({ $0.category == last.value.category }) else { return }
        category = last.value.category
        traits.kind = others.allSatisfy { $0.kind == last.value.kind } ? last.value.kind : nil

        // These two are not nouns: "Rock in A-Linie", "Traditionelles Kleid".
        if category == .rock, words.contains(where: { $0.contains("alinie") }) { traits.kind = .alinie }
        if category == .kleid, words.contains(where: { $0.contains("traditionell") }) { traits.kind = .traditionell }
    }

    // MARK: - Words

    /// Lower case, without accents, and compounds in one piece: "T-Shirt" → "tshirt".
    private static func words(in name: String) -> [String] {
        var text = folded(name)
        for (pattern, replacement) in phrases {
            text = text.replacingOccurrences(of: pattern, with: replacement, options: .regularExpression)
        }
        return text.split { !$0.isLetter && !$0.isNumber }.map(String.init)
    }

    private static func folded(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "de_DE"))
    }

    /// Applied in this order. "ohne Träger" is "trägerlos"; any other "ohne …" says nothing about the piece.
    private static let phrases = [
        ("[-‐‑–'’](?=\\S)", ""),
        ("7/8", "siebenachtel"), ("3/4", "dreiviertel"),
        ("\\bohne armel\\w*", "armellos"), ("\\bohne trager\\w*", "tragerlos"), ("\\bohne \\w+", ""),
        ("\\b(kurz|lang|dreiviertel)\\w* arm(el\\w*)?\\b", "$1arm"),
        ("\\b(v|u) (ausschnitt|neck)", "$1$2"), ("\\boff shoulder", "offshoulder"),
    ]

    private static let prepositions: Set = ["mit", "fur", "aus", "zu", "zum", "zur", "von", "vom"]

    // MARK: - Garments

    private struct Garment {
        /// `nil` for things without a category in Vestire, e.g. socks.
        var category: ClothingCategory?
        var kind: ClothingKind?
    }

    /// The garment that the word ends with. A word before it counts too, if that makes a longer one ("Leder Jacke").
    private static func garment(at index: Int, in words: [String]) -> Garment? {
        let single = ending(of: words[index])
        let double = index > 0 ? ending(of: words[index - 1] + words[index]) : nil
        return [single, double].compactMap { $0 }.max { $0.length < $1.length }?.garment
    }

    /// The longest known ending. What is in front of it has at least three letters: "Barock" is not a Rock.
    private static func ending(of word: String) -> (length: Int, garment: Garment)? {
        for start in 0..<word.count where start == 0 || start > 2 {
            let ending = String(word.dropFirst(start))
            if let garment = garments[ending] { return (ending.count, garment) }
        }
        return nil
    }

    private static let garments: [String: Garment] = {
        var result: [String: Garment] = [:]
        func add(_ words: String, _ garment: Garment) {
            for word in words.split(separator: ", ") { result[folded(String(word)).filter { $0 != "-" && $0 != " " }] = garment }
        }
        for kind in ClothingKind.allCases where kind != .alinie && kind != .traditionell {
            add(kind.label, Garment(category: kind.category, kind: kind))
        }
        for (kind, words) in kindWords { add(words, Garment(category: kind.category, kind: kind)) }
        for (category, words) in categoryWords { add(words, Garment(category: category)) }
        return result
    }()

    /// Other words for a kind, besides its label.
    private static let kindWords: [(ClothingKind, String)] = [
        (.tshirt, "Shirt, Longsleeve"),
        (.top, "Unterhemd, Bandeau"),
        (.poloshirt, "Polohemd"),
        (.pullover, "Pulli, Sweater, Sweatshirt, Rolli, Pullunder"),
        (.hoodie, "Hoody, Kapuzenpullover, Kapuzenpulli, Kapuzenshirt, Kapuzensweatshirt"),
        (.strickjacke, "Cardigan"),
        (.body, "Bodysuit"),
        (.jeans, "Jeanshose"),
        (.stoffhose, "Anzughose, Bundfaltenhose, Marlenehose"),
        (.chino, "Chinos, Chinohose"),
        (.leggings, "Legging, Leggins"),
        (.jogginghose, "Jogger, Joggpants, Sweatpants, Trainingshose"),
        (.shorts, "Hotpants, Bermuda, Bermudas"),
        (.faltenrock, "Plisseerock"),
        (.blusenkleid, "Hemdkleid"),
        (.strickkleid, "Pulloverkleid"),
        (.abendkleid, "Ballkleid, Abendrobe"),
        (.jumpsuit, "Overall, Einteiler, Playsuit"),
        (.traditionell, "Dirndl, Trachtenkleid, Sari, Kimono, Kaftan, Abaya, Hanbok, Qipao, Cheongsam, Lehenga, Ao Dai"),
        (.mantel, "Trenchcoat, Trench"),
        (.blazer, "Sakko, Jackett"),
        (.jeansjacke, "Denimjacke"),
        (.lederjacke, "Bikerjacke"),
        (.daunenjacke, "Pufferjacke"),
        (.sneaker, "Sneakers, Turnschuh, Turnschuhe, Sportschuhe, Laufschuhe, Chucks"),
        (.stiefel, "Boots, Overknees"),
        (.stiefeletten, "Stiefelette, Chelsea Boots, Ankle Boots"),
        (.halbschuhe, "Halbschuh, Loafer, Loafers, Slipper, Mokassins, Schnürschuhe"),
        (.ballerinas, "Ballerina"),
        (.pumps, "High Heels, Heels, Stilettos, Stöckelschuhe, Absatzschuhe"),
        (.sandalen, "Sandale, Sandalette, Sandaletten, Flip-Flops, Pantoletten"),
        (.schal, "Loop"),
        (.tuch, "Bandana"),
        (.muetze, "Beanie"),
        (.handschuhe, "Handschuh, Fäustlinge"),
        (.tasche, "Rucksack, Clutch, Shopper, Beutel"),
        (.schmuck, "Kette, Armband, Armreif, Ring, Ohrringe, Ohrstecker, Creolen, Brosche"),
        (.uhr, "Watch"),
        (.krawatte, "Schlips"),
    ]

    /// Garments whose kind stays open, and with `nil` those that have no category in Vestire.
    private static let categoryWords: [(ClothingCategory?, String)] = [
        (.oberteil, "Oberteil, Tunika, Korsage"),
        (.hose, "Hose, Culotte"),
        (.rock, "Rock"),
        (.kleid, "Kleid"),
        (.jacke, "Jacke, Parka, Anorak, Poncho, Cape, Windbreaker"),
        (.schuhe, "Schuh, Schuhe, Espadrilles, Clogs"),
        (.accessoire, "Accessoire, Kappe, Cap, Brille, Fliege, Stirnband, Haarband, Haarreif, Portemonnaie, Geldbeutel, Geldbörse, Hosenträger"),
        (nil, "Socke, Socken, Strumpf, Strümpfe, Strumpfhose, Unterhose, Badehose, Anzug, Bikini, Bademantel, Morgenmantel, Nachthemd, Pyjama"),
    ]

    // MARK: - Details

    private static func neckline(in words: [String]) -> Neckline? {
        let parts: [(String, Neckline)] = [
            ("tragerlos", .traegerlos), ("bandeau", .traegerlos), ("neckholder", .neckholder), ("nackentrager", .neckholder),
            ("schulterfrei", .schulterfrei), ("offshoulder", .schulterfrei), ("rollkragen", .rollkragen), ("rolli", .rollkragen),
            ("turtleneck", .rollkragen), ("stehkragen", .stehkragen), ("hemdkragen", .hemdkragen), ("vausschnitt", .v),
            ("vneck", .v), ("uausschnitt", .u), ("rundhals", .rundhals), ("crewneck", .rundhals), ("karree", .karree),
        ]
        return parts.first { part in words.contains { $0.contains(part.0) } }?.1
    }

    private static func sleeve(in words: [String]) -> SleeveLength? {
        // Worn over something with sleeves, so it isn't airy (`GarmentTraits.isAiry`).
        if words.contains(where: { $0.contains("pullunder") }) { return nil }
        let parts: [(String, SleeveLength)] = [
            ("armellos", .aermellos), ("sleeveless", .aermellos), ("kurzarm", .kurzarm), ("dreiviertelarm", .dreiviertelarm),
            ("langarm", .langarm), ("longsleeve", .langarm),
        ]
        if let found = parts.first(where: { part in words.contains { $0.contains(part.0) } }) { return found.1 }
        // "Trägertop", but not "trägerlos", "Nackenträger" or "Hosenträger".
        return words.contains { $0.hasPrefix("trager") && !$0.hasPrefix("tragerlos") || $0.contains("spaghettitrager") } ? .traeger : nil
    }

    private static func length(in words: [String]) -> GarmentLength? {
        let steps: [(GarmentLength, (String) -> Bool)] = [
            (.cropped, { $0.hasPrefix("crop") || $0.contains("bauchfrei") }),
            (.siebenAchtel, { $0.contains("siebenachtel") }),
            (.knielang, { $0.contains("knielang") }),
            (.mini, { starts($0, with: "mini") }), (.midi, { starts($0, with: "midi") }), (.maxi, { starts($0, with: "maxi") }),
            (.kurz, { ["kurz", "kurze", "kurzer", "kurzes"].contains($0) }),
            (.lang, { ["lang", "lange", "langer", "langes"].contains($0) }),
        ]
        return steps.first { words.contains(where: $0.1) }?.0
    }

    /// "Mini" alone or in front of a garment: "Minirock", but not "minimalistisch".
    private static func starts(_ word: String, with length: String) -> Bool {
        word == length || word.hasPrefix(length) && ending(of: String(word.dropFirst(length.count))) != nil
    }
}
