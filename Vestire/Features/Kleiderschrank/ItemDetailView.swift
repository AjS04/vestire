import SwiftUI
import DesignSystem
import VestireCore

/// Kleidungsdetail (Flow-16, K-07): one item with its wear history, colours and matching outfits.
/// No price or cost per wear on purpose.
struct ItemDetailView: View {
    /// Called after the user confirmed "Archivieren"; the wardrobe archives the item and offers the undo.
    private let onArchive: () -> Void

    @State private var model: ItemDetailModel
    @State private var isEditing = false
    @State private var confirmsArchive = false

    init(item: ClothingItem, dependencies: Dependencies, onArchive: @escaping () -> Void) {
        _model = State(initialValue: ItemDetailModel(item: item, dependencies: dependencies))
        self.onArchive = onArchive
    }

    private var item: ClothingItem { model.item }

    var body: some View {
        if model.isGone { deleted } else { details }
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
        let stats = model.stats
        let outfits = model.matchingOutfits

        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                image
                header
                VAdaptiveStack(spacing: VSpacing.m) {
                    StatCard(value: "\(stats.wearCount)×", label: "getragen")
                    StatCard(value: "\(outfits.count)", label: outfits.count == 1 ? "passendes Outfit" : "passende Outfits")
                }
                if let profile = model.profile { colors(profile) }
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
        .wearFailureAlert($model.wearFailure)
        .vHaptic(model.haptic)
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
        .sheet(isPresented: $isEditing) { EditItemView(item: item, wardrobe: model.dependencies.wardrobe) }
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
            if let details = item.traits.summary {
                Text(details)
                    .vFont(VFont.subheadline)
                    .foregroundStyle(VColor.textSecondary)
            }
            Text(Self.joined([ColorFamily(hex: item.colorHex)?.label, item.seasons.label]))
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
        }
    }

    // MARK: - Colours and outfits

    /// An item outside the palette gets an idea what to wear it with, never a judgement (#150).
    private func colors(_ profile: ColorProfile) -> some View {
        let note = ColorExplanation.item(hex: item.colorHex, type: profile.type)
        return section(note.title) {
            if let text = note.text {
                Text(text)
                    .vFont(VFont.subheadline)
                    .foregroundStyle(VColor.textPrimary)
            }
            NamedPaletteRow(colors: profile.type.palette)
        }
    }

    @ViewBuilder
    private func matchingOutfit(_ outfit: OutfitSuggestion?) -> some View {
        if let outfit {
            let items = model.clothing(of: outfit)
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
                VButton("Als getragen markieren", action: model.markWorn)
                    .accessibilityHint("Trägt dieses Teil für heute ein.")
            case .ownEntry(let logID):
                wornLabel
                VButton("Eintrag rückgängig machen", kind: .tertiary) { model.undo(logID) }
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
    var traits = GarmentTraits()

    var body: some View {
        DependenciesPreview(.preview(type, wardrobe: .init(samples: true, wornToday: true))) { dependencies in
            let item = dependencies.wardrobe.activeItems[index]
            NavigationStack {
                ItemDetailView(item: item, dependencies: dependencies) {}
            }
            .onAppear { item.traits = traits }
        }
    }
}

/// The item was never stored, which looks the same as deleted.
private struct DeletedItemPreview: View {
    var body: some View {
        DependenciesPreview(.preview(wardrobe: .init())) { dependencies in
            NavigationStack { ItemDetailView(item: ClothingItem.makeSamples()[0], dependencies: dependencies) {} }
        }
    }
}

private let previewTraits = GarmentTraits(kind: .pullover, neckline: .rollkragen, sleeve: .langarm)

#Preview("Light · Details") { ItemDetailPreview(type: .fruehling, index: 1, traits: previewTraits) }
#Preview("Dark · Details") { ItemDetailPreview(type: .fruehling, index: 1, traits: previewTraits).preferredColorScheme(.dark) }
#Preview("Light · andere Farbe") { ItemDetailPreview(type: .winter, index: 6) }
#Preview("Dark · andere Farbe") { ItemDetailPreview(type: .winter, index: 6).preferredColorScheme(.dark) }
#Preview("Light · gelöscht") { DeletedItemPreview() }
#Preview("Dark · gelöscht") { DeletedItemPreview().preferredColorScheme(.dark) }
#Preview("Dark · heute getragen") { ItemDetailPreview(type: .winter, index: 0).preferredColorScheme(.dark) }
#Preview("Light · Accessoire, große Schrift") { ItemDetailPreview(index: 11).dynamicTypeSize(.accessibility5) }
