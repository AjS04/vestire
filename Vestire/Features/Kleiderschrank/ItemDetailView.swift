import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Kleidungsdetail (Flow-16, K-07): one item with its wear history, colours and matching outfits.
/// No price or cost per wear on purpose.
struct ItemDetailView: View {
    let item: ClothingItem
    /// Called after the user confirmed "Archivieren"; the wardrobe archives the item and offers the undo.
    let onArchive: () -> Void

    @Query(filter: ClothingItem.activeFilter) private var wardrobe: [ClothingItem]
    @Query private var wearLogs: [WearLog]
    @Environment(\.modelContext) private var modelContext
    @Environment(WeatherModel.self) private var weather
    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(CalendarModel.self) private var calendar
    @Environment(TodayModel.self) private var today
    @State private var isEditing = false
    @State private var confirmsArchive = false

    @State private var wearFailure: WearFailure?
    /// Haptic feedback for "Rückgängig" (#116).
    @State private var haptic: VHapticEvent?

    var body: some View {
        // Deleted in the Archiv while the details are open in another tab.
        if item.isGone { deleted } else { details }
    }

    private var deleted: some View {
        VEmptyState(
            systemImage: "tshirt",
            title: "Dieses Teil gibt es nicht mehr.",
            message: "Du hast es endgültig gelöscht."
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(VColor.background)
        .navigationBarTitleDisplayMode(.inline)
    }

    @ViewBuilder
    private var details: some View {
        let stats = WearTracker.stats(for: item.id, in: wearLogs.map(\.record))
        let outfits = matchingOutfits

        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                image
                header
                VAdaptiveStack(spacing: VSpacing.m) {
                    StatCard(value: "\(stats.wearCount)×", label: "getragen")
                    StatCard(value: "\(outfits.count)", label: outfits.count == 1 ? "passendes Outfit" : "passende Outfits")
                }
                if let profile = colorProfile.profile { colors(profile) }
                section("Zuletzt getragen") {
                    Text(Self.datesLabel(stats.recentDates))
                        .vFont(VFont.subheadline)
                        .foregroundStyle(VColor.textSecondary)
                }
                section("So passt alles zusammen") { matchingOutfit(outfits.first) }
                management
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.s)
            .padding(.bottom, VSpacing.xl)
        }
        .background(VColor.background)
        .safeAreaInset(edge: .bottom, spacing: 0) { actionBar(stats.today) }
        .navigationBarTitleDisplayMode(.inline)
        .vOpaqueNavigationBar()
        .wearFailureAlert($wearFailure)
        .vHaptic(haptic)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Kleidungsdetail")
                    .vFont(VFont.footnote.limited(to: 20))
                    .foregroundStyle(VColor.textSecondary)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Menu("Mehr", systemImage: "ellipsis") {
                    Button("Bearbeiten", systemImage: "pencil") { isEditing = true }
                    Button("Teil archivieren", systemImage: "archivebox") { confirmsArchive = true }
                }
                .tint(VColor.textPrimary)
            }
        }
        .sheet(isPresented: $isEditing) { EditItemView(item: item) }
        .vDialog(isPresented: $confirmsArchive) {
            VDialog(
                title: "\(item.name) archivieren?",
                message: "Das Teil verschwindet aus Kleiderschrank und Vorschlägen. Trageverlauf und Statistik bleiben erhalten.",
                note: "Wiederherstellen kannst du es jederzeit unter Kleiderschrank → Archiv.",
                confirmLabel: "Archivieren",
                onConfirm: {
                    confirmsArchive = false
                    onArchive()
                },
                onCancel: { confirmsArchive = false }
            )
        }
    }

    // MARK: - Item

    private var image: some View {
        ItemPicture(item: item, symbolSize: 56)
            .frame(width: 240, height: 240)
            .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
            .frame(maxWidth: .infinity)
            .accessibilityElement()
            .accessibilityLabel(item.imageFileName == nil ? "Noch kein Foto" : "Foto von \(item.name)")
            .accessibilityAddTraits(.isImage)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text(item.name)
                .vFont(VFont.detailTitle)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text(Self.joined([item.brand, item.size, item.category.pluralLabel]))
                .vFont(VFont.subheadline)
                .foregroundStyle(VColor.textSecondary)
            Text(Self.joined([ColorFamily(hex: item.colorHex)?.label, item.seasons.label]))
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
        }
    }

    // MARK: - Colours and outfits

    /// Best first. If today's outfit on Heute, chosen (H-02) or suggested, has this item, it comes before all others.
    private var matchingOutfits: [OutfitSuggestion] {
        let items = wardrobe.map(\.engineItem)
        let request = OutfitRequest.today(weather: weather, colorProfile: colorProfile, calendar: calendar, wearLogs: wearLogs)
        let outfitToday = today.chosenItems(in: items) ?? today.keptSuggestion(in: items, request: request)?.items
        return OutfitEngine.suggestions(containing: item.id, from: items, request: request, chosenToday: outfitToday)
    }

    /// The heading promises a match only if the item's colour is in the palette.
    private func colors(_ profile: ColorProfile) -> some View {
        section(profile.includes(hex: item.colorHex) ? "Passt zu deinen Farben" : "Deine Farben") {
            NamedPaletteRow(colors: profile.type.palette)
        }
    }

    @ViewBuilder
    private func matchingOutfit(_ outfit: OutfitSuggestion?) -> some View {
        if let outfit {
            let items = outfit.items.compactMap { item in wardrobe.first { $0.id == item.id } }
            NavigationLink(value: DetailRoute.outfit(outfit.items.map(\.id))) {
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    FlatLay(items: items, height: 200, cornerRadius: VRadius.card, surface: VColor.card)
                    HStack(spacing: VSpacing.s) {
                        Text(outfit.title)
                            .vFont(VFont.bodyEmphasized)
                            .multilineTextAlignment(.leading)
                        Image(systemName: "chevron.right").font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundStyle(VColor.actionPrimary)
                    .frame(minHeight: VSize.minTouchTarget)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.vPressable)
            .accessibilityLabel("\(outfit.title): \(items.map(\.name).joined(separator: ", "))")
            .accessibilityHint("Öffnet das Outfitdetail")
        } else {
            Text(noOutfitHint)
                .vFont(VFont.subheadline)
                .foregroundStyle(VColor.textSecondary)
        }
    }

    /// Why the engine has no outfit with this item today.
    private var noOutfitHint: String {
        switch item.category {
        case .accessoire: "Accessoires kombinierst du selbst. Vestire schlägt sie noch nicht vor."
        case .jacke: "Jacken schlägt Vestire bei Kälte oder Regen vor."
        default: "Dafür fehlen noch passende Teile in deinem Kleiderschrank."
        }
    }

    // MARK: - Manage

    private var management: some View {
        section("Teil verwalten") {
            VStack(spacing: VSpacing.s) {
                VButton("Bearbeiten", kind: .secondary) { isEditing = true }
                VButton("Teil archivieren", kind: .tertiary) { confirmsArchive = true }
            }
            Text("Archivierte Teile verschwinden aus Vorschlägen und lassen sich unter Kleiderschrank → Archiv wiederherstellen.")
                .vFont(VFont.subheadline)
                .foregroundStyle(VColor.textSecondary)
        }
    }

    @ViewBuilder
    private func actionBar(_ today: ItemStats.Today) -> some View {
        VActionBar {
            switch today {
            case .notWorn:
                VButton("Als getragen markieren", action: markWorn)
                    .accessibilityHint("Trägt dieses Teil für heute ein.")
            case .ownEntry(let logID):
                wornLabel
                VButton("Eintrag rückgängig machen", kind: .tertiary) { undo(logID) }
                    .accessibilityHint("Entfernt den heutigen Eintrag für dieses Teil.")
            case .partOfOutfit:
                wornLabel
                Text("Als Teil deines Outfits. Rückgängig machen kannst du es auf Heute.")
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
                    .multilineTextAlignment(.center)
            }
        }
    }

    private var wornLabel: some View {
        Text("Heute getragen ✓")
            .vFont(VFont.button)
            .foregroundStyle(VColor.textPrimary)
            .frame(maxWidth: .infinity, minHeight: VSize.buttonHeight)
            .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
            .accessibilityLabel("Heute getragen")
    }

    private func markWorn() {
        do {
            try WearTracker.wearSingle(item, in: modelContext)
        } catch {
            wearFailure = .wear
            return
        }
        AccessibilityNotification.Announcement("Heute getragen.").post()
    }

    private func undo(_ logID: UUID) {
        guard let log = wearLogs.first(where: { $0.id == logID }) else { return }
        if modelContext.undoWear(log) { haptic = VHapticEvent(.undone) } else { wearFailure = .undo }
    }

    // MARK: - Helpers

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

    /// Non-empty parts, separated by "·".
    private static func joined(_ parts: [String?]) -> String {
        parts.compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: " · ")
    }

    /// "12. Dezember · 3. Dezember"; the year only for earlier years.
    static func datesLabel(_ dates: [Date], now: Date = .now) -> String {
        guard !dates.isEmpty else { return "Noch nie getragen" }
        return dates.map { date in
            let format = Date.FormatStyle(locale: Locale(identifier: "de_DE")).day().month(.wide)
            return date.formatted(Calendar.current.isDate(date, equalTo: now, toGranularity: .year) ? format : format.year())
        }
        .joined(separator: " · ")
    }
}

private struct ItemDetailPreview: View {
    var type: ColorType?
    let index: Int
    private let container = PreviewData.container(wornToday: true)

    var body: some View {
        let items = (try? container.mainContext.fetch(
            FetchDescriptor<ClothingItem>(sortBy: [SortDescriptor(\.createdAt, order: .reverse)])
        )) ?? []
        NavigationStack {
            ItemDetailView(item: items[index]) {}
        }
        .modelContainer(container)
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.preview())
        .environment(ColorProfileModel.preview(type))
        .environment(TodayModel.preview())
    }
}

/// The item was never stored, which looks the same as deleted.
private struct DeletedItemPreview: View {
    var body: some View {
        NavigationStack { ItemDetailView(item: ClothingItem.makeSamples()[0]) {} }
            .modelContainer(PreviewData.container(withSamples: false))
            .environment(WeatherModel.preview(.loading))
            .environment(CalendarModel.preview())
            .environment(ColorProfileModel.preview(nil))
            .environment(TodayModel.preview())
    }
}

#Preview("Light") { ItemDetailPreview(type: .fruehling, index: 1) }
#Preview("Light · gelöscht") { DeletedItemPreview() }
#Preview("Dark · gelöscht") { DeletedItemPreview().preferredColorScheme(.dark) }
#Preview("Dark · heute getragen") { ItemDetailPreview(type: .winter, index: 0).preferredColorScheme(.dark) }
#Preview("Light · Accessoire, große Schrift") { ItemDetailPreview(index: 11).dynamicTypeSize(.accessibility5) }
