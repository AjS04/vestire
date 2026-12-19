import Testing
@testable import VestireCore

private func label(_ id: String, _ confidence: Float = 0.8) -> ClassificationLabel {
    ClassificationLabel(id, confidence: confidence)
}

@Suite("CategoryLearning (K-03)")
struct CategoryLearningTests {
    private let skirt = [label("clothing", 0.9), label("textile", 0.5)]

    @Test("One correction is not enough, the second one makes the category the suggestion")
    func threshold() {
        var learning = CategoryLearning()
        let counted = learning.record(chosen: .rock, suggested: nil, labels: skirt)
        #expect(counted)
        #expect(learning.suggest(from: skirt) == nil)
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        #expect(learning.suggest(from: skirt) == .rock)
    }

    @Test("A learned category wins over the lookup table")
    func beatsTable() {
        var learning = CategoryLearning()
        let poncho = [label("poncho")]
        #expect(learning.suggest(from: poncho) == .jacke)
        learning.record(chosen: .oberteil, suggested: .jacke, labels: poncho)
        #expect(learning.suggest(from: poncho) == .jacke)
        learning.record(chosen: .oberteil, suggested: .jacke, labels: poncho)
        #expect(learning.suggest(from: poncho) == .oberteil)
    }

    @Test("Keeping the suggestion is not a correction")
    func keptSuggestion() {
        var learning = CategoryLearning()
        let counted = learning.record(chosen: .hose, suggested: .hose, labels: [label("jeans")])
        #expect(!counted)
        #expect(learning.isEmpty)
    }

    @Test("Conflicting corrections suggest nothing until one category has two of three")
    func conflicts() {
        var learning = CategoryLearning()
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        learning.record(chosen: .kleid, suggested: nil, labels: skirt)
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        learning.record(chosen: .kleid, suggested: nil, labels: skirt)
        #expect(learning.suggest(from: skirt) == nil)
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        #expect(learning.suggest(from: skirt) == nil, "3 of 5 is less than two thirds")
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        #expect(learning.suggest(from: skirt) == .rock, "4 of 6")
    }

    @Test("Corrections are kept per most confident label")
    func perLabel() {
        var learning = CategoryLearning()
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        #expect(learning.suggest(from: [label("textile", 0.9), label("clothing", 0.5)]) == nil)
        #expect(learning.suggest(from: [label("clothing", 0.29)]) == nil, "below the confidence cut-off")
    }

    @Test("Without confident labels nothing is counted")
    func noLabels() {
        var learning = CategoryLearning()
        let withoutLabels = learning.record(chosen: .rock, suggested: nil, labels: [])
        let unsure = learning.record(chosen: .rock, suggested: nil, labels: [label("clothing", 0.1)])
        #expect(!withoutLabels && !unsure)
        #expect(learning.isEmpty)
    }

    @Test("Undo takes back exactly one correction")
    func forget() {
        var learning = CategoryLearning()
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        learning.forget(chosen: .rock, labels: skirt)
        #expect(learning.suggest(from: skirt) == nil)
        learning.forget(chosen: .rock, labels: skirt)
        #expect(learning.isEmpty)
    }

    @Test("The learned category reaches the form suggestion")
    func itemSuggestion() {
        var learning = CategoryLearning()
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        learning.record(chosen: .rock, suggested: nil, labels: skirt)
        let suggestion = ItemSuggestion.make(labels: skirt, rgba: nil, width: 0, height: 0, isCutout: true, learning: learning)
        #expect(suggestion.category == .rock)
        #expect(ItemSuggestion.make(labels: skirt, rgba: nil, width: 0, height: 0, isCutout: true).category == nil)
    }
}
