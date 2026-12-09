import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Step 5 · Minimal details. Temporary until K-03 (#15) pre-fills category and colour with Vision.
struct AddItemDetailsView: View {
    @Bindable var model: AddItemModel
    let onSaved: () -> Void

    @Environment(\.modelContext) private var modelContext
    @FocusState private var nameFocused: Bool

    private let swatchColumns = [GridItem(.adaptive(minimum: 44), spacing: VSpacing.s)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.l) {
                preview

                section("Name") {
                    TextField("z. B. Blaues T-Shirt", text: $model.name)
                        .font(VFont.body)
                        .foregroundStyle(VColor.textPrimary)
                        .padding(.horizontal, VSpacing.m)
                        .frame(minHeight: VSize.buttonHeight)
                        .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
                                .strokeBorder(nameFocused ? VColor.actionPrimary : VColor.border, lineWidth: 1)
                        }
                        .focused($nameFocused)
                        .submitLabel(.done)
                        .accessibilityLabel("Name des Teils")
                }

                section("Kategorie") {
                    ScrollView(.horizontal) {
                        HStack(spacing: VSpacing.s) {
                            ForEach(ClothingCategory.allCases, id: \.self) { category in
                                FilterChip(LocalizedStringKey(category.label), isSelected: model.category == category) {
                                    model.category = category
                                }
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }

                section("Farbe") {
                    LazyVGrid(columns: swatchColumns, alignment: .leading, spacing: VSpacing.s) {
                        ForEach(ColorFamily.allCases) { family in
                            swatch(family)
                        }
                    }
                }

                section("Saisons") {
                    HStack(spacing: VSpacing.s) {
                        ForEach(Season.allCases, id: \.self) { season in
                            FilterChip(LocalizedStringKey(season.label), isSelected: model.seasons.contains(season)) {
                                model.toggle(season)
                            }
                        }
                    }
                }
            }
            .padding(VSpacing.m)
        }
        .scrollDismissesKeyboard(.interactively)
        .safeAreaInset(edge: .bottom) {
            VButton("Speichern") {
                Task {
                    if await model.save(in: modelContext) {
                        onSaved()
                    }
                }
            }
            .disabled(!model.canSave)
            .accessibilityHint(model.trimmedName.isEmpty ? "Gib zuerst einen Namen ein" : "")
            .padding(VSpacing.m)
            .background(VColor.background)
        }
        .background(VColor.background)
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            "Speichern fehlgeschlagen",
            isPresented: Binding(get: { model.saveError != nil }, set: { if !$0 { model.saveError = nil } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(model.saveError ?? "")
        }
    }

    private var preview: some View {
        HStack {
            Spacer()
            if let image = model.previewImage {
                VColor.card
                    .frame(width: 140, height: 140)
                    .overlay {
                        if model.savesOriginal {
                            Image(uiImage: image).resizable().scaledToFill()
                        } else {
                            Image(uiImage: image).resizable().scaledToFit().padding(VSpacing.s)
                        }
                    }
                    .clipShape(RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
                            .strokeBorder(VColor.border, lineWidth: 1)
                    }
                    .accessibilityLabel(model.savesOriginal ? "Originalfoto" : "Freigestelltes Teil")
            }
            Spacer()
        }
    }

    private func section<Content: View>(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text(title)
                .font(VFont.footnote.weight(.semibold))
                .foregroundStyle(VColor.textSecondary)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func swatch(_ family: ColorFamily) -> some View {
        let isSelected = model.colorFamily == family
        let color = (RGBColor(hex: family.swatchHex) ?? RGBColor(red: 0.5, green: 0.5, blue: 0.5)).swiftUIColor
        return Button {
            model.colorFamily = family
        } label: {
            Circle()
                .fill(color)
                .overlay { Circle().strokeBorder(VColor.border, lineWidth: 1) }
                .padding(VSpacing.xs)
                .overlay {
                    Circle().strokeBorder(isSelected ? VColor.actionPrimary : .clear, lineWidth: 2)
                }
                .frame(width: VSize.minTouchTarget, height: VSize.minTouchTarget)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(family.label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview("Light") {
    NavigationStack {
        AddItemDetailsView(model: .preview(.result)) {}
    }
    .modelContainer(PreviewData.container(withSamples: false))
}

#Preview("Dark") {
    NavigationStack {
        AddItemDetailsView(model: .preview(.result)) {}
    }
    .modelContainer(PreviewData.container(withSamples: false))
    .preferredColorScheme(.dark)
}
