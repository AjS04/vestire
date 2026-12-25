import SwiftUI
import UIKit
import VestireCore
import VestireServices

/// State of the "Teil hinzufügen" sheet.
/// Photo → cut-out → result or failure (K-01, K-02) → details with suggestions (K-03)
/// → "Ein Liebling mehr." with undo (K-04).
///
/// Also used to edit a stored item (K-08): `init(editing:)` fills the same form with its values,
/// and `init(onPhoto:)` runs only the photo steps and hands over the result ("Foto ändern").
@MainActor
@Observable
final class AddItemModel {
    enum Source: Equatable { case camera, library }

    enum Phase: Equatable {
        case source
        case processing
        case result
        case failure(CutoutFailureReason)
        case saved
    }

    /// Fields that show a "Vorgeschlagen" hint until the user changes them.
    enum Field: Hashable { case name, category, color, seasons }

    var phase: Phase = .source
    var isCameraPresented = false
    /// "Die Kamera ist aus." after "Foto aufnehmen" with a refused camera (Beleg D4).
    var isCameraDenied = false
    var isLibraryPresented = false
    var showsDetails = false

    /// A new photo for an item that is being edited.
    struct ChosenPhoto {
        let data: Data
        let image: UIImage
        let isCutout: Bool
    }

    /// The item whose values the form changes; `nil` when adding a new one.
    let editedItem: ClothingItem?
    /// Replaces the photo of `editedItem` once the changes are saved.
    private(set) var newPhoto: ChosenPhoto?
    /// "Foto entfernen": the photo of `editedItem` is deleted once the changes are saved.
    private(set) var removesPhoto = false
    private let onPhoto: ((ChosenPhoto) -> Void)?

    private(set) var original: UIImage?
    private(set) var cutout: UIImage?
    /// `true` when the user chose "Ohne Freistellen speichern".
    private(set) var savesOriginal = false
    /// "Manuell hinzufügen" (D5): no photo, straight to the details form.
    private(set) var isManual = false

    // Details (K-03). Pre-filled from `suggestion`; every field stays editable.
    private(set) var name = ""
    /// Category and the optional details (Art, Ausschnitt, Ärmel, Länge): the user's choice before suggestions (#151).
    private(set) var garment = GarmentChoices()
    var category: ClothingCategory? { garment.category }
    /// Selected main colour as "#RRGGBB": the detected colour or a family swatch.
    private(set) var colorHex = ColorFamily.grau.swatchHex
    private(set) var seasons: Set<Season> = Set(Season.allCases)
    var brand = ""
    var size = ""
    private(set) var suggestion = ItemSuggestion()
    private(set) var isAnalyzing = false
    private(set) var editedFields: Set<Field> = []
    private(set) var isSaving = false
    var saveError: String?

    // Saved confirmation (K-04)
    private(set) var savedItem: ClothingItem?
    private var phaseBeforeSave: Phase = .result

    private var lastSource: Source = .library
    private var originalData: Data?
    private var cutoutData: Data?
    private var processing: Task<Void, Never>?
    private var analysis: Task<Void, Never>?
    private let wardrobe: any WardrobeRepository
    private let service: CutoutService
    private let analyzer: ItemAnalysisService
    /// Categories the user chose instead of the suggestion (K-03).
    private let learningStore: CategoryLearningStore
    /// Vision labels of the analysed photo; `nil` before or without an analysis.
    private var analyzedLabels: [ClassificationLabel]?
    /// The correction counted for the saved item, taken back by "Rückgängig".
    private var countedCorrection: (category: ClothingCategory, labels: [ClassificationLabel])?

    let isCameraAvailable = UIImagePickerController.isSourceTypeAvailable(.camera)

    init(
        wardrobe: any WardrobeRepository,
        service: CutoutService = CutoutService(),
        analyzer: ItemAnalysisService = ItemAnalysisService(),
        learningStore: CategoryLearningStore = CategoryLearningStore(),
        onPhoto: ((ChosenPhoto) -> Void)? = nil
    ) {
        self.wardrobe = wardrobe
        self.service = service
        self.analyzer = analyzer
        self.learningStore = learningStore
        self.onPhoto = onPhoto
        editedItem = nil
    }

    /// "Teil bearbeiten": the current values, none of them marked as suggested.
    init(editing item: ClothingItem, in wardrobe: any WardrobeRepository) {
        self.wardrobe = wardrobe
        service = CutoutService()
        analyzer = ItemAnalysisService()
        learningStore = CategoryLearningStore()
        onPhoto = nil
        editedItem = item
        name = item.name
        garment = GarmentChoices(category: item.category, traits: item.traits)
        colorHex = item.colorHex
        seasons = item.seasons
        brand = item.brand ?? ""
        size = item.size ?? ""
        editedFields = [.name, .category, .color, .seasons]
    }

    /// The model for "Foto ändern" on this item.
    func photoModel(onPhoto: @escaping (ChosenPhoto) -> Void) -> AddItemModel {
        AddItemModel(wardrobe: wardrobe, onPhoto: onPhoto)
    }

    /// "Foto ändern": only the photo steps, no details.
    var isPhotoOnly: Bool { onPhoto != nil }

    // MARK: - Source

    func takePhoto() {
        lastSource = .camera
        Task { await openCamera() }
    }

    /// Asks for the camera only now, after the user chose "Foto aufnehmen".
    private func openCamera() async {
        switch CameraAccess.step(for: CameraAccess.permission) {
        case .open: isCameraPresented = true
        case .ask:
            if await CameraAccess.request() { isCameraPresented = true } else { isCameraDenied = true }
        case .explainDenied: isCameraDenied = true
        }
    }

    func chooseFromLibrary() {
        lastSource = .library
        isLibraryPresented = true
    }

    /// "Erneut fotografieren": back to the start and straight into the last source.
    func retake() {
        reset()
        switch lastSource {
        case .camera where isCameraAvailable: Task { await openCamera() }
        case .camera, .library: isLibraryPresented = true
        }
    }

    // MARK: - Cut-out

    func process(_ data: Data) {
        processing?.cancel()
        reset()
        originalData = data
        original = UIImage(data: data)
        phase = .processing

        processing = Task { [service] in
            do {
                let result = try await service.cutout(from: data)
                guard !Task.isCancelled else { return }
                switch result {
                case .success(let png):
                    cutoutData = png
                    cutout = UIImage(data: png)
                    phase = .result
                    // Flow-13 already shows "Automatisch erkannt", so analyse right away.
                    if !isPhotoOnly { startAnalysis(of: png, isCutout: true) }
                case .failure(let reason):
                    phase = .failure(reason)
                }
            } catch {
                // Cancelled: cancel() already reset the state.
            }
        }
    }

    func cancelProcessing() {
        processing?.cancel()
        processing = nil
        reset()
    }

    func continueWithCutout() {
        if let onPhoto {
            if let cutoutData, let cutout { onPhoto(ChosenPhoto(data: cutoutData, image: cutout, isCutout: true)) }
            return
        }
        savesOriginal = false
        showsDetails = true
    }

    func continueWithoutCutout() {
        if let onPhoto {
            if let originalData, let original {
                onPhoto(ChosenPhoto(data: originalData, image: original, isCutout: false))
            }
            return
        }
        savesOriginal = true
        resetDetails()
        if let originalData { startAnalysis(of: originalData, isCutout: false) }
        showsDetails = true
    }

    /// "Manuell hinzufügen": details form without a photo; the tile shows colour + symbol.
    /// The flow view shows the form in place of the options (no push).
    func startManual() {
        processing?.cancel()
        reset()
        isManual = true
    }

    // MARK: - Details & suggestions (K-03)

    /// Fills in suggestions once the analysis is done. Vision runs off the main actor;
    /// fields the user already changed are never overwritten.
    private func startAnalysis(of data: Data, isCutout: Bool) {
        analysis?.cancel()
        isAnalyzing = true
        analysis = Task { [analyzer, learningStore] in
            let result = await analyzer.analyze(data)
            guard !Task.isCancelled else { return }
            analyzedLabels = result.labels
            apply(result.suggestion(isCutout: isCutout, learning: learningStore.learning))
            isAnalyzing = false
        }
    }

    func apply(_ suggestion: ItemSuggestion) {
        self.suggestion = suggestion
        garment.recognised(category: suggestion.category, kind: suggestion.kind)
        if !editedFields.contains(.color), let hex = suggestion.colorHex {
            colorHex = hex
        }
        if !editedFields.contains(.seasons), let seasons = suggestion.seasons {
            self.seasons = seasons
        }
        updateSuggestedName()
    }

    /// Shows "Vorgeschlagen" next to a field that still holds the suggested value.
    func isSuggested(_ field: Field) -> Bool {
        guard !editedFields.contains(field) else { return false }
        switch field {
        case .name: return !name.isEmpty
        case .category: return garment.isSuggested(.category)
        case .color: return suggestion.colorHex != nil && colorHex == suggestion.colorHex
        case .seasons: return suggestion.seasons != nil && seasons == suggestion.seasons
        }
    }

    /// The photo is being analysed and this field may still get a suggestion.
    func isRecognizing(_ field: Field) -> Bool {
        isAnalyzing && !editedFields.contains(field)
    }

    var colorFamily: ColorFamily { ColorFamily(hex: colorHex) ?? .grau }

    func setName(_ newValue: String) {
        guard newValue != name else { return }
        name = newValue
        editedFields.insert(.name)
        garment.read(name: newValue)
    }

    func select(_ category: ClothingCategory) {
        garment.select(category)
        editedFields.insert(.category)
        updateSuggestedName()
    }

    // Tapping the selected chip clears the detail.
    func toggle(_ kind: ClothingKind) { garment.toggle(kind) }
    func toggle(_ neckline: Neckline) { garment.toggle(neckline) }
    func toggle(_ sleeve: SleeveLength) { garment.toggle(sleeve) }
    func toggle(_ length: GarmentLength) { garment.toggle(length) }

    /// Picks a colour: a family swatch or the detected colour (`hex`).
    func selectColor(hex: String) {
        colorHex = hex
        editedFields.insert(.color)
        updateSuggestedName()
    }

    func toggle(_ season: Season) {
        if seasons.contains(season) {
            seasons.remove(season)
        } else {
            seasons.insert(season)
        }
        editedFields.insert(.seasons)
    }

    /// Until the user types a name, it follows the chosen colour and category.
    private func updateSuggestedName() {
        guard !editedFields.contains(.name) else { return }
        guard suggestion.colorHex != nil || category != nil else { return }
        name = NameSuggester.suggest(color: colorFamily, category: category)
    }

    private func resetDetails() {
        analysis?.cancel()
        analysis = nil
        isAnalyzing = false
        name = ""
        garment = GarmentChoices()
        colorHex = ColorFamily.grau.swatchHex
        seasons = Set(Season.allCases)
        brand = ""
        size = ""
        suggestion = ItemSuggestion()
        analyzedLabels = nil
        editedFields = []
    }

    // MARK: - Save

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    var canSave: Bool { invalidFields.isEmpty && !isSaving }

    // MARK: - Validation (rules in `ItemValidation`, VestireCore)

    var invalidFields: [ItemValidation.Field] {
        ItemValidation.invalidFields(name: name, category: category, seasons: seasons, brand: brand, size: size)
    }

    /// Shown under the name once the user typed or a category is chosen, not on an untouched form.
    var nameError: String? {
        guard editedFields.contains(.name) || category != nil else { return nil }
        return ItemValidation.nameError(name)
    }

    var brandError: String? { ItemValidation.brandError(brand) }
    var sizeError: String? { ItemValidation.sizeError(size) }
    var seasonsError: String? { ItemValidation.seasonsError(seasons) }

    /// "Zum Speichern fehlt noch etwas bei: …" under the form while "Speichern" is disabled.
    var saveSummary: String? { isSaving ? nil : ItemValidation.summary(invalidFields) }

    /// Something was pre-filled from the photo ("Automatisch erkannt" pill).
    var hasSuggestion: Bool { suggestion.category != nil || suggestion.colorHex != nil }

    /// VoiceOver hint for a disabled "Speichern".
    var saveHint: String { saveSummary ?? "" }
    var previewImage: UIImage? { savesOriginal ? original : cutout }

    /// The form as it is stored; `nil` without a category.
    private var details: WardrobeStore.Details? {
        category.map { category in
            .init(
                name: trimmedName,
                category: category,
                colorHex: colorHex,
                seasons: seasons.isEmpty ? Set(Season.allCases) : seasons,
                brand: Self.optional(brand),
                size: Self.optional(size),
                traits: garment.traits
            )
        }
    }

    /// Stores exactly one image (cut-out PNG, or the original as JPEG), inserts the item and
    /// shows the confirmation. The photo data stays in memory so "Rückgängig" can return to the form.
    /// - Returns: `true` when the item was saved.
    @discardableResult
    func save() async -> Bool {
        guard canSave, let details else {
            saveError = "Speichern ist gerade nicht möglich."
            return false
        }
        isSaving = true
        defer { isSaving = false }

        var photo: WardrobeStore.Photo?
        if !isManual {
            if savesOriginal {
                guard let originalData, let jpeg = await service.normalizedJPEG(from: originalData) else {
                    saveError = "Das Foto konnte nicht gelesen werden."
                    return false
                }
                photo = .init(data: jpeg, fileExtension: "jpg")
            } else {
                guard let cutoutData else { return false }
                photo = .init(data: cutoutData, fileExtension: "png")
            }
        }
        let item: ClothingItem
        do {
            item = try await wardrobe.add(details, photo: photo)
        } catch WardrobeError.photosUnavailable {
            saveError = "Speichern ist gerade nicht möglich."
            return false
        } catch WardrobeError.photoNotWritten {
            saveError = "Das Foto konnte nicht gespeichert werden."
            return false
        } catch {
            saveError = "Das Teil konnte nicht gespeichert werden."
            return false
        }
        savedItem = item
        learnCategory(item.category)
        phaseBeforeSave = phase
        phase = .saved
        showsDetails = false
        return true
    }

    // MARK: - Edit (K-08)

    func replacePhoto(_ photo: ChosenPhoto) {
        newPhoto = photo
        removesPhoto = false
    }

    /// "Foto entfernen": the form shows the colour tile; the file goes when the changes are saved.
    func removePhoto() {
        newPhoto = nil
        removesPhoto = true
    }

    /// The item has a photo after saving: a new one, or the stored one that is not removed.
    var hasPhoto: Bool { newPhoto != nil || (!removesPhoto && editedItem?.imageFileName != nil) }

    /// "Änderungen speichern": updates the item; a replaced photo file is deleted afterwards.
    /// - Returns: `true` when the changes were saved.
    func saveChanges() async -> Bool {
        guard canSave, let item = editedItem, let details else {
            saveError = "Speichern ist gerade nicht möglich."
            return false
        }
        isSaving = true
        defer { isSaving = false }

        var photo: WardrobeStore.Photo?
        if let newPhoto {
            if newPhoto.isCutout {
                photo = .init(data: newPhoto.data, fileExtension: "png")
            } else if let jpeg = await service.normalizedJPEG(from: newPhoto.data) {
                photo = .init(data: jpeg, fileExtension: "jpg")
            } else {
                saveError = "Das Foto konnte nicht gelesen werden."
                return false
            }
        }
        do {
            try await wardrobe.update(item, with: details, photo: photo, removesPhoto: removesPhoto)
        } catch WardrobeError.photosUnavailable {
            saveError = "Speichern ist gerade nicht möglich."
            return false
        } catch {
            saveError = "Die Änderungen konnten nicht gespeichert werden."
            return false
        }
        return true
    }

    // MARK: - Saved (K-04)

    /// "Rückgängig": deletes the item and its image file, then returns to the filled-in form.
    func undoSave() async {
        guard let item = savedItem else { return }
        do {
            // Same as "Endgültig löschen": item first, then its photo file (tested in `WardrobeStoreTests`).
            try await wardrobe.delete(item)
        } catch {
            saveError = "Das Teil konnte nicht entfernt werden."
            return
        }
        savedItem = nil
        if let counted = countedCorrection {
            learningStore.learning.forget(chosen: counted.category, labels: counted.labels)
            countedCorrection = nil
        }
        phase = phaseBeforeSave
        // A manual form is the flow's root (no push), so it is visible again by itself.
        showsDetails = !isManual
        AccessibilityNotification.Announcement("Rückgängig gemacht").post()
    }

    /// "Noch ein Teil hinzufügen": back to the source choice with a clean form.
    func addAnother() {
        savedItem = nil
        countedCorrection = nil
        reset()
    }

    /// Counts the saved category when it differs from the suggestion for this photo, so the same
    /// Vision label gets it next time (after `CategoryLearning.requiredCorrections`).
    private func learnCategory(_ chosen: ClothingCategory) {
        countedCorrection = nil
        guard let labels = analyzedLabels else { return }
        var learning = learningStore.learning
        if learning.record(chosen: chosen, suggested: suggestion.category, labels: labels) {
            learningStore.learning = learning
            countedCorrection = (chosen, labels)
        }
    }

    private static func optional(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    // MARK: - Private

    private func reset() {
        phase = .source
        showsDetails = false
        isManual = false
        resetDetails()
        clearImages()
    }

    private func clearImages() {
        original = nil
        cutout = nil
        originalData = nil
        cutoutData = nil
    }

    #if DEBUG
    /// DEBUG: runs the flow with the bundled sample photo (Release excludes the file).
    func processSamplePhoto() {
        guard let url = Bundle.main.url(forResource: "sample-garment", withExtension: "jpg"),
              let data = try? Data(contentsOf: url) else { return }
        lastSource = .library
        process(data)
    }
    #endif

    /// Preview helper: jump straight to a phase with the bundled sample (no image in Release).
    static func preview(_ phase: Phase) -> AddItemModel {
        let model = AddItemModel(wardrobe: InMemoryWardrobeRepository())
        if let url = Bundle.main.url(forResource: "sample-garment", withExtension: "jpg"),
           let data = try? Data(contentsOf: url) {
            model.originalData = data
            model.original = UIImage(data: data)
            model.cutout = UIImage(data: data)
        }
        model.phase = phase
        return model
    }

    /// Preview helper: the details form as it looks after a successful analysis.
    static func previewDetails(_ suggestion: ItemSuggestion) -> AddItemModel {
        let model = preview(.result)
        model.apply(suggestion)
        return model
    }

    /// Preview helper: the typed name filled in some details, the user added one (#151).
    static var previewGarment: AddItemModel {
        let model = preview(.result)
        model.setName("Rollkragenpullover")
        model.toggle(SleeveLength.langarm)
        return model
    }

    /// Preview helper: the confirmation screen.
    static func previewSaved() -> AddItemModel {
        let model = preview(.saved)
        model.savedItem = ClothingItem(name: "Blaues Oberteil", category: .oberteil, colorHex: "#2F4F86")
        return model
    }
}
