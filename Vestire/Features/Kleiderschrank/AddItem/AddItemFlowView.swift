import SwiftUI
import PhotosUI
import DesignSystem
import VestireCore
import VestireServices

/// Where the add flow starts: the option sheet (Flow-12) or straight into a source.
enum AddItemStart: Identifiable, Hashable {
    case options, camera, library

    var id: Self { self }
}

/// "Teile hinzufügen": options (Flow-12) → cut-out (13 / 13a) → details (14) → saved (15).
/// Starts as a compact sheet with the three options and grows to full height once a photo is chosen.
/// Several photos go through it one after the other; closing early asks first (#153).
struct AddItemFlowView: View {
    @State private var model: AddItemModel
    @State private var librarySelection: [PhotosPickerItem] = []
    @State private var didStart = false
    @State private var confirmsClosing = false
    /// Text of the options sheet grows with Dynamic Type; 1 at the default size.
    @ScaledMetric(relativeTo: .callout) private var textScale: CGFloat = 1
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    private let start: AddItemStart
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    init(wardrobe: any WardrobeRepository, start: AddItemStart = .options) {
        self.init(model: AddItemModel(wardrobe: wardrobe), start: start)
    }

    init(model: AddItemModel, start: AddItemStart = .options) {
        _model = State(initialValue: model)
        self.start = start
    }

    private var showsOptions: Bool { model.phase == .source && !model.showsDetails && !model.isManual }

    var body: some View {
        NavigationStack {
            Group {
                switch model.phase {
                case .source:
                    // "Manuell hinzufügen" swaps the form in place: pushing it from the small
                    // options sheet keeps the sheet at the options height.
                    if model.isManual {
                        AddItemDetailsView(model: model)
                    } else {
                        AddItemOptionsView(model: model) { dismiss() }
                    }
                case .processing:
                    CutoutProcessingView(model: model)
                case .result:
                    CutoutResultView(model: model)
                case .failure:
                    CutoutFailureView(model: model)
                case .unreadable:
                    PhotoUnreadableView(model: model, onClose: close)
                case .saved:
                    ItemSavedView(model: model, onClose: close)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(showsOptions ? VColor.card : VColor.background)
            .vAnimation(.easeInOut(duration: 0.25), value: model.phase)
            .vOpaqueNavigationBar()
            .toolbar {
                if !showsOptions {
                    ToolbarItem(placement: .principal) {
                        Text(model.barTitle(navigationTitle))
                            .vFont(VFont.footnote.limited(to: 20))
                            .foregroundStyle(VColor.textSecondary)
                    }
                    // In a series back would lose the other photos, so there is only the x, which asks.
                    if !model.isInSeries || model.phase == .saved {
                        ToolbarItem(placement: .topBarLeading) {
                            Button("Zurück", systemImage: "chevron.left", action: goBack)
                                .tint(VColor.textPrimary)
                        }
                    }
                    if model.phase != .saved {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button("Abbrechen", systemImage: "xmark", action: close)
                                .tint(VColor.textPrimary)
                                .accessibilityLabel(model.isPhotoOnly ? "Foto ändern abbrechen" : "Teil hinzufügen abbrechen")
                        }
                    }
                }
            }
            .toolbar(showsOptions ? .hidden : .visible, for: .navigationBar)
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $model.showsDetails) {
                AddItemDetailsView(model: model, onClose: close)
            }
        }
        .presentationDetents(showsOptions && !dynamicTypeSize.isAccessibilitySize ? [.height(optionsHeight)] : [.large])
        .presentationDragIndicator(showsOptions ? .visible : .hidden)
        .presentationBackground(showsOptions ? VColor.card : VColor.background)
        .presentationCornerRadius(VRadius.sheet)
        .photosPicker(
            isPresented: $model.isLibraryPresented, selection: $librarySelection,
            maxSelectionCount: model.photoLimit, selectionBehavior: .ordered, matching: .images
        )
        .onChange(of: librarySelection) { _, items in
            guard !items.isEmpty else { return }
            librarySelection = []
            model.choose(items.map { item in
                AddItemModel.PhotoFile { try? await item.loadTransferable(type: Data.self) }
            })
        }
        .fullScreenCover(isPresented: $model.isCameraPresented) {
            CameraPicker { data in model.process(data) }
                .ignoresSafeArea()
        }
        .alert("Die Kamera ist aus.", isPresented: $model.isCameraDenied) {
            Button("In Einstellungen erlauben") {
                if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
            }
            Button("Aus Fotos wählen") { model.chooseFromLibrary() }
            Button("Abbrechen", role: .cancel) {}
        } message: {
            Text("Erlaube die Kamera in den iOS-Einstellungen oder wähle ein Foto aus deiner Mediathek.")
        }
        .vDialog(isPresented: $confirmsClosing) {
            VDialog(
                title: model.series?.closingQuestion ?? "",
                message: "Die Fotos bleiben in deiner Mediathek.",
                confirmLabel: "Beenden",
                cancelLabel: "Weitermachen",
                onConfirm: {
                    confirmsClosing = false
                    leave()
                },
                onCancel: { confirmsClosing = false }
            )
        }
        .onChange(of: model.isFinished) { _, isFinished in
            if isFinished { leave() }
        }
        .interactiveDismissDisabled(!showsOptions && (model.phase != .saved || model.series?.closingQuestion != nil))
        .onAppear {
            guard !didStart else { return }
            didStart = true
            switch start {
            case .options: break
            case .camera: model.isCameraAvailable ? model.takePhoto() : model.chooseFromLibrary()
            case .library: model.chooseFromLibrary()
            }
        }
    }

    /// Height that hugs the options (Flow-12): paddings, gaps and 24 pt padding per row plus the text lines.
    /// Calculated, not measured: changing the detent while the sheet opens makes it jump to full height.
    private var optionsHeight: CGFloat {
        var rows: CGFloat = 1
        if model.isCameraAvailable { rows += 1 }
        if !model.isPhotoOnly { rows += 1 }
        #if DEBUG
        rows += model.isPhotoOnly ? 1 : 2
        #endif
        return 60 + 25 * rows + (72 + 40 * rows) * textScale
    }

    /// Back to the options; after saving the item is done, so back leads to the Kleiderschrank.
    private func goBack() {
        if model.phase == .saved { close() } else { model.cancelProcessing() }
    }

    /// Asks first while photos of a series are open.
    private func close() {
        if model.series?.closingQuestion == nil { leave() } else { confirmsClosing = true }
    }

    private func leave() {
        if model.phase != .saved { model.cancelProcessing() }
        dismiss()
    }

    private var navigationTitle: String {
        switch model.phase {
        case .processing, .result, .failure, .unreadable: "Freistellen"
        case .source: "Angaben"
        case .saved: "Gespeichert"
        }
    }
}

// MARK: - Flow-12 · Options

struct AddItemOptionsView: View {
    let model: AddItemModel
    let onClose: () -> Void

    var body: some View {
        ScrollView {
            content
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: VSpacing.m) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: VSpacing.xs) {
                    Text(model.isPhotoOnly ? "Foto ändern" : "Teile hinzufügen")
                        .vFont(VFont.sheetTitle)
                        .foregroundStyle(VColor.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(model.isPhotoOnly ? "Das neue Foto ersetzt das alte beim Speichern." : "Ein Foto pro Teil reicht.")
                        .vFont(VFont.subheadline)
                        .foregroundStyle(VColor.textSecondary)
                }
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(VColor.textPrimary)
                        .frame(width: VSize.minTouchTarget, height: VSize.minTouchTarget)
                        .background(VColor.background, in: Circle())
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Schließen")
            }

            VListGroup(bordered: true) {
                if model.isCameraAvailable {
                    option("camera", "Foto aufnehmen", "Ein Teil, direkt mit der Kamera") { model.takePhoto() }
                }
                option(
                    "photo", "Aus Fotos wählen",
                    model.isPhotoOnly ? "Ein Foto aus deiner Mediathek" : "Bis zu \(PhotoSeries.limit) aus deiner Mediathek"
                ) { model.chooseFromLibrary() }
                if !model.isPhotoOnly {
                    option("pencil", "Manuell hinzufügen", "Ohne Foto, nur Name und Kategorie") { model.startManual() }
                }
                #if DEBUG
                option("ladybug", "Beispielfoto verwenden", "Nur in Entwicklungs-Builds") { model.processSamplePhoto() }
                if !model.isPhotoOnly {
                    option("ladybug", "Drei Beispielfotos verwenden", "Nur in Entwicklungs-Builds") { model.processSamplePhotos() }
                }
                #endif
            }

            Label("Vestire liest nur die Fotos, die du auswählst.", systemImage: "lock")
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
                .frame(maxWidth: .infinity)
        }
        .padding(.top, VSpacing.l)
        .padding(.horizontal, VSpacing.page)
        .padding(.bottom, VSpacing.s)
    }

    private func option(_ icon: String, _ title: String, _ subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(VColor.textSecondary)
                    .frame(width: 40, height: 40)
                    .background(VColor.background, in: RoundedRectangle(cornerRadius: VRadius.input, style: .continuous))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .vFont(VFont.rowTitle)
                        .foregroundStyle(VColor.textPrimary)
                    Text(subtitle)
                        .vFont(VFont.footnote)
                        .foregroundStyle(VColor.textSecondary)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, VSpacing.sm)
            .padding(.horizontal, VSpacing.m)
            .frame(minHeight: 64)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }
}

// MARK: - Processing

struct CutoutProcessingView: View {
    let model: AddItemModel

    var body: some View {
        VStack(spacing: VSpacing.l) {
            Spacer()
            if let original = model.original {
                Image(uiImage: original)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 280)
                    .clipShape(RoundedRectangle(cornerRadius: VRadius.card, style: .continuous))
                    .opacity(0.5)
                    .accessibilityLabel("Originalfoto")
            }
            VStack(spacing: VSpacing.s) {
                ProgressView()
                    .controlSize(.large)
                    .tint(VColor.actionPrimary)
                Text(status)
                    .vFont(VFont.cardTitle)
                    .foregroundStyle(VColor.textPrimary)
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.updatesFrequently)
            Spacer()
        }
        .padding(.horizontal, VSpacing.page)
        .vActionBar {
            if model.isInSeries {
                SkipPhotoButton(model: model)
            } else {
                VButton("Abbrechen", kind: .tertiary) { model.cancelProcessing() }
                    .accessibilityLabel("Freistellen abbrechen")
            }
        }
        // "Überspringen" stays on this screen, so each photo is announced, not each appearance.
        .onChange(of: model.series?.position, initial: true) {
            let parts = [model.series?.progress.map { "Foto \($0)" }, status]
            AccessibilityNotification.Announcement(parts.compactMap(\.self).joined(separator: ", ")).post()
        }
    }

    /// A photo in iCloud can take a while to load.
    private var status: String {
        model.original == nil ? "Foto wird geladen …" : "Wird freigestellt …"
    }
}

/// "Überspringen", only while several photos are added (#153). The photo stays in the library.
struct SkipPhotoButton: View {
    let model: AddItemModel

    var body: some View {
        if model.isInSeries {
            VButton("Überspringen", kind: .tertiary) { model.skipPhoto() }
                .disabled(model.isSaving)
                .accessibilityHint("Ohne dieses Foto weitermachen")
        }
    }
}

// MARK: - Previews

#Preview("Light · Optionen") {
    Color.clear.sheet(isPresented: .constant(true)) { AddItemFlowView(wardrobe: InMemoryWardrobeRepository()) }
}

#Preview("Dark · Optionen") {
    Color.clear.sheet(isPresented: .constant(true)) { AddItemFlowView(wardrobe: InMemoryWardrobeRepository()) }
        .preferredColorScheme(.dark)
}

#Preview("Light · Freistellen") {
    AddItemFlowView(model: .preview(.processing))
}

#Preview("Dark · Freistellen") {
    AddItemFlowView(model: .preview(.processing))
        .preferredColorScheme(.dark)
}
