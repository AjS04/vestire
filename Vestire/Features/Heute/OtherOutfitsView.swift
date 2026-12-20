import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Andere Outfits (Flow-08, H-02): the current outfit and alternatives with a short reason.
/// "Dieses Outfit wählen" makes the selected one today's outfit on Heute.
struct OtherOutfitsView: View {
    let onChosen: () -> Void

    @Query(filter: ClothingItem.activeFilter) private var wardrobe: [ClothingItem]
    @Query private var wearLogs: [WearLog]
    @Environment(\.modelContext) private var modelContext
    @Environment(WeatherModel.self) private var weather
    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(CalendarModel.self) private var calendar
    @Environment(TodayModel.self) private var today
    @State private var model: OtherOutfitsModel
    /// Haptic feedback for "Anziehen" (#116).
    @State private var haptic: VHapticEvent?

    init(start: OtherOutfitsModel.Start, onChosen: @escaping () -> Void) {
        self.onChosen = onChosen
        _model = State(initialValue: OtherOutfitsModel(start: start))
    }

    var body: some View {
        let request = OutfitRequest.today(weather: weather, colorProfile: colorProfile, calendar: calendar, wearLogs: wearLogs)
        let options = model.options(in: wardrobe, wearLogs: wearLogs, request: request)
        let selected = model.selected(in: options)

        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    Text("Heute auch schön.")
                        .vFont(VFont.screenTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(model.focusItem(in: wardrobe).map { "Neu kombiniert mit: \($0.name)" } ?? "Neue Kombinationen. Alles schon deins.")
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
                if model.showsFewOptionsHint(for: options) {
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
                    if let selected, model.wear(selected, from: wardrobe, in: modelContext) {
                        haptic = VHapticEvent(.worn)
                        onChosen()
                    }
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
        .wearFailureAlert($model.wearFailure)
        .vHaptic(haptic)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Andere Outfits")
                    .vFont(VFont.footnote.limited(to: 20))
                    .foregroundStyle(VColor.textSecondary)
            }
        }
    }

    // MARK: - Card

    private func card(_ option: OutfitOption, isSelected: Bool, request: OutfitRequest) -> some View {
        let items = option.outfit.items.compactMap { item in wardrobe.first { $0.id == item.id } }
        let shape = RoundedRectangle(cornerRadius: VRadius.card, style: .continuous)
        let meta = isSelected ? selectedMeta(items.count, request) : "\(OutfitReasons.countLabel(items.count)) · \(option.reason)"

        return Button {
            withVAnimation(.easeOut(duration: 0.2)) { model.select(option) }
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
        .buttonStyle(.vPressable)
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
