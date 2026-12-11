import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Details form (K-03 · Flow-14): pre-filled from Vision, every field editable.
/// Name and category are required; brand and size are optional. No price field on purpose.
struct AddItemDetailsView: View {
    @Bindable var model: AddItemModel

    @Environment(\.modelContext) private var modelContext
    @FocusState private var focusedField: TextFieldID?

    private enum TextFieldID: Hashable { case name, brand, size }

    private let swatchColumns = [GridItem(.adaptive(minimum: VSize.minTouchTarget), spacing: VSpacing.s)]

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.l) {
                    preview

                    section("Name", field: .name) {
                        textField(
                            "z. B. Blaues T-Shirt",
                            text: Binding(get: { model.name }, set: { model.setName($0) }),
                            id: .name,
                            accessibilityLabel: "Name des Teils, Pflichtfeld"
                        )
                    }

                    section("Kategorie", field: .category) {
                        ScrollView(.horizontal) {
                            HStack(spacing: VSpacing.s) {
                                ForEach(ClothingCategory.allCases, id: \.self) { category in
                                    CategoryChip(LocalizedStringKey(category.label), systemImage: category.symbolName, isSelected: model.category == category) {
                                        model.select(category)
                                    }
                                }
                            }
                        }
                        .scrollIndicators(.hidden)
                    }

                    section("Hauptfarbe", field: .color) {
                        if let detected = model.suggestion.colorHex {
                            let family = ColorFamily(hex: detected)?.label ?? ""
                            HStack(spacing: VSpacing.s) {
                                swatch(hex: detected, label: "Erkannte Farbe, \(family)", isDetected: true)
                                Text("Erkannt: \(family)")
                                    .vFont(VFont.callout)
                                    .foregroundStyle(VColor.textPrimary)
                                    .accessibilityHidden(true)
                            }
                        }
                        LazyVGrid(columns: swatchColumns, alignment: .leading, spacing: VSpacing.s) {
                            ForEach(ColorFamily.allCases) { family in
                                swatch(hex: family.swatchHex, label: family.label, isDetected: false)
                            }
                        }
                    }

                    section("Saisons", field: .seasons) {
                        HStack(spacing: VSpacing.s) {
                            ForEach(Season.allCases, id: \.self) { season in
                                CategoryChip(LocalizedStringKey(season.label), isSelected: model.seasons.contains(season)) {
                                    model.toggle(season)
                                }
                            }
                        }
                    }

                    HStack(alignment: .top, spacing: VSpacing.m) {
                        section("Marke (optional)") {
                            textField("z. B. Levi's", text: $model.brand, id: .brand, accessibilityLabel: "Marke, optional")
                        }
                        section("Größe (optional)") {
                            textField("z. B. M", text: $model.size, id: .size, accessibilityLabel: "Größe, optional")
                        }
                        .frame(maxWidth: 120)
                    }
                    .id(TextFieldID.brand)
                }
                .padding(VSpacing.m)
            }
            .scrollDismissesKeyboard(.interactively)
            .onChange(of: focusedField) { _, field in
                // Brand and size sit at the bottom: keep them above the keyboard.
                guard field == .brand || field == .size else { return }
                Task {
                    try? await Task.sleep(for: .milliseconds(350))
                    withAnimation { proxy.scrollTo(TextFieldID.brand, anchor: .bottom) }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VButton("Speichern") {
                    focusedField = nil
                    Task { await model.save(in: modelContext) }
                }
                .disabled(!model.canSave)
                .accessibilityHint(model.saveHint)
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
    }

    // MARK: - Parts

    private var preview: some View {
        VStack(spacing: VSpacing.s) {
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
            if model.isAnalyzing {
                HStack(spacing: VSpacing.xs) {
                    ProgressView().controlSize(.small)
                    Text("Angaben werden vorgeschlagen …")
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private func section<Content: View>(
        _ title: LocalizedStringKey,
        field: AddItemModel.Field? = nil,
        @ViewBuilder content: () -> Content
    ) -> some View {
        let suggested = field.map(model.isSuggested) ?? false
        return VStack(alignment: .leading, spacing: VSpacing.s) {
            HStack(spacing: VSpacing.s) {
                Text(title)
                    .vFont(VFont.footnote.weight(.semibold))
                    .foregroundStyle(VColor.textSecondary)
                if suggested {
                    SuggestedBadge()
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)
            content()
        }
        .animation(.easeInOut(duration: 0.2), value: suggested)
    }

    private func textField(
        _ prompt: LocalizedStringKey,
        text: Binding<String>,
        id: TextFieldID,
        accessibilityLabel: String
    ) -> some View {
        TextField(prompt, text: text)
            .vFont(VFont.body)
            .foregroundStyle(VColor.textPrimary)
            .padding(.horizontal, VSpacing.m)
            .frame(minHeight: VSize.buttonHeight)
            .background(VColor.card, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: VRadius.input, style: .continuous)
                    .strokeBorder(focusedField == id ? VColor.actionPrimary : VColor.border, lineWidth: 1)
            }
            .focused($focusedField, equals: id)
            .submitLabel(.done)
            .accessibilityLabel(accessibilityLabel)
    }

    private func swatch(hex: String, label: String, isDetected: Bool) -> some View {
        let isSelected = model.colorHex == hex && (isDetected || model.colorHex != model.suggestion.colorHex)
        let color = (RGBColor(hex: hex) ?? RGBColor(red: 0.5, green: 0.5, blue: 0.5)).swiftUIColor
        return Button {
            model.selectColor(hex: hex)
        } label: {
            Circle()
                .fill(color)
                // textSecondary keeps black swatches visible in Dark and white ones in Light (≥ 3:1).
                .overlay { Circle().strokeBorder(VColor.textSecondary, lineWidth: 1) }
                .padding(VSpacing.xs)
                .overlay {
                    Circle().strokeBorder(isSelected ? VColor.actionPrimary : .clear, lineWidth: 2)
                }
                .frame(width: VSize.minTouchTarget, height: VSize.minTouchTarget)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Small "Vorgeschlagen" label next to a pre-filled field.
struct SuggestedBadge: View {
    var body: some View {
        Label("Vorgeschlagen", systemImage: "sparkles")
            .vFont(VFont.caption.weight(.medium))
            .foregroundStyle(VColor.actionPrimary)
            .padding(.horizontal, VSpacing.s)
            .padding(.vertical, 2)
            .background(VColor.brandSubtle, in: Capsule())
            .accessibilityLabel("vorgeschlagen")
    }
}

// MARK: - Previews

private let previewSuggestion = ItemSuggestion(category: .oberteil, colorHex: "#3D6297", seasons: Set(Season.allCases))

#Preview("Light · vorgeschlagen") {
    NavigationStack {
        AddItemDetailsView(model: .previewDetails(previewSuggestion))
    }
    .modelContainer(PreviewData.container(withSamples: false))
}

#Preview("Dark · vorgeschlagen") {
    NavigationStack {
        AddItemDetailsView(model: .previewDetails(previewSuggestion))
    }
    .modelContainer(PreviewData.container(withSamples: false))
    .preferredColorScheme(.dark)
}

#Preview("Light · ohne Vorschlag") {
    NavigationStack {
        AddItemDetailsView(model: .preview(.result))
    }
    .modelContainer(PreviewData.container(withSamples: false))
}

#Preview("Dark · ohne Vorschlag") {
    NavigationStack {
        AddItemDetailsView(model: .preview(.result))
    }
    .modelContainer(PreviewData.container(withSamples: false))
    .preferredColorScheme(.dark)
}

#Preview("Light · Badge", traits: .sizeThatFitsLayout) {
    SuggestedBadge().padding().background(VColor.background)
}

#Preview("Dark · Badge", traits: .sizeThatFitsLayout) {
    SuggestedBadge().padding().background(VColor.background).preferredColorScheme(.dark)
}
