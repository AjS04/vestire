import Foundation

/// Maps classifier labels to a `ClothingCategory` via a lookup table.
///
/// The identifiers come from Vision's built-in taxonomy (`VNClassifyImageRequest`, 1303 labels
/// on iOS 26 / macOS 26; `ItemAnalysisServiceTests` checks every key against it). It has no label
/// for skirts, shirts, T-shirts, plain dresses, shorts or tank tops: `.rock` is only suggested for
/// "kilt", and tops only for hoodie / polo. Generic labels such as "clothing" or "textile" and
/// garments without a matching category (swimsuit, bathrobe, sock, apron, uniform) are deliberately
/// not mapped: no suggestion beats a wrong one. `CategoryLearning` fills the gaps from the user's
/// own corrections.
public enum CategorySuggester {
    /// Labels below this confidence are ignored.
    public static let minimumConfidence: Float = 0.3

    public static let table: [String: ClothingCategory] = [
        // Oberteil
        "hoodie": .oberteil,
        "polo": .oberteil,
        // Rock (a kilt is a pleated skirt; Vision has no other skirt label)
        "kilt": .rock,
        // Hose
        "jeans": .hose,
        // Kleid
        "gown": .kleid,
        "wedding_dress": .kleid,
        "sari": .kleid,
        "kimono": .kleid,
        // Jacke
        "jacket": .jacke,
        "poncho": .jacke,
        "suit": .jacke,
        "tuxedo": .jacke,
        "cloak": .jacke,
        "lab_coat": .jacke,
        // Schuhe
        "shoes": .schuhe,
        "footwear": .schuhe,
        "boot": .schuhe,
        "sneaker": .schuhe,
        "sandal": .schuhe,
        "high_heel": .schuhe,
        "loafer": .schuhe,
        "ski_boot": .schuhe,
        "moccasin": .schuhe,
        // Accessoire
        "hat": .accessoire,
        "beanie": .accessoire,
        "baseball_hat": .accessoire,
        "cowboy_hat": .accessoire,
        "sunhat": .accessoire,
        "scarf": .accessoire,
        "glove": .accessoire,
        "glove_other": .accessoire,
        "mitten": .accessoire,
        "necktie": .accessoire,
        "bowtie": .accessoire,
        "bag": .accessoire,
        "purse": .accessoire,
        "backpack": .accessoire,
        "briefcase": .accessoire,
        "wallet": .accessoire,
        "sunglasses": .accessoire,
        "eyeglasses": .accessoire,
        "tiara": .accessoire,
        "jewelry": .accessoire,
        "watch": .accessoire,
    ]

    /// The category of the most confident mapped label at or above `minimumConfidence`,
    /// or `nil` when no label is both known and confident enough.
    public static func suggest(from labels: [ClassificationLabel]) -> ClothingCategory? {
        labels
            .filter { $0.confidence >= minimumConfidence }
            .compactMap { label in table[label.identifier].map { (label.confidence, $0) } }
            .max { $0.0 < $1.0 }?
            .1
    }
}
