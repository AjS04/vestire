import Foundation

/// Maps classifier labels to a `ClothingCategory` via a lookup table.
///
/// The identifiers come from Vision's built-in taxonomy (`VNClassifyImageRequest`).
/// It has no label for skirts, shirts or plain dresses, so `.rock` is never suggested
/// and tops are only recognised as hoodie / polo. Generic labels such as "clothing"
/// or "textile" are deliberately not mapped: no suggestion beats a wrong one.
public enum CategorySuggester {
    /// Labels below this confidence are ignored.
    public static let minimumConfidence: Float = 0.3

    public static let table: [String: ClothingCategory] = [
        // Oberteil
        "hoodie": .oberteil,
        "polo": .oberteil,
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
        // Schuhe
        "shoes": .schuhe,
        "footwear": .schuhe,
        "boot": .schuhe,
        "sneaker": .schuhe,
        "sandal": .schuhe,
        "high_heel": .schuhe,
        "loafer": .schuhe,
        "ski_boot": .schuhe,
        // Accessoire
        "hat": .accessoire,
        "beanie": .accessoire,
        "baseball_hat": .accessoire,
        "cowboy_hat": .accessoire,
        "sunhat": .accessoire,
        "scarf": .accessoire,
        "glove": .accessoire,
        "mitten": .accessoire,
        "necktie": .accessoire,
        "bowtie": .accessoire,
        "bag": .accessoire,
        "purse": .accessoire,
        "backpack": .accessoire,
        "wallet": .accessoire,
        "sunglasses": .accessoire,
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
