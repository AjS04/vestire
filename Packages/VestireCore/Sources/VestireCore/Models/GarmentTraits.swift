import Foundation

/// One of the four optional details of an item. Stored as its raw value, so never rename one.
public protocol GarmentDetail: Hashable, CaseIterable, RawRepresentable, Sendable where RawValue == String, AllCases == [Self] {
    /// German UI label.
    var label: String { get }
    func fits(_ category: ClothingCategory) -> Bool
}

extension GarmentDetail {
    /// What the form offers for a category, in its order.
    public static func options(for category: ClothingCategory) -> [Self] {
        allCases.filter { $0.fits(category) }
    }
}

/// "Art" (#151). Each one belongs to exactly one category.
public enum ClothingKind: String, GarmentDetail {
    case tshirt, top, bluse, hemd, poloshirt, pullover, hoodie, strickjacke, body
    case jeans, stoffhose, chino, leggings, jogginghose, shorts
    case faltenrock, bleistiftrock, alinie, wickelrock, jeansrock
    case sommerkleid, etuikleid, wickelkleid, blusenkleid, strickkleid, abendkleid, jumpsuit, traditionell
    case mantel, blazer, jeansjacke, lederjacke, daunenjacke, regenjacke, weste
    case sneaker, stiefel, stiefeletten, halbschuhe, ballerinas, pumps, sandalen
    case schal, tuch, muetze, hut, handschuhe, sonnenbrille, tasche, guertel, schmuck, uhr, krawatte

    public var category: ClothingCategory {
        switch self {
        case .tshirt, .top, .bluse, .hemd, .poloshirt, .pullover, .hoodie, .strickjacke, .body: .oberteil
        case .jeans, .stoffhose, .chino, .leggings, .jogginghose, .shorts: .hose
        case .faltenrock, .bleistiftrock, .alinie, .wickelrock, .jeansrock: .rock
        case .sommerkleid, .etuikleid, .wickelkleid, .blusenkleid, .strickkleid, .abendkleid, .jumpsuit, .traditionell: .kleid
        case .mantel, .blazer, .jeansjacke, .lederjacke, .daunenjacke, .regenjacke, .weste: .jacke
        case .sneaker, .stiefel, .stiefeletten, .halbschuhe, .ballerinas, .pumps, .sandalen: .schuhe
        case .schal, .tuch, .muetze, .hut, .handschuhe, .sonnenbrille, .tasche, .guertel, .schmuck, .uhr, .krawatte: .accessoire
        }
    }

    public func fits(_ category: ClothingCategory) -> Bool { self.category == category }

    public var label: String {
        switch self {
        case .tshirt: "T-Shirt"
        case .alinie: "A-Linie"
        case .muetze: "Mütze"
        case .guertel: "Gürtel"
        // The others are spelled like their raw value: "pullover" → "Pullover".
        default: rawValue.prefix(1).uppercased() + rawValue.dropFirst()
        }
    }
}

/// "Ausschnitt" (#151): tops and dresses.
public enum Neckline: String, GarmentDetail {
    case rundhals, v, u, karree, rollkragen, stehkragen, hemdkragen, neckholder, schulterfrei, traegerlos

    public func fits(_ category: ClothingCategory) -> Bool { category == .oberteil || category == .kleid }

    public var label: String {
        switch self {
        case .rundhals: "Rundhals"
        case .v: "V-Ausschnitt"
        case .u: "U-Ausschnitt"
        case .karree: "Karree"
        case .rollkragen: "Rollkragen"
        case .stehkragen: "Stehkragen"
        case .hemdkragen: "Hemdkragen"
        case .neckholder: "Neckholder"
        case .schulterfrei: "Schulterfrei"
        case .traegerlos: "Trägerlos"
        }
    }
}

/// "Ärmel" (#151): tops and dresses.
public enum SleeveLength: String, GarmentDetail {
    case aermellos, traeger, kurzarm, dreiviertelarm, langarm

    public func fits(_ category: ClothingCategory) -> Bool { category == .oberteil || category == .kleid }

    public var label: String {
        switch self {
        case .aermellos: "Ärmellos"
        case .traeger: "Träger"
        case .kurzarm: "Kurzarm"
        case .dreiviertelarm: "Dreiviertelarm"
        case .langarm: "Langarm"
        }
    }
}

/// "Länge" (#151): every category has its own steps, `lang` exists for tops and trousers.
public enum GarmentLength: String, GarmentDetail {
    case cropped, normal, kurz, siebenAchtel = "siebenachtel", lang, mini, knielang, midi, maxi

    public func fits(_ category: ClothingCategory) -> Bool {
        switch category {
        case .oberteil: [.cropped, .normal, .lang].contains(self)
        case .hose: [.kurz, .siebenAchtel, .lang].contains(self)
        case .rock, .kleid: [.mini, .knielang, .midi, .maxi].contains(self)
        case .jacke, .schuhe, .accessoire: false
        }
    }

    public var label: String {
        switch self {
        case .cropped: "Cropped"
        case .normal: "Normal"
        case .kurz: "Kurz"
        case .siebenAchtel: "7/8"
        case .lang: "Lang"
        case .mini: "Mini"
        case .knielang: "Knielang"
        case .midi: "Midi"
        case .maxi: "Maxi"
        }
    }

    /// In a list without the heading "Länge", "Normal" and "7/8" would not say what they mean.
    var labelInSummary: String {
        switch self {
        case .normal: "Normale Länge"
        case .siebenAchtel: "7/8-Länge"
        default: label
        }
    }
}

/// The optional details of an item: Art, Ausschnitt, Ärmel and Länge (K-03, #151). `nil` = not given.
public struct GarmentTraits: Hashable, Sendable {
    public var kind: ClothingKind?
    public var neckline: Neckline?
    public var sleeve: SleeveLength?
    public var length: GarmentLength?

    public init(kind: ClothingKind? = nil, neckline: Neckline? = nil, sleeve: SleeveLength? = nil, length: GarmentLength? = nil) {
        self.kind = kind
        self.neckline = neckline
        self.sleeve = sleeve
        self.length = length
    }

    public var isEmpty: Bool { self == GarmentTraits() }

    /// Without the details that this category doesn't have; without a category there are none.
    public func fitting(_ category: ClothingCategory?) -> GarmentTraits {
        guard let category else { return GarmentTraits() }
        func fitting<Detail: GarmentDetail>(_ detail: Detail?) -> Detail? { detail.flatMap { $0.fits(category) ? $0 : nil } }
        return GarmentTraits(kind: fitting(kind), neckline: fitting(neckline), sleeve: fitting(sleeve), length: fitting(length))
    }

    /// What is given, in the order of the form.
    var labels: [String] {
        [kind?.label, neckline?.label, sleeve?.label, length?.labelInSummary].compactMap { $0 }
    }

    /// "Rollkragen · Langarm" for the form and Kleidungsdetail; `nil` without details.
    public var summary: String? { isEmpty ? nil : labels.joined(separator: " · ") }

    /// Bare arms, shoulders or legs: too cold below 12 °C.
    var isAiry: Bool {
        if kind == .shorts { return true }
        switch sleeve {
        case .aermellos, .traeger: return true
        case .kurzarm, .dreiviertelarm, .langarm, nil: break
        }
        switch neckline {
        case .neckholder, .schulterfrei, .traegerlos: return true
        case .rundhals, .v, .u, .karree, .rollkragen, .stehkragen, .hemdkragen, nil: break
        }
        switch length {
        case .cropped, .kurz, .mini: return true
        case .normal, .siebenAchtel, .lang, .knielang, .midi, .maxi, nil: return false
        }
    }

    /// Too warm for hot weather.
    var isWarm: Bool { neckline == .rollkragen }
}
