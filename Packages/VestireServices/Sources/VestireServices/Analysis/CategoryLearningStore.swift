import Foundation
import VestireCore

/// Keeps `CategoryLearning` in `UserDefaults` (K-03). Only Vision label names and category names
/// are stored, no photos; "Alle App-Daten löschen" removes the key (`AppDefaults.allKeys`).
public struct CategoryLearningStore: @unchecked Sendable {
    // UserDefaults is thread-safe; it is just not annotated as Sendable.
    private let defaults: UserDefaults

    static let learningKey = "category.learning"
    static let keys = [learningKey]

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var learning: CategoryLearning {
        get {
            guard let data = defaults.data(forKey: Self.learningKey) else { return CategoryLearning() }
            return (try? JSONDecoder().decode(CategoryLearning.self, from: data)) ?? CategoryLearning()
        }
        nonmutating set {
            if newValue.isEmpty {
                defaults.removeObject(forKey: Self.learningKey)
            } else if let data = try? JSONEncoder().encode(newValue) {
                defaults.set(data, forKey: Self.learningKey)
            }
        }
    }
}
