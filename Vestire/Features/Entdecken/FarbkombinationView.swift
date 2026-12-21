import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Farbkombination (Flow-19, E-01): one colour pair, why it works, and the outfit for it from the user's
/// own items. "Diese Kombination anziehen" records it like "Anziehen" on Heute (H-03).
struct FarbkombinationView: View {
    let idea: ColorIdea
    let onShowToday: () -> Void

    /// Also archived items: an outfit worn today stays complete.
    @Query private var allItems: [ClothingItem]
    @Query private var wearLogs: [WearLog]
    @Environment(\.modelContext) private var modelContext
    @Environment(WeatherModel.self) private var weather
    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(CalendarModel.self) private var calendar
    @State private var showsWorn = false
    /// Haptic feedback for wearing, archiving and "Rückgängig" (#116).
    @State private var haptic: VHapticEvent?
    @State private var wearFailure: WearFailure?

    var body: some View {
        let items = idea.outfit.compactMap { item in allItems.first { $0.id == item.id } }
        let entry = wearLogs.todaysEntry(for: Set(idea.outfit.map(\.id)))

        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    Text("\(idea.title).")
                        .vFont(VFont.screenTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(ColorIdea.subtitle(idea.type))
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)
                }
                FlatLay(items: items, height: 252, cornerRadius: VRadius.card, surface: VColor.card)
                VAdaptiveStack(spacing: VSpacing.m) {
                    color(idea.first)
                    color(idea.second)
                }
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    Text("Darum funktioniert’s")
                        .vFont(VFont.cardTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(idea.explanation)
                        .vFont(VFont.body)
                        .foregroundStyle(VColor.textSecondary)
                }
                ownItems
                VPill(idea.badge)
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.s)
            .padding(.bottom, VSpacing.xl)
        }
        .background(VColor.background)
        .safeAreaInset(edge: .bottom, spacing: 0) { actionBar(items, entry: entry) }
        .navigationBarTitleDisplayMode(.inline)
        .vOpaqueNavigationBar()
        .wearFailureAlert($wearFailure)
        .vHaptic(haptic)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Farbkombination")
                    .vFont(VFont.footnote.limited(to: 20))
                    .foregroundStyle(VColor.textSecondary)
            }
        }
        .fullScreenCover(isPresented: $showsWorn) {
            if let entry {
                WornView(
                    title: idea.title,
                    items: items,
                    onDone: {
                        showsWorn = false
                        onShowToday()
                    },
                    onUndo: { undo(entry) }
                )
            }
        }
    }

    // MARK: - Content

    private func color(_ color: PaletteColor) -> some View {
        let shape = RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
        return HStack(spacing: VSpacing.s) {
            shape.fill(color.swiftUIColor)
                .overlay { shape.strokeBorder(VColor.border, lineWidth: 1) }
                .frame(width: 40, height: 40)
                .accessibilityHidden(true)
            Text(color.name)
                .vFont(VFont.rowTitle)
                .foregroundStyle(VColor.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var ownItems: some View {
        VCard {
            VStack(alignment: .leading, spacing: VSpacing.s) {
                Text("Mit deinen vorhandenen Teilen")
                    .vFont(VFont.rowTitle)
                    .foregroundStyle(VColor.textPrimary)
                Text(idea.matching.map(\.name).joined(separator: " · "))
                    .vFont(VFont.subheadline)
                    .foregroundStyle(VColor.textPrimary)
                ForEach([idea.completionNote, idea.seasonNote].compactMap { $0 }, id: \.self) { note in
                    Text(note)
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Actions

    @ViewBuilder
    private func actionBar(_ items: [ClothingItem], entry: WearLog?) -> some View {
        VActionBar {
            if let entry {
                VButton("Angezogen ✓", kind: .secondary) { showsWorn = true }
                    .accessibilityLabel("Outfit heute angezogen")
                    .accessibilityHint("Zeigt die Bestätigung mit der Option zum Rückgängigmachen.")
                VButton("Eintrag rückgängig machen", kind: .tertiary) { undo(entry) }
                    .accessibilityHint("Entfernt den heutigen Eintrag. Die Tragezähler werden zurückgesetzt.")
            } else {
                VButton("Diese Kombination anziehen") {
                    let request = OutfitRequest.today(weather: weather, colorProfile: colorProfile, calendar: calendar, wearLogs: wearLogs)
                    let reasons = OutfitEngine.explain(idea.outfit, request: request).reasons
                    showsWorn = modelContext.wearToday(items, reasons: reasons)
                    if showsWorn { haptic = VHapticEvent(.worn) } else { wearFailure = .wear }
                }
                // An item was deleted or archived meanwhile.
                .disabled(items.count < idea.outfit.count || items.contains(where: \.isArchived))
                .accessibilityHint("Speichert dieses Outfit als heute getragen.")
            }
        }
    }

    private func undo(_ entry: WearLog) {
        if modelContext.undoWear(entry) {
            showsWorn = false
            haptic = VHapticEvent(.undone)
        } else { wearFailure = .undo }
    }
}

private struct FarbkombinationPreview: View {
    private let container = PreviewData.container()

    var body: some View {
        let items = (try? container.mainContext.fetch(FetchDescriptor<ClothingItem>())) ?? []
        let request = OutfitRequest(weather: WeatherContext(temperatureC: 18, isRaining: false))
        NavigationStack {
            if let idea = ColorIdea.ideas(from: items.map(\.engineItem), type: .winter, request: request).first {
                FarbkombinationView(idea: idea) {}
            }
        }
        .modelContainer(container)
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.preview())
        .environment(ColorProfileModel.preview(.winter))
    }
}

#Preview("Light") { FarbkombinationPreview() }
#Preview("Dark") { FarbkombinationPreview().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { FarbkombinationPreview().dynamicTypeSize(.accessibility5) }
