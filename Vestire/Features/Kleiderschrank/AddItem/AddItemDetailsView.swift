import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Details form (K-03 · Flow-14 "Fast im Schrank."): pre-filled from Vision, every field editable.
/// D4: list rows (Kategorie, Hauptfarbe, Marke, Größe, Saison) that open pickers.
/// Name and category are required; brand and size are optional. No price field on purpose.
/// The same form edits a stored item as "Teil bearbeiten" (K-08, see `EditItemView`).
struct AddItemDetailsView: View {
    @Bindable var model: AddItemModel
    /// Closes the whole add flow (the x of the pushed form).
    var onClose: () -> Void = {}

    @Environment(\.modelContext) private var modelContext
    @State private var picker: DetailPicker?
    @State private var isChangingPhoto = false
    @State private var confirmsRemovePhoto = false

    private var isEditing: Bool { model.editedItem != nil }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                Text(isEditing ? "Teil bearbeiten" : "Fast im Schrank.")
                    .vFont(VFont.screenTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)

                identity

                VFormInput(
                    "Name des Kleidungsstücks",
                    text: Binding(get: { model.name }, set: { model.setName($0) }),
                    prompt: "z. B. Blaues T-Shirt",
                    error: model.nameError,
                    isLoading: model.isRecognizing(.name),
                    // Long names wrap downwards at large text sizes instead of running off-screen.
                    maxLines: 3
                )
                .disabled(model.isSaving)

                VListGroup(cornerRadius: VRadius.image) {
                    VListRow("Kategorie", value: model.category?.pluralLabel ?? "Auswählen", isLoading: model.isRecognizing(.category)) { picker = .category }
                    VListRow("Hauptfarbe", value: ColorFamily(hex: model.colorHex)?.label ?? "Auswählen", isLoading: model.isRecognizing(.color)) { picker = .color }
                    VListRow("Marke", value: model.brand.isEmpty ? "Optional" : model.brand) { picker = .brand }
                    VListRow("Größe", value: model.size.isEmpty ? "Optional" : model.size) { picker = .size }
                    VListRow("Saison", value: seasonLabel, isLoading: model.isRecognizing(.seasons)) { picker = .seasons }
                }
                .disabled(model.isSaving)

                if let summary = model.saveSummary, model.nameError == nil || model.invalidFields != [.name] {
                    Label(summary, systemImage: "exclamationmark.circle")
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                if !isEditing {
                    Text("Alle Angaben sind später jederzeit änderbar.")
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                }
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.top, VSpacing.m)
            .padding(.bottom, VSpacing.xl)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(VColor.background)
        .vActionBar {
            VButton(isEditing ? "Änderungen speichern" : "Teil speichern", isLoading: model.isSaving) {
                Task {
                    if isEditing {
                        if await model.saveChanges(in: modelContext) { onClose() }
                    } else {
                        await model.save(in: modelContext)
                    }
                }
            }
            .disabled(!model.canSave)
            .accessibilityHint(model.saveHint)
        }
        .vOpaqueNavigationBar()
        .toolbar {
            // In manual mode the form is the flow's root, which already shows "Angaben".
            if !model.isManual {
                ToolbarItem(placement: .principal) {
                    Text("Angaben")
                        .vFont(VFont.footnote.limited(to: 20))
                        .foregroundStyle(VColor.textSecondary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Abbrechen", systemImage: "xmark", action: onClose)
                        .tint(VColor.textPrimary)
                        .accessibilityLabel(isEditing ? "Bearbeiten abbrechen" : "Teil hinzufügen abbrechen")
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $picker) { kind in
            DetailPickerSheet(model: model, kind: kind)
        }
        .sheet(isPresented: $isChangingPhoto) {
            AddItemFlowView(model: AddItemModel(onPhoto: { photo in
                model.replacePhoto(photo)
                isChangingPhoto = false
            }))
        }
        .vDialog(isPresented: $confirmsRemovePhoto) {
            VDialog(
                title: "Foto entfernen?",
                message: "Das Teil behält alle Angaben und zeigt danach seine Farbe, wie Teile ohne Foto.",
                note: "Das Foto wird beim Speichern von diesem iPhone gelöscht.",
                confirmLabel: "Foto entfernen",
                onConfirm: {
                    confirmsRemovePhoto = false
                    model.removePhoto()
                },
                onCancel: { confirmsRemovePhoto = false }
            )
        }
        .alert(
            "Speichern fehlgeschlagen",
            isPresented: Binding(get: { model.saveError != nil }, set: { if !$0 { model.saveError = nil } })
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(model.saveError ?? "")
        }
    }

    private var seasonLabel: String {
        model.seasons.isEmpty ? "Keine" : model.seasons.label
    }

    // MARK: - Identity row

    private var identity: some View {
        VAdaptiveStack(spacing: VSpacing.m) {
            thumbnail
                .frame(width: 96, height: 104)
                .clipShape(RoundedRectangle(cornerRadius: VRadius.image, style: .continuous))

            VStack(alignment: .leading, spacing: VSpacing.s) {
                Text(model.name.isEmpty ? "Neues Teil" : model.name)
                    .vFont(VFont.cardTitle)
                    .foregroundStyle(VColor.textPrimary)
                if isEditing {
                    VTextButton(model.hasPhoto ? "Foto ändern" : "Foto hinzufügen") { isChangingPhoto = true }
                    if model.hasPhoto {
                        VTextButton("Foto entfernen") { confirmsRemovePhoto = true }
                    }
                } else if model.isAnalyzing {
                    HStack(spacing: VSpacing.xs) {
                        ProgressView().controlSize(.small)
                        Text("Wird erkannt …")
                            .vFont(VFont.caption)
                            .foregroundStyle(VColor.textSecondary)
                    }
                } else if model.hasSuggestion {
                    Text("Automatisch erkannt")
                        .vFont(VFont.captionEmphasized.limited(to: 28))
                        .foregroundStyle(VColor.textPrimary)
                        .padding(.vertical, VSpacing.s)
                        .padding(.horizontal, VSpacing.sm)
                        .background(VColor.brandSubtle, in: Capsule())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        // Combined, the photo button would lose its own tap target.
        .accessibilityElement(children: isEditing ? .contain : .combine)
        .vAnimation(.easeOut(duration: 0.2), value: model.isAnalyzing)
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let photo = model.newPhoto {
            VColor.card.overlay {
                if photo.isCutout {
                    Image(uiImage: photo.image).resizable().scaledToFit().padding(VSpacing.s)
                } else {
                    Image(uiImage: photo.image).resizable().scaledToFill()
                }
            }
            .accessibilityElement()
            .accessibilityLabel("Neues Foto")
        } else if !model.removesPhoto, let fileName = model.editedItem?.imageFileName {
            ItemImage(fileName: fileName) { swatch }
                .accessibilityElement()
                .accessibilityLabel("Aktuelles Foto")
        } else if let image = model.previewImage {
            VColor.card.overlay {
                if model.savesOriginal {
                    Image(uiImage: image).resizable().scaledToFill()
                } else {
                    Image(uiImage: image).resizable().scaledToFit().padding(VSpacing.s)
                }
            }
            .accessibilityElement()
            .accessibilityLabel(model.savesOriginal ? "Originalfoto" : "Freigestelltes Teil")
        } else {
            swatch
        }
    }

    /// Item without a photo: garment colour + category symbol, like the wardrobe tile.
    private var swatch: some View {
        GarmentSwatch(colorHex: model.colorHex, symbolName: model.category?.symbolName ?? "tshirt", symbolSize: 32, cornerRadius: VRadius.image)
    }
}

// MARK: - Pickers

enum DetailPicker: String, Identifiable {
    case category, color, brand, size, seasons
    var id: String { rawValue }
}

/// One picker per row: chips for category/season, swatches for colour, a text field for brand/size.
struct DetailPickerSheet: View {
    @Bindable var model: AddItemModel
    let kind: DetailPicker

    @Environment(\.dismiss) private var dismiss
    @FocusState private var isFocused: Bool

    private let chipColumns = [GridItem(.adaptive(minimum: 140), spacing: VSpacing.s)]
    private let swatchColumns = [GridItem(.adaptive(minimum: VSize.minTouchTarget), spacing: VSpacing.s)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.m) {
                    if let field, model.isSuggested(field) {
                        SuggestedBadge()
                    }
                    content
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.vertical, VSpacing.m)
            }
            .background(VColor.background)
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Fertig") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .onAppear { if kind == .brand || kind == .size { isFocused = true } }
    }

    private var title: String {
        switch kind {
        case .category: "Kategorie"
        case .color: "Hauptfarbe"
        case .brand: "Marke"
        case .size: "Größe"
        case .seasons: "Saison"
        }
    }

    private var field: AddItemModel.Field? {
        switch kind {
        case .category: .category
        case .color: .color
        case .seasons: .seasons
        case .brand, .size: nil
        }
    }

    @ViewBuilder
    private var content: some View {
        switch kind {
        case .category:
            LazyVGrid(columns: chipColumns, alignment: .leading, spacing: VSpacing.s) {
                ForEach(ClothingCategory.chipOrder, id: \.self) { category in
                    CategoryChip(LocalizedStringKey(category.pluralLabel), systemImage: category.symbolName, isSelected: model.category == category) {
                        model.select(category)
                        dismiss()
                    }
                }
            }
        case .color:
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
        case .brand:
            VFormInput("Marke (optional)", text: $model.brand, prompt: "z. B. Levi's", error: model.brandError)
                .focused($isFocused)
                .submitLabel(.done)
                .onSubmit { dismiss() }
        case .size:
            VFormInput("Größe (optional)", text: $model.size, prompt: "z. B. M", error: model.sizeError)
                .focused($isFocused)
                .submitLabel(.done)
                .onSubmit { dismiss() }
        case .seasons:
            LazyVGrid(columns: chipColumns, alignment: .leading, spacing: VSpacing.s) {
                ForEach(Season.allCases, id: \.self) { season in
                    CategoryChip(LocalizedStringKey(season.label), isSelected: model.seasons.contains(season)) {
                        model.toggle(season)
                    }
                }
            }
            if let error = model.seasonsError {
                Label(error, systemImage: "exclamationmark.circle")
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.updatesFrequently)
            }
        }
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
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Small "Vorgeschlagen" label in a picker whose value was pre-filled.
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

#Preview("Light · Farbe") {
    DetailPickerSheet(model: .previewDetails(previewSuggestion), kind: .color)
}

#Preview("Dark · Farbe") {
    DetailPickerSheet(model: .previewDetails(previewSuggestion), kind: .color)
        .preferredColorScheme(.dark)
}
