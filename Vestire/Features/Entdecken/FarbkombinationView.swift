import SwiftUI
import DesignSystem
import VestireCore

/// Farbkombination (Flow-19, E-01): one colour pair, why it works, and the outfit for it from the user's
/// own items. "Diese Kombination anziehen" records it like "Anziehen" on Heute (H-03).
struct FarbkombinationView: View {
    private let onShowToday: () -> Void

    @State private var model: FarbkombinationModel

    init(idea: ColorIdea, dependencies: Dependencies, onShowToday: @escaping () -> Void) {
        _model = State(initialValue: FarbkombinationModel(idea: idea, dependencies: dependencies))
        self.onShowToday = onShowToday
    }

    private var idea: ColorIdea { model.idea }

    var body: some View {
        let items = model.items
        let entry = model.entry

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
        .wearFailureAlert($model.wearFailure)
        .vHaptic(model.haptic)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Farbkombination")
                    .vFont(VFont.footnote.limited(to: 20))
                    .foregroundStyle(VColor.textSecondary)
            }
        }
        .fullScreenCover(isPresented: $model.showsWorn) {
            if let entry {
                WornView(
                    title: idea.title,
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
                VButton("Angezogen ✓", kind: .secondary) { model.showsWorn = true }
                    .accessibilityLabel("Outfit heute angezogen")
                    .accessibilityHint("Zeigt die Bestätigung mit der Option zum Rückgängigmachen.")
                VButton("Eintrag rückgängig machen", kind: .tertiary) { model.undo(entry) }
                    .accessibilityHint("Entfernt den heutigen Eintrag. Die Tragezähler werden zurückgesetzt.")
            } else {
                VButton("Diese Kombination anziehen") { model.wear(items) }
                    .disabled(!model.canWear(items))
                    .accessibilityHint("Speichert dieses Outfit als heute getragen.")
            }
        }
    }
}

private struct FarbkombinationPreview: View {
    var body: some View {
        DependenciesPreview(.preview(.winter)) { dependencies in
            let items = dependencies.wardrobe.activeItems.map(\.engineItem)
            let request = OutfitRequest(weather: WeatherContext(temperatureC: 18, isRaining: false))
            NavigationStack {
                if let idea = ColorIdea.ideas(from: items, type: .winter, request: request).first {
                    FarbkombinationView(idea: idea, dependencies: dependencies) {}
                }
            }
        }
    }
}

#Preview("Light") { FarbkombinationPreview() }
#Preview("Dark") { FarbkombinationPreview().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { FarbkombinationPreview().dynamicTypeSize(.accessibility5) }
