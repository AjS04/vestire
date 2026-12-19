import Foundation

/// Categories the user chose instead of the suggestion (K-03), so the next photo with the same
/// Vision label gets the user's category.
///
/// Corrections are counted per label: the most confident label of a photo at or above
/// `CategorySuggester.minimumConfidence`. A learned category is only suggested once it was chosen
/// `requiredCorrections` times for that label and in at least two of three corrections for it, so
/// one mistake does not stick and conflicting corrections cancel out. That also matters for generic
/// top labels such as "clothing": they only get a category when the user keeps choosing the same one.
public struct CategoryLearning: Codable, Equatable, Sendable {
    public static let requiredCorrections = 2

    /// Label identifier → category raw value → number of corrections.
    public private(set) var counts: [String: [String: Int]]

    public init(counts: [String: [String: Int]] = [:]) {
        self.counts = counts
    }

    public var isEmpty: Bool { counts.isEmpty }

    /// The label corrections are stored under, or `nil` when no label is confident enough.
    public static func key(for labels: [ClassificationLabel]) -> String? {
        labels
            .filter { $0.confidence >= CategorySuggester.minimumConfidence }
            .max { $0.confidence < $1.confidence }?
            .identifier
    }

    /// The learned category for these labels, or `nil` when there is none (yet).
    public func category(for labels: [ClassificationLabel]) -> ClothingCategory? {
        guard let key = Self.key(for: labels), let byCategory = counts[key] else { return nil }
        guard let best = byCategory.max(by: { $0.value < $1.value }),
              best.value >= Self.requiredCorrections else { return nil }
        // Conflicting corrections (e.g. Rock twice, Kleid twice) suggest nothing.
        let total = byCategory.values.reduce(0, +)
        guard best.value * 3 >= total * 2 else { return nil }
        return ClothingCategory(rawValue: best.key)
    }

    /// The suggestion for these labels: a learned category first, otherwise the lookup table.
    public func suggest(from labels: [ClassificationLabel]) -> ClothingCategory? {
        category(for: labels) ?? CategorySuggester.suggest(from: labels)
    }

    /// Counts `chosen` for the photo's labels when it differs from what was suggested.
    /// - Returns: `true` when a correction was counted.
    @discardableResult
    public mutating func record(chosen: ClothingCategory, suggested: ClothingCategory?, labels: [ClassificationLabel]) -> Bool {
        guard chosen != suggested, let key = Self.key(for: labels) else { return false }
        counts[key, default: [:]][chosen.rawValue, default: 0] += 1
        return true
    }

    /// Takes back one counted correction ("Rückgängig" right after saving).
    public mutating func forget(chosen: ClothingCategory, labels: [ClassificationLabel]) {
        guard let key = Self.key(for: labels), let count = counts[key]?[chosen.rawValue] else { return }
        if count > 1 {
            counts[key]?[chosen.rawValue] = count - 1
        } else {
            counts[key]?[chosen.rawValue] = nil
            if counts[key]?.isEmpty == true { counts[key] = nil }
        }
    }
}
