import SwiftUI
import SwiftData
import UIKit
import VestireCore
import VestireServices

/// State of the "Teil hinzufügen" sheet (K-01 · Flow-12, 13; K-02 · Flow-13a).
/// Photo → cut-out → result or failure → details → saved `ClothingItem`.
@MainActor
@Observable
final class AddItemModel {
    enum Source: Equatable { case camera, library }

    enum Phase: Equatable {
        case source
        case processing
        case result
        case failure(CutoutFailureReason)
    }

    var phase: Phase = .source
    var isCameraPresented = false
    var isLibraryPresented = false
    var showsDetails = false

    private(set) var original: UIImage?
    private(set) var cutout: UIImage?
    /// `true` when the user chose "Ohne Freistellen speichern".
    private(set) var savesOriginal = false

    // Details (temporary until K-03 suggests these with Vision)
    var name = ""
    var category: ClothingCategory = .oberteil
    var colorFamily: ColorFamily = .grau
    var seasons: Set<Season> = Set(Season.allCases)
    private(set) var isSaving = false
    var saveError: String?

    private var lastSource: Source = .library
    private var originalData: Data?
    private var cutoutData: Data?
    private var processing: Task<Void, Never>?
    private let service: CutoutService

    let isCameraAvailable = UIImagePickerController.isSourceTypeAvailable(.camera)

    init(service: CutoutService = CutoutService()) {
        self.service = service
    }

    // MARK: - Source

    func takePhoto() {
        lastSource = .camera
        isCameraPresented = true
    }

    func chooseFromLibrary() {
        lastSource = .library
        isLibraryPresented = true
    }

    /// "Erneut fotografieren": back to the start and straight into the last source.
    func retake() {
        reset()
        switch lastSource {
        case .camera where isCameraAvailable: isCameraPresented = true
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
        savesOriginal = false
        showsDetails = true
    }

    func continueWithoutCutout() {
        savesOriginal = true
        showsDetails = true
    }

    // MARK: - Save

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    var canSave: Bool { !trimmedName.isEmpty && !isSaving }
    var previewImage: UIImage? { savesOriginal ? original : cutout }

    /// Stores exactly one image (cut-out PNG, or the original as JPEG) and inserts the item.
    /// - Returns: `true` when the item was saved and the sheet can close.
    func save(in context: ModelContext, store: ImageStore? = .shared) async -> Bool {
        guard canSave, let store else {
            saveError = "Speichern ist gerade nicht möglich."
            return false
        }
        isSaving = true
        defer { isSaving = false }

        let fileName: String
        do {
            if savesOriginal {
                guard let originalData, let jpeg = await service.normalizedJPEG(from: originalData) else {
                    saveError = "Das Foto konnte nicht gelesen werden."
                    return false
                }
                fileName = try await store.save(jpeg, fileExtension: "jpg")
            } else {
                guard let cutoutData else { return false }
                fileName = try await store.save(cutoutData, fileExtension: "png")
            }
        } catch {
            saveError = "Das Foto konnte nicht gespeichert werden."
            return false
        }

        let item = ClothingItem(
            name: trimmedName,
            category: category,
            colorHex: colorFamily.swatchHex,
            seasons: seasons.isEmpty ? Set(Season.allCases) : seasons,
            imageFileName: fileName
        )
        context.insert(item)
        do {
            try context.save()
        } catch {
            context.delete(item)
            try? await store.delete(fileName)
            saveError = "Das Teil konnte nicht gespeichert werden."
            return false
        }
        clearImages()
        return true
    }

    func toggle(_ season: Season) {
        if seasons.contains(season) {
            seasons.remove(season)
        } else {
            seasons.insert(season)
        }
    }

    // MARK: - Private

    private func reset() {
        phase = .source
        showsDetails = false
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
        let model = AddItemModel()
        if let url = Bundle.main.url(forResource: "sample-garment", withExtension: "jpg"),
           let data = try? Data(contentsOf: url) {
            model.originalData = data
            model.original = UIImage(data: data)
            model.cutout = UIImage(data: data)
        }
        model.phase = phase
        return model
    }
}
