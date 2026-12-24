import Foundation
import Observation
import VestireCore
import VestireServices

/// Today's outfit (chosen, or the first suggestion of the day) and the answers to "Passt das zu dir?". Shared by Heute and Kleiderschrank,
/// injected via `.environment`.
@MainActor
@Observable
final class TodayModel {
    private var choice: TodayChoice?
    private var firstSuggestion: TodayChoice?
    private var feedback: [OutfitFeedback]
    /// Heute reads this in its body, so it updates when a new day starts.
    private(set) var now = Date.now

    private let store: TodayStore

    init(store: TodayStore = TodayStore()) {
        self.store = store
        choice = store.choice
        firstSuggestion = store.firstSuggestion
        feedback = store.feedback
    }

    static func preview() -> TodayModel {
        TodayModel(store: TodayStore(defaults: UserDefaults(suiteName: "TodayModel.preview.\(UUID().uuidString)")!))
    }

    /// Call when the app becomes active or the day changes.
    func refreshDay() {
        now = .now
    }

    /// The outfit chosen for today, or `nil` when the suggestion applies.
    func chosenItems(in wardrobe: [EngineItem]) -> [EngineItem]? {
        choice?.items(in: wardrobe, on: .now)
    }

    /// The day's first suggestion, adapted to the weather now, or `nil` when there is none yet (#129).
    func keptSuggestion(in wardrobe: [EngineItem], request: OutfitRequest) -> OutfitSuggestion? {
        guard let items = firstSuggestion?.items(in: wardrobe, on: .now) else { return nil }
        return OutfitEngine.suggestion(keeping: items.map(\.id), from: wardrobe, request: request)
    }

    /// Makes this the suggestion that stays for the rest of the day.
    func keep(_ itemIDs: [UUID]) {
        let suggestion = TodayChoice(date: .now, itemIDs: itemIDs)
        store.firstSuggestion = suggestion
        firstSuggestion = suggestion
    }

    /// "Dieses Outfit wählen"
    func choose(_ itemIDs: [UUID]) {
        let choice = TodayChoice(date: .now, itemIDs: itemIDs)
        store.choice = choice
        self.choice = choice
    }

    func answer(for itemIDs: Set<UUID>) -> OutfitFeedback.Answer? {
        feedback.last { $0.itemIDs == itemIDs && Calendar.current.isDateInToday($0.date) }?.answer
    }

    func save(_ answer: OutfitFeedback.Answer, for itemIDs: Set<UUID>) {
        store.save(OutfitFeedback(date: .now, itemIDs: itemIDs, answer: answer))
        feedback = store.feedback
    }
}
