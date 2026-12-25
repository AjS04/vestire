import SwiftUI
import DesignSystem
import VestireCore

/// Outfitdetail (Flow-17, H-05): the items of one outfit, why the colours go together, and the
/// actions "Anderes Outfit" and "Angezogen". Opened from Heute and from Kleidungsdetail.
struct OutfitDetailView: View {
    private let onShowToday: () -> Void

    @State private var model: OutfitDetailModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(itemIDs: [UUID], dependencies: Dependencies, onShowToday: @escaping () -> Void) {
        _model = State(initialValue: OutfitDetailModel(itemIDs: itemIDs, dependencies: dependencies))
        self.onShowToday = onShowToday
    }

    var body: some View {
        let content = model.content
        let items = content.items

        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                FlatLay(items: items, height: 224, cornerRadius: VRadius.card, surface: VColor.card)
                VStack(alignment: .leading, spacing: VSpacing.s) {
                    Text(content.outfit.title)
                        .vFont(VFont.detailTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(subtitle(items.count, wasWornBefore: content.wasWornBefore))
                        .vFont(VFont.subheadline)
                        .foregroundStyle(VColor.textSecondary)
                }
                section(items.count == 1 ? "Dieses Teil ist dabei" : "Diese \(items.count) Teile sind dabei") {
                    thumbnails(items)
                    accessoryButton(content.accessoryChange)
                }
                harmony(content.harmony)
                suitability(content.facts)
                WeatherCard(status: model.weather.displayStatus, placeName: model.weather.placeName)
                if let event = model.occasionEvent {
                    AppointmentRow(event)
                }
                if let profile = model.profile {
                    section("Deine Farben") { NamedPaletteRow(colors: profile.type.palette) }
                }
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.s)
            .padding(.bottom, VSpacing.xl)
        }
        .background(VColor.background)
        .safeAreaInset(edge: .bottom, spacing: 0) { actionBar(content) }
        .navigationBarTitleDisplayMode(.inline)
        .vOpaqueNavigationBar()
        .wearFailureAlert($model.wearFailure)
        .vHaptic(model.haptic)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Outfitdetail")
                    .vFont(VFont.footnote.limited(to: 20))
                    .foregroundStyle(VColor.textSecondary)
            }
            ToolbarItem(placement: .topBarTrailing) { ShareOutfitButton(items: items) }
        }
        .fullScreenCover(isPresented: $model.showsWorn) {
            if let entry = content.entry {
                WornView(
                    title: content.outfit.title,
                    items: items,
                    onDone: {
                        model.showsWorn = false
                        onShowToday()
                    },
                    onUndo: { model.undo(entry) }
                )
            }
        }
    }

    // MARK: - Content

    private func subtitle(_ count: Int, wasWornBefore: Bool) -> String {
        (count == 1 ? "1 vertrautes Teil. " : "\(count) vertraute Teile. ")
            + (wasWornBefore ? "Eine bewährte Kombination." : "Eine frische Kombination.")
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

    /// The accessory is only an offer: taken off, it stays off for today.
    @ViewBuilder
    private func accessoryButton(_ change: OutfitDetailModel.AccessoryChange?) -> some View {
        switch change {
        case .takeOff(let accessory):
            VTextButton("Ohne Accessoire") { model.change(.takeOff(accessory)) }
                .accessibilityHint("Lässt \(accessory.name) für heute weg.")
        case .putBack(let accessory):
            VTextButton("Mit Accessoire") { model.change(.putBack(accessory)) }
                .accessibilityHint("Nimmt \(accessory.name) wieder dazu.")
        case nil: EmptyView()
        }
    }

    private func harmony(_ harmony: ColorHarmony) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text(harmony.title)
                .vFont(VFont.bodyEmphasized)
            if !harmony.text.isEmpty {
                Text(harmony.text)
                    .vFont(VFont.subheadline)
            }
        }
        .foregroundStyle(VColor.textPrimary)
        .padding(VSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(VColor.brandSubtle, in: RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func suitability(_ facts: [String]) -> some View {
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
    private func actionBar(_ content: OutfitDetailModel.Content) -> some View {
        if let entry = content.entry {
            VActionBar {
                VButton("Angezogen ✓", kind: .secondary) { model.showsWorn = true }
                    .accessibilityLabel("Outfit heute angezogen")
                    .accessibilityHint("Zeigt die Bestätigung mit der Option zum Rückgängigmachen.")
                VButton("Eintrag rückgängig machen", kind: .tertiary) { model.undo(entry) }
                    .accessibilityHint("Entfernt den heutigen Eintrag. Die Tragezähler werden zurückgesetzt.")
            }
        } else {
            VActionBar(.horizontal) {
                if content.offersOtherOutfits {
                    NavigationLink("Anderes Outfit", value: DetailRoute.otherOutfits(model.itemIDs))
                        .buttonStyle(VButtonStyle(kind: .secondary))
                }
                VButton("Angezogen") { model.wear(content) }
                    .disabled(!content.canWear)
                    .accessibilityHint("Speichert dieses Outfit als heute getragen.")
            }
        }
    }
}

private struct OutfitDetailPreview: View {
    var type: ColorType?

    var body: some View {
        DependenciesPreview(.preview(type, calendar: .previewConnected())) { dependencies in
            let items = dependencies.wardrobe.activeItems
            NavigationStack {
                OutfitDetailView(itemIDs: [1, 3, 7, 9].map { items[$0].id }, dependencies: dependencies) {}
            }
        }
    }
}

#Preview("Light") { OutfitDetailPreview(type: .winter) }
#Preview("Dark") { OutfitDetailPreview(type: .fruehling).preferredColorScheme(.dark) }
#Preview("Light · ohne Profil, große Schrift") { OutfitDetailPreview().dynamicTypeSize(.accessibility5) }
