import Foundation
import Observation
import VestireCore
import VestireServices

/// Today's outfit (chosen, or the first suggestion of the day), its accessory and the answers to "Passt das zu dir?".
/// Shared by Heute and Kleiderschrank, injected via `.environment`.
@MainActor
@Observable
final class TodayModel {
    private var choice: TodayChoice?
    private var firstSuggestion: TodayChoice?
    private var dayAccessory: DayAccessory?
    private var feedback: [OutfitFeedback]
    /// Heute reads this in its body, so it updates when a new day starts.
    private(set) var now = Date.now

    private let store: TodayStore

    init(store: TodayStore = TodayStore()) {
        self.store = store
        choice = store.choice
        firstSuggestion = store.firstSuggestion
        dayAccessory = store.accessory
        feedback = store.feedback
    }

    static func preview() -> TodayModel {
        TodayModel(store: TodayStore(defaults: UserDefaults(suiteName: "TodayModel.preview.\(UUID().uuidString)")!))
    }

    /// Call when the app becomes active or the day changes.
    func refreshDay() {
        now = .now
    }

    /// The clothes chosen for today, or `nil` when the suggestion applies. The accessory is the same for all outfits.
    func chosenItems(in wardrobe: [EngineItem]) -> [EngineItem]? {
        choice?.items(in: wardrobe, on: .now)
    }

    /// The day's first suggestion, adapted to the weather now, or `nil` when there is none yet (#129).
    func keptSuggestion(in wardrobe: [EngineItem], request: OutfitRequest) -> OutfitSuggestion? {
        guard let items = firstSuggestion?.items(in: wardrobe, on: .now) else { return nil }
        return OutfitEngine.suggestion(keeping: items.map(\.id), from: wardrobe, request: request)
    }

    /// Makes these clothes the suggestion that stays for the rest of the day.
    func keep(_ itemIDs: [UUID]) {
        let suggestion = TodayChoice(date: .now, itemIDs: itemIDs)
        store.firstSuggestion = suggestion
        firstSuggestion = suggestion
    }

    /// "Dieses Outfit wählen": its clothes, and its accessory if it has one.
    func choose(_ outfit: OutfitSuggestion) {
        let choice = TodayChoice(date: .now, itemIDs: outfit.clothes.map(\.id))
        store.choice = choice
        self.choice = choice
        if let accessory = outfit.accessory { keepAccessory(accessory.id) }
    }

    // MARK: - Accessory (#152)

    /// As far as it is decided for today.
    var accessory: AccessoryToday { dayAccessory?.today(on: .now) ?? .open }

    /// The one that "Mit Accessoire" brings back.
    var takenOffAccessory: UUID? { accessory == .without ? dayAccessory?.itemID : nil }

    /// It stays for the rest of the day, on every screen.
    func keepAccessory(_ id: UUID) { save(DayAccessory(date: .now, itemID: id)) }

    /// "Ohne Accessoire", for today and on every screen.
    func takeOffAccessory(_ id: UUID) { save(DayAccessory(date: .now, itemID: id, isTakenOff: true)) }

    private func save(_ accessory: DayAccessory) {
        store.accessory = accessory
        dayAccessory = accessory
    }

    // MARK: - "Passt das zu dir?"

    func answer(for itemIDs: Set<UUID>) -> OutfitFeedback.Answer? {
        feedback.last { $0.itemIDs == itemIDs && Calendar.current.isDateInToday($0.date) }?.answer
    }

    func save(_ answer: OutfitFeedback.Answer, for itemIDs: Set<UUID>) {
        store.save(OutfitFeedback(date: .now, itemIDs: itemIDs, answer: answer))
        feedback = store.feedback
    }
}
