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
    /// Optional, free text (K-03). Added after v1 shipped: optional so lightweight migration works.
    public var brand: String?
    /// Optional, free text such as "M" or "38" (K-03).
    public var size: String?
    public var createdAt: Date
    public var isArchived: Bool
    /// When the item was archived (K-09, decision R1). Optional, so lightweight migration works.
    public var archivedAt: Date?
    /// Art, Ausschnitt, Ärmel and Länge (K-03, #151): raw values of `traits`, `nil` = not given. Optional, so
    /// lightweight migration works.
    public var kindRaw: String?
    public var necklineRaw: String?
    public var sleeveRaw: String?
    public var lengthRaw: String?

    @Relationship(inverse: \Outfit.items)
    public var outfits: [Outfit] = []

    public init(
        id: UUID = UUID(),
        name: String,
        category: ClothingCategory,
        colorHex: String,
        seasons: Set<Season> = Set(Season.allCases),
        imageFileName: String? = nil,
        brand: String? = nil,
        size: String? = nil,
        traits: GarmentTraits = GarmentTraits(),
        createdAt: Date = .now,
        isArchived: Bool = false
    ) {
        self.id = id
        self.name = name
        self.categoryRaw = category.rawValue
        self.colorHex = colorHex
        self.seasonsRaw = seasons.map(\.rawValue).sorted()
        self.imageFileName = imageFileName
        self.brand = brand
        self.size = size
        self.kindRaw = traits.kind?.rawValue
        self.necklineRaw = traits.neckline?.rawValue
        self.sleeveRaw = traits.sleeve?.rawValue
        self.lengthRaw = traits.length?.rawValue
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

    /// The optional details. Unknown stored values and ones that the category doesn't have read as not given.
    public var traits: GarmentTraits {
        get {
            GarmentTraits(
                kind: kindRaw.flatMap(ClothingKind.init(rawValue:)), neckline: necklineRaw.flatMap(Neckline.init(rawValue:)),
                sleeve: sleeveRaw.flatMap(SleeveLength.init(rawValue:)), length: lengthRaw.flatMap(GarmentLength.init(rawValue:))
            ).fitting(category)
        }
        set {
            kindRaw = newValue.kind?.rawValue
            necklineRaw = newValue.neckline?.rawValue
            sleeveRaw = newValue.sleeve?.rawValue
            lengthRaw = newValue.length?.rawValue
        }
    }

    /// Plain value copy for the OutfitEngine (keeps the engine free of SwiftData).
    public var engineItem: EngineItem {
        EngineItem(id: id, name: name, category: category, seasons: seasons, colorHex: colorHex, traits: traits)
    }
}
