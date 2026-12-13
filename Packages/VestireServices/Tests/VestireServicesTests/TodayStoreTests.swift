import Foundation
import Testing
import VestireCore
@testable import VestireServices

@Suite("TodayStore")
struct TodayStoreTests {
    private let suiteName = "TodayStoreTests-\(UUID().uuidString)"
    private static let date = Date(timeIntervalSince1970: 1_800_000_000)
    private let a = UUID(), b = UUID()

    private func makeStore() -> TodayStore {
        TodayStore(defaults: UserDefaults(suiteName: suiteName)!)
    }

    @Test("Empty at first start")
    func empty() {
        #expect(makeStore().choice == nil)
        #expect(makeStore().feedback.isEmpty)
    }

    @Test("The choice survives a restart and can be replaced and removed")
    func choice() {
        makeStore().choice = TodayChoice(date: Self.date, itemIDs: [b, a])
        #expect(makeStore().choice == TodayChoice(date: Self.date, itemIDs: [b, a]))
        makeStore().choice = TodayChoice(date: Self.date, itemIDs: [a])
        #expect(makeStore().choice?.itemIDs == [a])
        makeStore().choice = nil
        #expect(makeStore().choice == nil)
    }

    @Test("Feedback survives a restart", arguments: OutfitFeedback.Answer.allCases)
    func feedback(answer: OutfitFeedback.Answer) {
        let feedback = OutfitFeedback(date: Self.date, itemIDs: [a, b], answer: answer)
        makeStore().save(feedback)
        #expect(makeStore().feedback == [feedback])
        #expect(makeStore().choice == nil)
    }

    @Test("One answer per outfit and day: the latest one")
    func replaceFeedback() {
        let nextDay = Self.date.addingTimeInterval(86_400)
        let kept = [
            OutfitFeedback(date: Self.date, itemIDs: [a], answer: .fits),
            OutfitFeedback(date: nextDay, itemIDs: [a, b], answer: .fits),
        ]
        kept.forEach { makeStore().save($0) }
        makeStore().save(OutfitFeedback(date: Self.date, itemIDs: [a, b], answer: .fits))
        makeStore().save(OutfitFeedback(date: Self.date, itemIDs: [a, b], answer: .ratherNot))
        #expect(makeStore().feedback == kept + [OutfitFeedback(date: Self.date, itemIDs: [a, b], answer: .ratherNot)])
    }

    @Test("Unreadable data counts as empty")
    func corrupt() {
        UserDefaults(suiteName: suiteName)!.set(Data("x".utf8), forKey: TodayStore.choiceKey)
        UserDefaults(suiteName: suiteName)!.set(Data("x".utf8), forKey: TodayStore.feedbackKey)
        #expect(makeStore().choice == nil)
        #expect(makeStore().feedback.isEmpty)
    }

    @Test("Delete all")
    func deleteAll() {
        makeStore().choice = TodayChoice(date: Self.date, itemIDs: [a])
        makeStore().save(OutfitFeedback(date: Self.date, itemIDs: [a], answer: .fits))
        makeStore().deleteAll()
        #expect(makeStore().choice == nil)
        #expect(makeStore().feedback.isEmpty)
    }
}
