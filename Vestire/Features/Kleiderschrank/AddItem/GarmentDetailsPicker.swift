import SwiftUI
import DesignSystem
import VestireCore

/// Sheet of the "Details" row: chips for Art, Ausschnitt, Ärmel and Länge, only what the category has (#151).
/// Everything is optional, and tapping a selected chip clears it.
struct GarmentDetailsPicker: View {
    let model: AddItemModel

    private var garment: GarmentChoices { model.garment }

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.l) {
            Text("Alles freiwillig. Was du angibst, hilft beim Suchen und bei passenden Vorschlägen.")
                .vFont(VFont.subheadline)
                .foregroundStyle(VColor.textSecondary)
            if let category = garment.category {
                group("Art", .kind, ClothingKind.options(for: category), garment.traits.kind) { model.toggle($0) }
                group("Ausschnitt", .neckline, Neckline.options(for: category), garment.traits.neckline) { model.toggle($0) }
                group("Ärmel", .sleeve, SleeveLength.options(for: category), garment.traits.sleeve) { model.toggle($0) }
                group("Länge", .length, GarmentLength.options(for: category), garment.traits.length) { model.toggle($0) }
            } else {
                // Which details there are depends on the category, so it can be chosen right here.
                section("Wähle zuerst eine Kategorie.", isSuggested: false) {
                    CategoryChips(selected: nil) { model.select($0) }
                }
            }
        }
    }

    @ViewBuilder
    private func group<Detail: GarmentDetail>(
        _ title: String, _ field: GarmentChoices.Field, _ options: [Detail], _ selected: Detail?, onTap: @escaping (Detail) -> Void
    ) -> some View {
        if !options.isEmpty {
            section(title, isSuggested: garment.isSuggested(field)) {
                ChipGrid {
                    ForEach(options, id: \.self) { option in
                        CategoryChip(LocalizedStringKey(option.label), isSelected: option == selected) { onTap(option) }
                    }
                }
            }
        }
    }

    private func section<Content: View>(
        _ title: String, isSuggested: Bool, @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            VAdaptiveStack(spacing: VSpacing.s) {
                Text(title)
                    .vFont(VFont.sectionHeader)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                if isSuggested { SuggestedBadge() }
            }
            content()
        }
    }
}

/// Chips in columns as wide as the longest word needs: two at the default text size, one at large sizes.
struct ChipGrid<Content: View>: View {
    @ScaledMetric(relativeTo: .subheadline) private var chipWidth: CGFloat = 140
    @ViewBuilder let content: Content

    var body: some View {
        // At most 280, so a column always fits on the smallest iPhone.
        LazyVGrid(
            columns: [GridItem(.adaptive(minimum: min(chipWidth, 280)), spacing: VSpacing.s)], alignment: .leading, spacing: VSpacing.s
        ) { content }
    }
}

/// The seven categories, for the rows "Kategorie" and "Details".
struct CategoryChips: View {
    let selected: ClothingCategory?
    let onTap: (ClothingCategory) -> Void

    var body: some View {
        ChipGrid {
            ForEach(ClothingCategory.chipOrder, id: \.self) { category in
                CategoryChip(LocalizedStringKey(category.pluralLabel), systemImage: category.symbolName, isSelected: selected == category) {
                    onTap(category)
                }
            }
        }
    }
}

// MARK: - Previews

private struct GarmentDetailsPreview: View {
    var body: some View {
        DetailPickerSheet(model: .previewGarment, kind: .details)
    }
}

#Preview("Light") { GarmentDetailsPreview() }
#Preview("Dark") { GarmentDetailsPreview().preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { GarmentDetailsPreview().dynamicTypeSize(.accessibility5) }
#Preview("Light · ohne Kategorie") { DetailPickerSheet(model: .previewDetails(ItemSuggestion()), kind: .details) }
