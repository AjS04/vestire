import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Outfitdetail (Flow-17, H-05): the items of one outfit, why the colours go together, and the
/// actions "Anderes Outfit" and "Angezogen". Opened from Heute and from Kleidungsdetail.
struct OutfitDetailView: View {
    let itemIDs: [UUID]
    let onShowToday: () -> Void

    /// Also archived items: an outfit worn today stays complete.
    @Query private var allItems: [ClothingItem]
    @Query private var wearLogs: [WearLog]
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(WeatherModel.self) private var weather
    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(CalendarModel.self) private var calendar
    @State private var showsWorn = false
    /// Haptic feedback for wearing, archiving and "Rückgängig" (#116).
    @State private var haptic: VHapticEvent?
    @State private var wearFailure: WearFailure?

    private var items: [ClothingItem] {
        itemIDs.compactMap { id in allItems.first { $0.id == id } }
    }

    var body: some View {
        let items = items
        let request = OutfitRequest.today(weather: weather, colorProfile: colorProfile, calendar: calendar, wearLogs: wearLogs)
        let outfit = OutfitEngine.explain(items.map(\.engineItem), request: request)
        let entry = wearLogs.todaysEntry(for: Set(itemIDs))

        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                FlatLay(items: items, height: 224, cornerRadius: VRadius.card, surface: VColor.card)
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    Text(outfit.title)
                        .vFont(VFont.detailTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(subtitle(items.count))
                        .vFont(VFont.subheadline)
                        .foregroundStyle(VColor.textSecondary)
                }
                section(items.count == 1 ? "Dieses Teil ist dabei" : "Diese \(items.count) Teile sind dabei") {
                    thumbnails(items)
                }
                harmony(ColorHarmony(items: outfit.items, type: colorProfile.profile?.type))
                suitability(outfit.items, request)
                WeatherCard(status: weather.displayStatus, placeName: weather.placeName)
                if let event = calendar.occasionEvent() {
                    AppointmentRow(event)
                }
                if let profile = colorProfile.profile {
                    section("Deine Farben") { NamedPaletteRow(colors: profile.type.palette) }
                }
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.s)
            .padding(.bottom, VSpacing.xl)
        }
        .background(VColor.background)
        .safeAreaInset(edge: .bottom, spacing: 0) { actionBar(items, outfit: outfit, entry: entry) }
        .navigationBarTitleDisplayMode(.inline)
        .vOpaqueNavigationBar()
        .wearFailureAlert($wearFailure)
        .vHaptic(haptic)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Outfitdetail")
                    .vFont(VFont.footnote.limited(to: 20))
                    .foregroundStyle(VColor.textSecondary)
            }
            ToolbarItem(placement: .topBarTrailing) { ShareOutfitButton(items: items) }
        }
        .fullScreenCover(isPresented: $showsWorn) {
            if let entry {
                WornView(
                    title: outfit.title,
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

    /// "Frisch" only if this combination was never worn before today.
    private func subtitle(_ count: Int) -> String {
        let wornBefore = WearTracker.wasWorn(Set(itemIDs), before: .now, in: wearLogs.map(\.record), calendar: .current)
        return (count == 1 ? "1 vertrautes Teil. " : "\(count) vertraute Teile. ")
            + (wornBefore ? "Eine bewährte Kombination." : "Eine frische Kombination.")
    }

    /// Four per row (Figma: 83 × 88); one row per item at accessibility text sizes.
    private func thumbnails(_ items: [ClothingItem]) -> some View {
        let isLarge = dynamicTypeSize.isAccessibilitySize
        let columns = Array(
            repeating: GridItem(.flexible(), spacing: VSpacing.s, alignment: .top), count: isLarge ? 1 : 4
        )
        let layout = isLarge
            ? AnyLayout(HStackLayout(spacing: VSpacing.sm)) : AnyLayout(VStackLayout(spacing: VSpacing.s))
        return LazyVGrid(columns: columns, spacing: VSpacing.sm) {
            ForEach(items) { item in
                NavigationLink(value: DetailRoute.item(item)) {
                    layout {
                        // Square like the tiles in the Kleiderschrank, so a photo is cropped the same way (#116).
                        Color.clear
                            .aspectRatio(1, contentMode: .fit)
                            .overlay { ItemPicture(item: item, symbolSize: 26, cornerRadius: VRadius.input) }
                            .frame(maxWidth: isLarge ? 83 : .infinity)
                            .clipShape(RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                        Text(item.name)
                            .vFont(VFont.caption)
                            .foregroundStyle(VColor.textPrimary)
                            .multilineTextAlignment(isLarge ? .leading : .center)
                            .frame(maxWidth: .infinity, alignment: isLarge ? .leading : .center)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.vPressable)
                .accessibilityLabel("\(item.name), \(item.category.label)")
                .accessibilityHint("Öffnet die Details")
            }
        }
    }

    private func harmony(_ harmony: ColorHarmony) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text(harmony.title)
                .vFont(VFont.bodyEmphasized)
            Text(harmony.text)
                .vFont(VFont.subheadline)
        }
        .foregroundStyle(VColor.textPrimary)
        .padding(VSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    /// Only what is known and true: no tick for rain without a jacket; the appointment from the calendar (P-04).
    @ViewBuilder
    private func suitability(_ items: [EngineItem], _ request: OutfitRequest) -> some View {
        let facts = [
            OutfitEngine.suitsWeather(items, request: request) == true ? OutfitReasons.weatherNote(request) : nil,
            request.occasion,
        ].compactMap { $0 }
        if !facts.isEmpty {
            Text(facts.map { "✓ \($0)" }.joined(separator: " · "))
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
                .accessibilityLabel("Passt zu: \(facts.joined(separator: ", "))")
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            Text(title)
                .vFont(VFont.cardTitle)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Actions

    @ViewBuilder
    private func actionBar(_ items: [ClothingItem], outfit: OutfitSuggestion, entry: WearLog?) -> some View {
        if let entry {
            VActionBar {
                VButton("Angezogen ✓", kind: .secondary) { showsWorn = true }
                    .accessibilityLabel("Outfit heute angezogen")
                    .accessibilityHint("Zeigt die Bestätigung mit der Option zum Rückgängigmachen.")
                VButton("Eintrag rückgängig machen", kind: .tertiary) { undo(entry) }
                    .accessibilityHint("Entfernt den heutigen Eintrag. Die Tragezähler werden zurückgesetzt.")
            }
        } else {
            VActionBar(.horizontal) {
                // After "Angezogen" Heute shows the worn outfit, so a new choice would have no effect.
                if wearLogs.todaysOutfit == nil {
                    NavigationLink("Anderes Outfit", value: DetailRoute.otherOutfits(itemIDs))
                        .buttonStyle(VButtonStyle(kind: .secondary))
                }
                VButton("Angezogen") {
                    showsWorn = modelContext.wearToday(items, reasons: outfit.reasons)
                    if showsWorn { haptic = VHapticEvent(.worn) } else { wearFailure = .wear }
                }
                .disabled(items.isEmpty || items.contains(where: \.isArchived))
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

private struct OutfitDetailPreview: View {
    var type: ColorType?
    private let container = PreviewData.container()

    var body: some View {
        let items = (try? container.mainContext.fetch(
            FetchDescriptor<ClothingItem>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        )) ?? []
        NavigationStack {
            OutfitDetailView(itemIDs: [1, 3, 7, 9].map { items[$0].id }) {}
        }
        .modelContainer(container)
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.previewConnected())
        .environment(ColorProfileModel.preview(type))
        .environment(TodayModel.preview())
    }
}

#Preview("Light") { OutfitDetailPreview(type: .winter) }
#Preview("Dark") { OutfitDetailPreview(type: .fruehling).preferredColorScheme(.dark) }
#Preview("Light · ohne Profil, große Schrift") { OutfitDetailPreview().dynamicTypeSize(.accessibility5) }
