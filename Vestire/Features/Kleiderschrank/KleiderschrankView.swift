import SwiftUI
import SwiftData
import DesignSystem
import VestireCore
import VestireServices

/// Kleiderschrank tab (Figma Flow-10, 10a, 10b).
/// Issues: K-05 (search & filter), K-06 (empty wardrobe).
struct KleiderschrankView: View {
    @Environment(\.modelContext) private var modelContext

    @Query(
        filter: #Predicate<ClothingItem> { !$0.isArchived },
        sort: \ClothingItem.createdAt,
        order: .reverse
    )
    private var items: [ClothingItem]

    @State private var filter = WardrobeFilter()
    @State private var isAddSheetPresented = false

    private var visibleItems: [ClothingItem] {
        items.filter(filter.matches)
    }

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: VSpacing.m)]

    var body: some View {
        NavigationStack {
            Group {
                if items.isEmpty {
                    emptyWardrobe
                } else {
                    wardrobe
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(VColor.background)
            .navigationTitle("Kleiderschrank")
            .toolbar { toolbarContent }
            .sheet(isPresented: $isAddSheetPresented) {
                AddItemFlowView()
            }
        }
    }

    // MARK: - States

    /// K-06 · Flow-10a
    private var emptyWardrobe: some View {
        VEmptyState(
            systemImage: "hanger",
            title: "Dein Schrank ist noch leer",
            message: "Fotografiere dein erstes Teil. Ab 3 Teilen schlägt Vestire dir Outfits vor."
        ) {
            VButton("Erstes Teil hinzufügen") { isAddSheetPresented = true }
            #if DEBUG
            VButton("Beispieldaten laden", kind: .tertiary) { insertSamples() }
            #endif
        }
    }

    /// K-05 · Flow-10 and 10b
    private var wardrobe: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                categoryChips

                Text(resultLine)
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textSecondary)
                    .padding(.horizontal, VSpacing.m)
                    .contentTransition(.numericText())

                if visibleItems.isEmpty {
                    VEmptyState(
                        systemImage: "magnifyingglass",
                        title: "Keine Teile gefunden",
                        message: "Probiere einen anderen Suchbegriff oder setze die Filter zurück."
                    ) {
                        VButton("Filter zurücksetzen", kind: .secondary) {
                            withAnimation { filter.reset() }
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, VSpacing.l)
                } else {
                    LazyVGrid(columns: columns, spacing: VSpacing.m) {
                        ForEach(visibleItems) { item in
                            ClothingTile(item: item)
                        }
                    }
                    .padding(.horizontal, VSpacing.m)
                }
            }
            .padding(.bottom, VSpacing.l)
            .animation(.easeOut(duration: 0.2), value: filter)
        }
        .searchable(text: $filter.searchText, prompt: "Teile suchen")
    }

    private var categoryChips: some View {
        ScrollView(.horizontal) {
            HStack(spacing: VSpacing.s) {
                // No "Alle" chip (Figma): tapping the selected chip clears the filter.
                ForEach(ClothingCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        LocalizedStringKey(category.pluralLabel),
                        systemImage: category.symbolName,
                        isSelected: filter.category == category
                    ) {
                        filter.category = filter.category == category ? nil : category
                    }
                }
            }
            .padding(.horizontal, VSpacing.m)
        }
        .scrollIndicators(.hidden)
    }

    private var resultLine: String {
        let count = WardrobeFilter.countLabel(visibleItems.count)
        guard filter.isActive else { return count }
        return "\(count) von \(items.count)"
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        if !items.isEmpty {
            ToolbarItem(placement: .topBarLeading) {
                filterMenu
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button("Teil hinzufügen", systemImage: "plus") {
                isAddSheetPresented = true
            }
        }
        #if DEBUG
        ToolbarItem(placement: .topBarTrailing) {
            Menu("Entwicklung", systemImage: "hammer") {
                Button("Beispieldaten einfügen", systemImage: "tray.and.arrow.down") { insertSamples() }
                Button("Alle Teile löschen", systemImage: "trash", role: .destructive) { deleteAll() }
            }
        }
        #endif
    }

    private var filterMenu: some View {
        Menu {
            Picker("Farbe", selection: $filter.colorFamily) {
                Text("Alle Farben").tag(ColorFamily?.none)
                ForEach(ColorFamily.allCases) { family in
                    Text(family.label).tag(Optional(family))
                }
            }
            .pickerStyle(.menu)

            Picker("Saison", selection: $filter.season) {
                Text("Alle Saisons").tag(Season?.none)
                ForEach(Season.allCases, id: \.self) { season in
                    Text(season.label).tag(Optional(season))
                }
            }
            .pickerStyle(.menu)

            if filter.hasMenuFilters {
                Divider()
                Button("Filter zurücksetzen", systemImage: "xmark.circle") {
                    filter.colorFamily = nil
                    filter.season = nil
                }
            }
        } label: {
            Label(
                "Filter",
                systemImage: filter.hasMenuFilters
                    ? "line.3.horizontal.decrease.circle.fill"
                    : "line.3.horizontal.decrease.circle"
            )
        }
    }

    // MARK: - Debug helpers

    private func insertSamples() {
        withAnimation {
            for item in ClothingItem.makeSamples() {
                modelContext.insert(item)
            }
        }
    }

    /// Deletes every item and its photo file.
    private func deleteAll() {
        let fileNames = ((try? modelContext.fetch(FetchDescriptor<ClothingItem>())) ?? []).compactMap(\.imageFileName)
        withAnimation {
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
}

#Preview("Dark · gefüllt") {
    KleiderschrankView()
        .modelContainer(PreviewData.container())
        .preferredColorScheme(.dark)
}

#Preview("Light · leer") {
    KleiderschrankView()
        .modelContainer(PreviewData.container(withSamples: false))
}

#Preview("Dark · leer") {
    KleiderschrankView()
        .modelContainer(PreviewData.container(withSamples: false))
        .preferredColorScheme(.dark)
}
