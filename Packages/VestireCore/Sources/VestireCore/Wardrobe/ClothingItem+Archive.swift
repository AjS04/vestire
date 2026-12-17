import Foundation

/// Archive (K-09). An archived item disappears from the wardrobe and from every suggestion,
/// but keeps its outfits and wear logs, so its history and the statistics stay.
extension ClothingItem {
    /// Deleted for good. Reading any other value of such an item ends the app, so a view that keeps
    /// an item while the user can delete it elsewhere (Archiv, another tab) checks this first.
    public var isGone: Bool { modelContext == nil || isDeleted }

    /// For every `@Query` that feeds the wardrobe, its filters, the starter checklist or the engine.
    public static var activeFilter: Predicate<ClothingItem> { #Predicate { !$0.isArchived } }
    public static var archivedFilter: Predicate<ClothingItem> { #Predicate { $0.isArchived } }

    public func archive(on date: Date = .now) {
        isArchived = true
        archivedAt = date
    }

    public func restore() {
        isArchived = false
        archivedAt = nil
    }
}
