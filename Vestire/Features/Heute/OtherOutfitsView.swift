import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Andere Outfits (Flow-08, H-02): the current outfit and alternatives with a short reason.
/// "Dieses Outfit wählen" makes the selected one today's outfit on Heute.
struct OtherOutfitsView: View {
    enum Start: Hashable {
        /// The outfit the user came from, selected at first, and alternatives to it.
        case outfit([UUID])
        /// Only outfits with this item ("Neu kombinieren" on Statistik, E-02).
        case item(UUID)
    }

    let start: Start
    let onChosen: () -> Void

    @Query(filter: ClothingItem.activeFilter) private var wardrobe: [ClothingItem]
    @Query private var wearLogs: [WearLog]
    @Environment(\.modelContext) private var modelContext
    @Environment(WeatherModel.self) private var weather
    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(CalendarModel.self) private var calendar
    @Environment(TodayModel.self) private var today
    @State private var selectedID: OutfitSuggestion.ID?

    /// Below this number the hint "Füge mehr Teile hinzu …" is shown.
    private static let expectedAlternatives = 2
    /// Most outfits shown for one item.
    private static let itemLimit = 4

    private struct Option: Identifiable {
        let outfit: OutfitSuggestion
        let title: String
        let reason: String
        var id: String { outfit.id }
    }

    @State private var wearFailure: WearFailure?

    var body: some View {
        let request = OutfitRequest.today(weather: weather, colorProfile: colorProfile, calendar: calendar, wearLogs: wearLogs)
        let options = options(request)
        let selected = options.first { $0.id == selectedID } ?? options.first

        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    Text("Heute auch schön.")
                        .vFont(VFont.screenTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(focusItem.map { "Neu kombiniert mit: \($0.name)" } ?? "Neue Kombinationen. Alles schon deins.")
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)
                }
                if options.isEmpty {
                    VEmptyState(
                        systemImage: "tshirt",
                        title: "Gerade keine Kombination",
                        message: "Heute lässt sich daraus nichts Passendes kombinieren. Mit mehr Teilen im Kleiderschrank klappt es."
                    )
                }
                ForEach(options) { option in
                    card(option, isSelected: option.id == selected?.id, request: request)
                }
                if options.count <= Self.expectedAlternatives {
                    VHintCard("Füge mehr Teile hinzu, um mehr Kombinationen zu sehen.", systemImage: "tshirt")
                }
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.s)
            .padding(.bottom, VSpacing.xl)
        }
        .background(VColor.background)
        .vActionBar {
            // Heute keeps showing an outfit that was already worn, so choosing another one would do nothing.
            if wearLogs.todaysOutfit != nil {
                VButton("Anziehen") {
                    if let selected, wear(selected.outfit) { onChosen() }
                }
                .disabled(selected == nil)
                .accessibilityHint("Speichert dieses Outfit als heute getragen.")
            } else {
                VButton("Dieses Outfit wählen") {
                    guard let selected else { return }
                    today.choose(selected.outfit.items.map(\.id))
                    onChosen()
                }
                .disabled(selected == nil)
                .accessibilityHint("Heute zeigt dann dieses Outfit.")
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .vOpaqueNavigationBar()
        .wearFailureAlert($wearFailure)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Andere Outfits")
                    .vFont(VFont.footnote.limited(to: 20))
                    .foregroundStyle(VColor.textSecondary)
            }
        }
    }

    // MARK: - Outfits

    private var focusItem: ClothingItem? {
        guard case .item(let id) = start else { return nil }
        return wardrobe.first { $0.id == id }
    }

    private func wear(_ outfit: OutfitSuggestion) -> Bool {
        let saved = modelContext.wearToday(
            outfit.items.compactMap { item in wardrobe.first { $0.id == item.id } }, reasons: outfit.reasons
        )
        if !saved { wearFailure = .wear }
        return saved
    }

    private func options(_ request: OutfitRequest) -> [Option] {
        switch start {
        case .outfit(let itemIDs): alternatives(to: itemIDs, request)
        case .item(let itemID): combinations(with: itemID, request)
        }
    }

    private func combinations(with itemID: UUID, _ request: OutfitRequest) -> [Option] {
        let outfits = OutfitEngine.suggestions(containing: itemID, from: wardrobe.map(\.engineItem), request: request)
            .prefix(Self.itemLimit)
        let records = wearLogs.map(\.record)
        return zip(outfits, OutfitEngine.alternativeTitles(for: outfits.map(\.items), comparedTo: [itemID])).map { outfit, title in
            let unworn = WearTracker.longestUnworn(
                of: outfit.items.filter { $0.id != itemID }, in: records, before: request.date, calendar: request.calendar
            )
            return Option(
                outfit: outfit, title: title,
                reason: OutfitEngine.shortReason(for: outfit.items, request: request, unworn: unworn)
            )
        }
    }

    private func alternatives(to currentIDs: [UUID], _ request: OutfitRequest) -> [Option] {
        let items = wardrobe.map(\.engineItem)
        let records = wearLogs.map(\.record)
        // If one of the items was archived meanwhile, start from the suggestion.
        let currentItems = currentIDs.compactMap { id in items.first { $0.id == id } }
        let isComplete = !currentItems.isEmpty && currentItems.count == currentIDs.count
        guard let current = isComplete
            ? OutfitEngine.explain(currentItems, request: request)
            : OutfitEngine.suggest(from: items, request: request) else { return [] }

        let currentSet = Set(current.items.map(\.id))
        let others = OutfitEngine.alternatives(to: currentSet, from: items, request: request)
        let titles = [current.title]
            + OutfitEngine.alternativeTitles(for: others.map(\.items), comparedTo: currentSet)
        return zip([current] + others, titles).map { outfit, title in
            // A piece that is also in the current outfit says nothing about the alternative.
            let isCurrent = outfit.id == current.id
            let unworn = WearTracker.longestUnworn(
                of: outfit.items.filter { isCurrent || !currentSet.contains($0.id) }, in: records, before: request.date, calendar: request.calendar
            )
            return Option(
                outfit: outfit, title: title,
                reason: OutfitEngine.shortReason(for: outfit.items, request: request, unworn: unworn)
            )
        }
    }

    // MARK: - Card

    private func card(_ option: Option, isSelected: Bool, request: OutfitRequest) -> some View {
        let items = option.outfit.items.compactMap { item in wardrobe.first { $0.id == item.id } }
        let shape = RoundedRectangle(cornerRadius: VRadius.card, style: .continuous)
        let meta = isSelected ? selectedMeta(items.count, request) : "\(OutfitReasons.countLabel(items.count)) · \(option.reason)"

        return Button {
            withVAnimation(.easeOut(duration: 0.2)) { selectedID = option.id }
        } label: {
            VStack(alignment: .leading, spacing: VSpacing.s) {
                FlatLay(
                    items: items, height: 152,
                    cornerRadius: isSelected ? VRadius.image : VRadius.card,
                    surface: isSelected ? VColor.background : VColor.card
                )
                HStack(alignment: .top, spacing: VSpacing.s) {
                    Text(option.title)
                        .vFont(VFont.cardTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    if isSelected {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 22))
                            .foregroundStyle(VColor.textPrimary)
                            .frame(width: 24, height: 24)
                    }
                }
                Text(meta)
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
                    .multilineTextAlignment(.leading)
            }
            .padding(isSelected ? VSpacing.sm : 0)
            .background(isSelected ? VColor.card : .clear, in: shape)
            .overlay { if isSelected { shape.strokeBorder(VColor.actionPrimary, lineWidth: 1) } }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(option.title), \(meta). \(items.map(\.name).joined(separator: ", "))")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityHint(isSelected ? "" : "Wählt dieses Outfit aus")
    }

    /// "Ausgewählt · 3 Teile · Meeting · 17° ohne Regen"
    private func selectedMeta(_ count: Int, _ request: OutfitRequest) -> String {
        ["Ausgewählt", OutfitReasons.countLabel(count), request.occasion, OutfitReasons.weatherNote(request)]
            .compactMap { $0 }.joined(separator: " · ")
    }
}

private struct OtherOutfitsPreview: View {
    var container = PreviewData.container()

    var body: some View {
        NavigationStack { OtherOutfitsView(start: .outfit([])) {} }
            .modelContainer(container)
            .environment(WeatherModel.preview(.loading))
            .environment(CalendarModel.previewConnected())
            .environment(ColorProfileModel.preview(.winter))
            .environment(TodayModel.preview())
    }
}

#Preview("Light") { OtherOutfitsPreview() }
#Preview("Dark") { OtherOutfitsPreview().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { OtherOutfitsPreview().dynamicTypeSize(.accessibility5) }
