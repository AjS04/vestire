import Foundation
import Observation
import DesignSystem
import VestireCore
import VestireServices

/// State of Heute (H-01, H-03): which outfit it shows, and wearing, undoing and archiving.
@MainActor
@Observable
final class HeuteModel {
    /// What Heute shows; decides the content and the sticky action bar.
    enum Mode {
        case worn(WearLog, [ClothingItem], OutfitSuggestion)
        case starter
        case incomplete
        case suggestion(OutfitSuggestion)
    }

    var path: [DetailRoute] = []
    /// Offers "Rückgängig" after archiving an item from its detail page.
    let justArchived = JustArchived()
    /// Shows "Gut angezogen." right after "Anziehen" (or via "Angezogen ✓").
    var showsWorn = false
    var wearFailure: WearFailure?
    /// Haptic feedback for wearing, archiving and "Rückgängig" (#116).
    private(set) var haptic: VHapticEvent?

    let dependencies: Dependencies

    init(_ dependencies: Dependencies) {
        self.dependencies = dependencies
    }

    /// Bright Sky weather (P-03). Shared with Profil, where it can be switched off.
    var weather: WeatherModel { dependencies.weather }
    var calendar: CalendarModel { dependencies.calendar }
    var profile: ColorProfile? { dependencies.colorProfile.profile }
    private var today: TodayModel { dependencies.today }
    private var request: OutfitRequest { dependencies.request }
    private var items: [ClothingItem] { dependencies.wardrobe.activeItems }
    private var wearLogs: [WearLog] { dependencies.wardrobe.wearLogs }

    // MARK: - What Heute shows

    var mode: Mode {
        // Read here, so Heute updates when the day changes, whatever it shows.
        _ = today.now
        if let log = wearLogs.todaysOutfit {
            let worn = log.sortedItems
            if !worn.isEmpty {
                return .worn(log, worn, OutfitEngine.explain(worn.map(\.engineItem), request: request))
            }
        }
        if items.count < OutfitEngine.minimumWardrobeCount {
            return .starter
        }
        let wardrobe = items.map(\.engineItem)
        if let chosen = today.chosenItems(in: wardrobe) {
            return .suggestion(OutfitEngine.complete(chosen, from: wardrobe, request: request))
        }
        let suggestion = today.keptSuggestion(in: wardrobe, request: request)
            ?? OutfitEngine.suggest(from: wardrobe, request: request)
        return suggestion.map(Mode.suggestion) ?? .incomplete
    }

    /// The suggestion to keep from now on: only while none is kept, and not before the weather has answered.
    var suggestionToKeep: [UUID]? {
        guard weather.isAnswered else { return nil }
        let wardrobe = items.map(\.engineItem)
        guard today.keptSuggestion(in: wardrobe, request: request) == nil else { return nil }
        return OutfitEngine.suggest(from: wardrobe, request: request)?.clothes.map(\.id)
    }

    /// The first accessory of the day stays, too (#152). Like the suggestion, not before the weather has answered.
    func accessoryToKeep(in mode: Mode) -> UUID? {
        guard weather.isAnswered, today.accessory == .open, case .suggestion(let suggestion) = mode else { return nil }
        return suggestion.accessory?.id
    }

    var isWardrobeEmpty: Bool { items.isEmpty }

    /// Erststart (Flow-07b): which pieces are still missing for a first outfit.
    var checklist: StarterChecklist { StarterChecklist(categories: items.map(\.category)) }

    /// The suggested items as they are in the wardrobe.
    func clothing(of suggestion: OutfitSuggestion) -> [ClothingItem] {
        let itemsByID = Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        return suggestion.items.compactMap { itemsByID[$0.id] }
    }

    func reasons(for suggestion: OutfitSuggestion) -> [OutfitReason] {
        OutfitReasons.make(for: suggestion, request: request)
    }

    // MARK: - "Warum dieses Outfit?"

    func whyReasons(for suggestion: OutfitSuggestion) -> [WhyReason] {
        let request = request
        let unworn = WearTracker.longestUnworn(
            of: suggestion.items, in: wearLogs.map(\.record), before: request.date, calendar: request.calendar
        )
        return OutfitReasons.why(for: suggestion.items, request: request, colorType: profile?.type, unworn: unworn)
    }

    func answer(for suggestion: OutfitSuggestion) -> OutfitFeedback.Answer? {
        today.answer(for: suggestion.combination)
    }

    func save(_ answer: OutfitFeedback.Answer, for suggestion: OutfitSuggestion) {
        today.save(answer, for: suggestion.combination)
    }

    // MARK: - Day and weather

    func appeared() {
        weather.refreshIfNeeded()
        calendar.refresh()
    }

    func becameActive() {
        today.refreshDay()
        calendar.refresh()
    }

    /// Yesterday's outfit, worn, chosen or suggested, ends at midnight, also while the app is open.
    func dayChanged() {
        today.refreshDay()
    }

    /// Pull-to-refresh: weather and today's events (Beleg D3, docs/beleg/datenaktualisierung.md).
    func refresh() async {
        calendar.refresh()
        await weather.refresh()
    }

    /// The first suggestion with today's weather stays for the day (#129).
    func keep(_ itemIDs: [UUID]) {
        today.keep(itemIDs)
    }

    func keepAccessory(_ id: UUID) {
        today.keepAccessory(id)
    }

    // MARK: - Actions

    func openOutfit(_ suggestion: OutfitSuggestion) {
        path = [.outfit(suggestion.items.map(\.id))]
    }

    func openOtherOutfits(than suggestion: OutfitSuggestion) {
        path = [.otherOutfits(suggestion.items.map(\.id))]
    }

    func showToday() {
        path = []
    }

    /// "Anziehen"
    func wear(_ suggestion: OutfitSuggestion) {
        showsWorn = dependencies.wardrobe.wearToday(clothing(of: suggestion), reasons: suggestion.reasons)
        if showsWorn { haptic = VHapticEvent(.worn) } else { wearFailure = .wear }
    }

    /// "Eintrag rückgängig machen"
    func undo(_ log: WearLog) {
        if dependencies.wardrobe.removeWearEntry(log) {
            showsWorn = false
            haptic = VHapticEvent(.undone)
        } else { wearFailure = .undo }
    }

    func archive(_ item: ClothingItem) {
        guard dependencies.wardrobe.archiveAndAnnounce(item) else { return }
        haptic = VHapticEvent(.archived)
        path = []
        withVAnimation { justArchived.item = item }
    }

    func undoArchive(_ item: ClothingItem) {
        dependencies.wardrobe.undoArchive(item)
    }
}

extension HeuteModel.Mode {
    var isStarter: Bool {
        if case .starter = self { return true }
        return false
    }

    var suggestion: OutfitSuggestion? {
        switch self {
        case .worn(_, _, let suggestion), .suggestion(let suggestion): suggestion
        case .starter, .incomplete: nil
        }
    }

    /// Changes when Heute shows something else, so it animates.
    var id: String {
        switch self {
        case .worn(let log, _, _): "worn-\(log.id)"
        case .starter: "starter"
        case .incomplete: "incomplete"
        case .suggestion(let suggestion): suggestion.id
        }
    }
}
