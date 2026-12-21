import SwiftUI
import SwiftData
import DesignSystem
import VestireCore
import VestireServices

/// Kleiderschrank tab (Figma Flow-10, 10a, 10b).
/// Issues: K-05 (search & filter), K-06 (empty wardrobe), K-07 (tap a tile → Kleidungsdetail), K-09 (Archiv).
struct KleiderschrankView: View {
    /// After choosing or wearing an outfit from Outfitdetail.
    var onOpenToday: () -> Void = {}

    @Environment(\.modelContext) private var modelContext

    @Query(
        filter: ClothingItem.activeFilter,
        sort: \ClothingItem.createdAt,
        order: .reverse
    )
    private var items: [ClothingItem]

    @Query(filter: ClothingItem.archivedFilter) private var archivedItems: [ClothingItem]
    @Query private var wearLogs: [WearLog]

    @State private var path: [DetailRoute] = []
    /// Offers "Rückgängig" right after archiving.
    @State private var justArchived: ClothingItem?
    /// Haptic feedback for archiving (#116).
    @State private var haptic: VHapticEvent?
    @State private var filter = WardrobeFilter()
    @State private var addStart: AddItemStart?
    @FocusState private var isSearchFocused: Bool

    private var visibleItems: [ClothingItem] {
        items.filter(filter.matches)
    }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Two columns; one at accessibility text sizes so names stay readable.
    private var columns: [GridItem] {
        Array(
            repeating: GridItem(.flexible(), spacing: VSpacing.m, alignment: .top),
            count: dynamicTypeSize.isAccessibilitySize ? 1 : 2
        )
    }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.m) {
                    VStack(alignment: .leading, spacing: VSpacing.m) {
                        VPageHeader("vestire", style: .wordmark) {
                            moreMenu
                        }
                        VPageHeader("Kleiderschrank", subtitle: subtitle) {
                            VIconButton(.add, accessibilityLabel: "Teil hinzufügen", isProminent: true) { addStart = .options }
                        }
                    }

                    if items.isEmpty {
                        emptyWardrobe
                    } else {
                        wardrobe
                    }
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.bottom, VSpacing.xl)
                .vAnimation(.easeOut(duration: 0.2), value: filter)
            }
            .scrollDismissesKeyboard(.immediately)
            .background(VColor.background)
            .vHidesNavigationBar()
            .safeAreaInset(edge: .bottom, spacing: 0) { ArchivedToast(item: $justArchived) }
            .vHaptic(haptic)
            .sheet(item: $addStart) { start in
                AddItemFlowView(start: start)
            }
            .detailDestinations(onArchive: archive, onShowToday: {
                path = []
                onOpenToday()
            })
        }
    }

    // MARK: - Archive (K-09)

    private func archive(_ item: ClothingItem) {
        guard modelContext.archive(item) else { return }
        haptic = VHapticEvent(.archived)
        path = []
        withVAnimation { justArchived = item }
    }

    /// "Archiv (n)", hidden while nothing is archived.
    @ViewBuilder
    private var moreMenu: some View {
        #if DEBUG
        let isVisible = true
        #else
        let isVisible = !archivedItems.isEmpty
        #endif
        if isVisible {
            VIconMenu(.more, accessibilityLabel: "Mehr") {
                if !archivedItems.isEmpty {
                    Button("Archiv (\(archivedItems.count))", systemImage: "archivebox") {
                        justArchived = nil
                        path = [.archive]
                    }
                }
                #if DEBUG
                Section("Entwicklung") {
                    Button("Beispieldaten einfügen", systemImage: "tray.and.arrow.down") { insertSamples() }
                    Button("Alle Teile löschen", systemImage: "trash", role: .destructive) { deleteAll() }
                }
                #endif
            }
        } else {
            // Same width as the menu, so the context line keeps its place.
            Color.clear.frame(width: VSize.buttonHeight, height: 1).accessibilityHidden(true)
        }
    }

    private var subtitle: String {
        if items.isEmpty { return "Noch keine Teile" }
        if filter.isActive { return "\(visibleItems.count) von \(items.count) Teilen" }
        return "\(WardrobeFilter.countLabel(items.count)) · viele Möglichkeiten"
    }

    // MARK: - Flow-10a · empty

    private var emptyWardrobe: some View {
        VStack(spacing: VSpacing.m) {
            emptyIllustration

            VStack(spacing: VSpacing.sm) {
                Text("Hier beginnt dein Kleiderschrank")
                    .vFont(VFont.sheetTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                Text("Fotografiere ein Teil. Vestire stellt es frei und erkennt Kategorie und Farbe – du prüfst nur noch.")
                    .vFont(VFont.callout)
                    .foregroundStyle(VColor.textSecondary)
            }
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity)

            VStack(spacing: VSpacing.sm) {
                VButton("Erstes Teil hinzufügen") { addStart = .camera }
                VButton("Aus Fotos wählen", kind: .secondary) { addStart = .library }
                #if DEBUG
                VButton("Beispieldaten laden", kind: .tertiary) { insertSamples() }
                #endif
            }

            Label("Vestire lädt deine Fotos nicht hoch.", systemImage: "lock")
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)

            HStack(alignment: .top, spacing: VSpacing.sm) {
                Image(systemName: "sun.max")
                    .font(.system(size: 18))
                    .foregroundStyle(VColor.textPrimary)
                    .frame(width: 36, height: 36)
                    .background(VColor.warm, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("So wird dein Foto richtig gut")
                        .vFont(VFont.subheadline.weight(.semibold))
                        .foregroundStyle(VColor.textPrimary)
                    Text("Teil flach hinlegen, ruhiger Untergrund, Tageslicht.")
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                }
                Spacer(minLength: 0)
            }
            .padding(VSpacing.m)
            .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: VRadius.image, style: .continuous).strokeBorder(VColor.border, lineWidth: 1)
            }
            .accessibilityElement(children: .combine)
        }
    }

    private var emptyIllustration: some View {
        EmptyRailIllustration()
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }

    // MARK: - Flow-10 / 10b

    @ViewBuilder
    private var wardrobe: some View {
        searchField
        categoryChips
        filterChips

        if visibleItems.isEmpty {
            noResults
        } else {
            Text(filter.isActive ? "Ergebnisse" : "Zuletzt hinzugefügt")
                .vFont(VFont.sectionHeader)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)

            let counts = WearTracker.wearCounts(wearLogs.map(\.record))
            LazyVGrid(columns: columns, spacing: VSpacing.m) {
                ForEach(visibleItems) { item in
                    NavigationLink(value: DetailRoute.item(item)) {
                        ClothingTile(item: item, wearCount: counts[item.id] ?? 0)
                    }
                    .buttonStyle(.vPressable)
                    .accessibilityHint("Öffnet die Details")
                }
            }
        }
    }

    /// Custom search field (Figma: 48 high, r12, `surface/card`), not `.searchable`.
    private var searchField: some View {
        HStack(spacing: VSpacing.sm) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 18))
                .foregroundStyle(VColor.textPrimary)
                .accessibilityHidden(true)
            TextField(
                "Deine Kleidung suchen",
                text: $filter.searchText,
                // The system placeholder colour is too light (about 1.7 : 1).
                prompt: Text("Deine Kleidung suchen").foregroundStyle(VColor.textSecondary)
            )
            .vFieldFont(VFont.body)
            .foregroundStyle(VColor.textPrimary)
            .focused($isSearchFocused)
            .submitLabel(.search)
            .autocorrectionDisabled()
            .accessibilityLabel("Teile suchen")
            if !filter.searchText.isEmpty {
                Button {
                    filter.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(VColor.textSecondary)
                        .frame(width: VSize.minTouchTarget, height: VSize.minTouchTarget)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Suche löschen")
            }
        }
        .padding(.leading, VSpacing.m)
        .padding(.trailing, filter.searchText.isEmpty ? VSpacing.m : 0)
        .frame(minHeight: VSize.buttonHeight)
        .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
                .strokeBorder(isSearchFocused ? VColor.actionPrimary : VColor.controlBorder, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .onTapGesture { isSearchFocused = true }
    }

    private var categoryChips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: VSpacing.s) {
                // No "Alle" chip (Figma): tapping the selected chip clears the filter.
                ForEach(ClothingCategory.chipOrder, id: \.self) { category in
                    CategoryChip(
                        LocalizedStringKey(category.pluralLabel),
                        systemImage: category.symbolName,
                        isSelected: filter.category == category
                    ) {
                        filter.category = filter.category == category ? nil : category
                    }
                }
            }
            .padding(.horizontal, VSpacing.page)
        }
        .scrollIndicators(.hidden)
        .padding(.horizontal, -VSpacing.page)
    }

    /// Scrolls sideways when both filters are set or the text is large.
    private var filterChips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: VSpacing.s) {
                FilterChip("Farbe", value: filter.colorFamily?.label, onClear: { filter.colorFamily = nil }) {
                    Picker("Farbe", selection: $filter.colorFamily) {
                        Text("Alle Farben").tag(ColorFamily?.none)
                        ForEach(ColorFamily.allCases) { family in
                            Text(family.label).tag(Optional(family))
                        }
                    }
                }
                FilterChip("Saison", value: filter.season?.label, onClear: { filter.season = nil }) {
                    Picker("Saison", selection: $filter.season) {
                        Text("Alle Saisons").tag(Season?.none)
                        ForEach(Season.allCases, id: \.self) { season in
                            Text(season.label).tag(Optional(season))
                        }
                    }
                }
            }
            .padding(.horizontal, VSpacing.page)
        }
        .scrollIndicators(.hidden)
        .padding(.horizontal, -VSpacing.page)
    }

    private var noResults: some View {
        VStack(alignment: .leading, spacing: VSpacing.m) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 28))
                .foregroundStyle(VColor.actionPrimary)
                .frame(width: 64, height: 64)
                .background(VColor.brandSubtle, in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: VSpacing.sm) {
                Text("Keine Teile gefunden.")
                    .vFont(VFont.cardTitle)
                    .foregroundStyle(VColor.textPrimary)
                Text(noResultsHint)
                    .vFont(VFont.body)
                    .foregroundStyle(VColor.textSecondary)
            }
            VButton("Filter zurücksetzen", kind: .secondary) {
                withVAnimation { filter.reset() }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// "Für „Gelb“ in Oberteile gibt es nichts. Probier einen anderen Filter oder setz alle zurück."
    private var noResultsHint: String {
        let query = filter.searchText.trimmingCharacters(in: .whitespaces)
        let terms = [query.isEmpty ? nil : query, filter.colorFamily?.label, filter.season?.label].compactMap { $0 }
        let hasFilter = filter.category != nil || filter.hasMenuFilters
        let tip = hasFilter ? "Probier einen anderen Filter oder setz alle zurück." : "Probier einen anderen Suchbegriff."
        switch (terms.isEmpty, filter.category) {
        case (false, let category?): return "Für „\(terms.joined(separator: ", "))“ in \(category.pluralLabel) gibt es nichts. \(tip)"
        case (false, nil): return "Für „\(terms.joined(separator: ", "))“ gibt es nichts. \(tip)"
        case (true, let category?): return "In \(category.pluralLabel) gibt es noch nichts. \(tip)"
        case (true, nil): return tip
        }
    }

    // MARK: - Debug helpers

    private func insertSamples() {
        withVAnimation {
            for item in ClothingItem.makeSamples() {
                modelContext.insert(item)
            }
        }
    }

    /// Deletes every item and its photo file.
    private func deleteAll() {
        justArchived = nil
        let fileNames = ((try? modelContext.fetch(FetchDescriptor<ClothingItem>())) ?? []).compactMap(\.imageFileName)
        withVAnimation {
            try? modelContext.delete(model: ClothingItem.self)
            try? modelContext.save()
        }
        ThumbnailCache.shared.removeAll()
        Task { try? await ImageStore.shared?.delete(fileNames) }
    }
}

#Preview("Light · gefüllt") {
    KleiderschrankView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.preview())
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
}

#Preview("Dark · gefüllt") {
    KleiderschrankView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.preview())
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
        .preferredColorScheme(.dark)
}

#Preview("Light · leer") {
    KleiderschrankView()
        .modelContainer(PreviewData.container(withSamples: false))
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.preview())
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
}

#Preview("Dark · leer") {
    KleiderschrankView()
        .modelContainer(PreviewData.container(withSamples: false))
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.preview())
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
        .preferredColorScheme(.dark)
}
