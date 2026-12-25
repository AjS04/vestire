import SwiftUI
import DesignSystem
import VestireCore

/// Kleiderschrank tab (Figma Flow-10, 10a, 10b).
/// Issues: K-05 (search & filter), K-06 (empty wardrobe), K-07 (tap a tile → Kleidungsdetail), K-09 (Archiv).
struct KleiderschrankView: View {
    /// After choosing or wearing an outfit from Outfitdetail.
    private let onOpenToday: () -> Void

    @State private var model: KleiderschrankModel
    @State private var addStart: AddItemStart?
    @FocusState private var isSearchFocused: Bool

    init(dependencies: Dependencies, onOpenToday: @escaping () -> Void = {}) {
        _model = State(initialValue: KleiderschrankModel(dependencies))
        self.onOpenToday = onOpenToday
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
        NavigationStack(path: $model.path) {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.m) {
                    VStack(alignment: .leading, spacing: VSpacing.m) {
                        VPageHeader("vestire", style: .wordmark) {
                            moreMenu
                        }
                        VPageHeader("Kleiderschrank", subtitle: model.subtitle) {
                            VIconButton(.add, accessibilityLabel: "Teil hinzufügen", isProminent: true) { addStart = .options }
                        }
                    }

                    if model.items.isEmpty {
                        emptyWardrobe
                    } else {
                        wardrobe
                    }
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.bottom, VSpacing.xl)
                .vAnimation(.easeOut(duration: 0.2), value: model.filter)
            }
            .scrollDismissesKeyboard(.immediately)
            .background(VColor.background)
            .vHidesNavigationBar()
            .safeAreaInset(edge: .bottom, spacing: 0) { ArchivedToast(justArchived: model.justArchived, onUndo: model.undoArchive) }
            .vHaptic(model.haptic)
            .sheet(item: $addStart) { start in
                AddItemFlowView(wardrobe: model.dependencies.wardrobe, start: start)
            }
            .detailDestinations(model.dependencies, onArchive: model.archive, onShowToday: {
                model.showGrid()
                onOpenToday()
            })
        }
    }

    /// "Archiv (n)", hidden while nothing is archived.
    @ViewBuilder
    private var moreMenu: some View {
        #if DEBUG
        let isVisible = true
        #else
        let isVisible = model.archivedCount > 0
        #endif
        if isVisible {
            VIconMenu(.more, accessibilityLabel: "Mehr") {
                if model.archivedCount > 0 {
                    Button("Archiv (\(model.archivedCount))", systemImage: "archivebox") { model.openArchive() }
                }
                #if DEBUG
                Section("Entwicklung") {
                    Button("Beispieldaten einfügen", systemImage: "tray.and.arrow.down") { insertSamples() }
                    Button("Alle Teile löschen", systemImage: "trash", role: .destructive) { Task { await model.deleteAll() } }
                }
                #endif
            }
        } else {
            // Same width as the menu, so the context line keeps its place.
            Color.clear.frame(width: VSize.buttonHeight, height: 1).accessibilityHidden(true)
        }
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
                Text("Ab \(OutfitEngine.minimumWardrobeCount) Teilen schlägt Vestire dir Outfits vor.")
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

        if model.visibleItems.isEmpty {
            noResults
        } else {
            Text(model.filter.isActive ? "Ergebnisse" : "Zuletzt hinzugefügt")
                .vFont(VFont.sectionHeader)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)

            let counts = model.wearCounts
            LazyVGrid(columns: columns, spacing: VSpacing.m) {
                ForEach(model.visibleItems) { item in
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
                text: $model.filter.searchText,
                // The system placeholder colour is too light (about 1.7 : 1).
                prompt: Text("Deine Kleidung suchen").foregroundStyle(VColor.textSecondary)
            )
            .vFieldFont(VFont.body)
            .foregroundStyle(VColor.textPrimary)
            .focused($isSearchFocused)
            .submitLabel(.search)
            .autocorrectionDisabled()
            .accessibilityLabel("Teile suchen")
            if !model.filter.searchText.isEmpty {
                Button {
                    model.filter.searchText = ""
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
        .padding(.trailing, model.filter.searchText.isEmpty ? VSpacing.m : 0)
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
                        isSelected: model.filter.category == category
                    ) {
                        model.filter.category = model.filter.category == category ? nil : category
                    }
                }
            }
            .padding(.horizontal, VSpacing.page)
        }
        .scrollIndicators(.hidden)
        .padding(.horizontal, -VSpacing.page)
    }

    /// "Art" only for a selected category, whose kinds it offers (#151).
    /// Scrolls sideways when several filters are set or the text is large.
    private var filterChips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: VSpacing.s) {
                if let category = model.filter.category {
                    FilterChip("Art", value: model.filter.kind?.label, onClear: { model.filter.kind = nil }) {
                        Picker("Art", selection: $model.filter.kind) {
                            Text("Alle Arten").tag(ClothingKind?.none)
                            ForEach(ClothingKind.options(for: category), id: \.self) { kind in
                                Text(kind.label).tag(Optional(kind))
                            }
                        }
                    }
                }
                FilterChip("Farbe", value: model.filter.colorFamily?.label, onClear: { model.filter.colorFamily = nil }) {
                    Picker("Farbe", selection: $model.filter.colorFamily) {
                        Text("Alle Farben").tag(ColorFamily?.none)
                        ForEach(ColorFamily.allCases) { family in
                            Text(family.label).tag(Optional(family))
                        }
                    }
                }
                FilterChip("Saison", value: model.filter.season?.label, onClear: { model.filter.season = nil }) {
                    Picker("Saison", selection: $model.filter.season) {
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
                Text(model.noResultsHint)
                    .vFont(VFont.body)
                    .foregroundStyle(VColor.textSecondary)
            }
            VButton("Filter zurücksetzen", kind: .secondary) {
                withVAnimation { model.filter.reset() }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Debug helpers

    #if DEBUG
    private func insertSamples() {
        Task { await model.insertSamples() }
    }
    #endif
}

#Preview("Light · gefüllt") {
    DependenciesPreview(.preview(.fruehling)) { KleiderschrankView(dependencies: $0) }
}

#Preview("Dark · gefüllt") {
    DependenciesPreview(.preview(.fruehling)) { KleiderschrankView(dependencies: $0) }
        .preferredColorScheme(.dark)
}

#Preview("Light · leer") {
    DependenciesPreview(.preview(.fruehling, wardrobe: .init())) { KleiderschrankView(dependencies: $0) }
}

#Preview("Dark · leer") {
    DependenciesPreview(.preview(.fruehling, wardrobe: .init())) { KleiderschrankView(dependencies: $0) }
        .preferredColorScheme(.dark)
}
