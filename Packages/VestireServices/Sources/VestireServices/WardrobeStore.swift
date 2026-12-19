import Foundation
import SwiftData
import VestireCore

/// Changes to a stored item that also concern its photo file (K-08, K-09).
/// The order is always: new file → database → old file. If something fails in between, the item
/// still points to a photo that exists.
@MainActor
public enum WardrobeStore {
    /// The editable fields of an item.
    public struct Details: Hashable, Sendable {
        public var name: String
        public var category: ClothingCategory
        public var colorHex: String
        public var seasons: Set<Season>
        public var brand: String?
        public var size: String?

        public init(
            name: String, category: ClothingCategory, colorHex: String, seasons: Set<Season>, brand: String?, size: String?
        ) {
            self.name = name
            self.category = category
            self.colorHex = colorHex
            self.seasons = seasons
            self.brand = brand
            self.size = size
        }

        public init(_ item: ClothingItem) {
            self.init(
                name: item.name, category: item.category, colorHex: item.colorHex,
                seasons: item.seasons, brand: item.brand, size: item.size
            )
        }

        fileprivate func apply(to item: ClothingItem) {
            item.name = name
            item.category = category
            item.colorHex = colorHex
            item.seasons = seasons
            item.brand = brand
            item.size = size
        }
    }

    /// A photo that replaces the current one, ready to be written.
    public struct Photo: Sendable {
        public let data: Data
        public let fileExtension: String

        public init(data: Data, fileExtension: String) {
            self.data = data
            self.fileExtension = fileExtension
        }
    }

    /// Saves changed details and, if given, a new photo. With `removesPhoto` and no new photo the
    /// item keeps its details and shows its colour like an item without a photo.
    /// The old photo file is deleted after saving.
    public static func update(
        _ item: ClothingItem,
        with details: Details,
        photo: Photo? = nil,
        removesPhoto: Bool = false,
        in context: ModelContext,
        images: ImageStore
    ) async throws {
        let oldDetails = Details(item)
        let oldFile = item.imageFileName
        var newFile: String?
        if let photo {
            newFile = try await images.save(photo.data, fileExtension: photo.fileExtension)
        }

        details.apply(to: item)
        let dropsOldFile = newFile != nil || (removesPhoto && oldFile != nil)
        if let newFile {
            item.imageFileName = newFile
        } else if removesPhoto {
            item.imageFileName = nil
        }
        do {
            try context.save()
        } catch {
            oldDetails.apply(to: item)
            item.imageFileName = oldFile
            if let newFile { try? await images.delete(newFile) }
            throw error
        }
        if dropsOldFile, let oldFile { try? await images.delete(oldFile) }
    }

    /// "Wiederherstellen" from the archive (K-09). If saving fails, the item stays archived as before.
    public static func restore(_ item: ClothingItem, in context: ModelContext) throws {
        let archivedAt = item.archivedAt
        item.restore()
        do {
            try context.save()
        } catch {
            item.archive(on: archivedAt ?? .now)
            throw error
        }
    }

    /// "Endgültig löschen" (R2): removes the item and its photo. Outfits and wear logs stay, without the item.
    public static func delete(_ item: ClothingItem, in context: ModelContext, images: ImageStore) async throws {
        let file = item.imageFileName
        context.delete(item)
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
        if let file { try? await images.delete(file) }
    }
}
