import Foundation
import Testing
import VestireCore
@testable import VestireServices

@Suite("CategoryLearningStore (K-03)")
struct CategoryLearningStoreTests {
    @Test("Corrections survive a restart, and an empty learning removes the key")
    func roundTrip() throws {
        let suite = "CategoryLearningStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { UserDefaults.standard.removePersistentDomain(forName: suite) }
        let labels = [ClassificationLabel("clothing", confidence: 0.9)]

        var learning = CategoryLearning()
        learning.record(chosen: .rock, suggested: nil, labels: labels)
        learning.record(chosen: .rock, suggested: nil, labels: labels)
        CategoryLearningStore(defaults: defaults).learning = learning
        #expect(CategoryLearningStore(defaults: defaults).learning.suggest(from: labels) == .rock)

        CategoryLearningStore(defaults: defaults).learning = CategoryLearning()
        #expect(defaults.object(forKey: CategoryLearningStore.learningKey) == nil)
    }

    @Test("The key is deleted by Alle App-Daten löschen")
    func registered() {
        #expect(AppDefaults.allKeys.contains(CategoryLearningStore.learningKey))
    }
}
