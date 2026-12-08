import Foundation
import SwiftData

/// One piece of clothing in the user's wardrobe.
/// The photo lives on disk (see VestireServices.ImageStore); only its file name is stored here.
@Model
public final class ClothingItem {
    @Attribute(.unique) public var id: UUID
    public var name: String
    public var categoryRaw: String
    /// Main colour as "#RRGGBB".
    public var colorHex: String
    public var seasonsRaw: [String]
    public var imageFileName: String?
    public var createdAt: Date
    public var isArchived: Bool

    @Relationship(inverse: \Outfit.items)
    public var outfits: [Outfit] = []

    public init(
        id: UUID = UUID(),
        name: String,
        category: ClothingCategory,
        colorHex: String,
        seasons: Set<Season> = Set(Season.allCases),
        imageFileName: String? = nil,
        createdAt: Date = .now,
        isArchived: Bool = false
    ) {
        self.id = id
        self.name = name
        self.categoryRaw = category.rawValue
        self.colorHex = colorHex
        self.seasonsRaw = seasons.map(\.rawValue).sorted()
        self.imageFileName = imageFileName
        self.createdAt = createdAt
        self.isArchived = isArchived
    }

    public var category: ClothingCategory {
        get { ClothingCategory(rawValue: categoryRaw) ?? .oberteil }
        set { categoryRaw = newValue.rawValue }
    }

    public var seasons: Set<Season> {
        get { Set(seasonsRaw.compactMap(Season.init(rawValue:))) }
        set { seasonsRaw = newValue.map(\.rawValue).sorted() }
    }

    /// Plain value copy for the OutfitEngine (keeps the engine free of SwiftData).
    public var engineItem: EngineItem {
        EngineItem(id: id, name: name, category: category, seasons: seasons, colorHex: colorHex)
    }
}
