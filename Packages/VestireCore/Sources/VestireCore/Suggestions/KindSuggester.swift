import Foundation

/// Art of an item from Vision's labels (#151), only where the label clearly names one.
/// Not mapped on purpose: "hat" (also caps and beanies), "jacket", "suit", "bowtie", "eyeglasses", "wallet".
public enum KindSuggester {
    public static let table: [String: ClothingKind] = [
        "hoodie": .hoodie,
        "polo": .poloshirt,
        "jeans": .jeans,
        "gown": .abendkleid,
        "sari": .traditionell,
        "kimono": .traditionell,
        "boot": .stiefel,
        "sneaker": .sneaker,
        "sandal": .sandalen,
        "high_heel": .pumps,
        "loafer": .halbschuhe,
        "moccasin": .halbschuhe,
        "beanie": .muetze,
        "cowboy_hat": .hut,
        "sunhat": .hut,
        "scarf": .schal,
        "glove": .handschuhe,
        "glove_other": .handschuhe,
        "mitten": .handschuhe,
        "necktie": .krawatte,
        "bag": .tasche,
        "purse": .tasche,
        "backpack": .tasche,
        "briefcase": .tasche,
        "sunglasses": .sonnenbrille,
        "tiara": .schmuck,
        "jewelry": .schmuck,
        "watch": .uhr,
    ]

    /// The kind of the most confident label that names one, or `nil`. Labels below
    /// `CategorySuggester.minimumConfidence` don't count.
    public static func suggest(from labels: [ClassificationLabel]) -> ClothingKind? {
        labels
            .filter { $0.confidence >= CategorySuggester.minimumConfidence }
            .compactMap { label in table[label.identifier].map { (label.confidence, $0) } }
            .max { $0.0 < $1.0 }?
            .1
    }
}
