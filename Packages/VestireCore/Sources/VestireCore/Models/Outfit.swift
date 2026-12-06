import Foundation
import SwiftData

/// A saved combination of clothing items.
@Model
public final class Outfit {
    @Attribute(.unique) public var id: UUID
    public var createdAt: Date
    public var items: [ClothingItem] = []
    /// Reason texts shown as ReasonChips, e.g. ["Regen erwartet", "Passt zu deinem Farbtyp"].
    public var reasons: [String]
    public var isFavorite: Bool

    @Relationship(deleteRule: .cascade, inverse: \WearLog.outfit)
    public var wearLogs: [WearLog] = []

    public init(
        id: UUID = UUID(),
        items: [ClothingItem] = [],
        reasons: [String] = [],
        isFavorite: Bool = false,
        createdAt: Date = .now
    ) {
        self.id = id
        self.items = items
        self.reasons = reasons
        self.isFavorite = isFavorite
        self.createdAt = createdAt
    }
}

/// Records that an outfit was worn on a given day (feeds the Statistik screen).
@Model
public final class WearLog {
    @Attribute(.unique) public var id: UUID
    public var date: Date
    public var outfit: Outfit?

    public init(id: UUID = UUID(), date: Date = .now, outfit: Outfit? = nil) {
        self.id = id
        self.date = date
        self.outfit = outfit
    }
}

/// All SwiftData models, for `.modelContainer(for:)`.
public enum VestireSchema {
    public static var models: [any PersistentModel.Type] {
        [ClothingItem.self, Outfit.self, WearLog.self]
    }
}
