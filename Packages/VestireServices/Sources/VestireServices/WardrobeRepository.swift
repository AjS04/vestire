import Foundation
import Observation
import VestireCore

/// The only way the screens read and change clothing items and wear entries (P4 of the brief).
/// The lists are observed: a screen that shows one updates after every change, wherever it was made.
///
/// Every change is saved right away. If that fails, it throws and everything is as it was before.
@MainActor
public protocol WardrobeRepository: AnyObject, Observable {
    /// The wardrobe without archived items, newest first.
    var activeItems: [ClothingItem] { get }
    /// The archive, last archived first.
    var archivedItems: [ClothingItem] { get }
    /// Every wear entry, newest first.
    var wearLogs: [WearLog] { get }

    @discardableResult
    func add(_ details: WardrobeStore.Details, photo: WardrobeStore.Photo?) async throws -> ClothingItem
    /// With `removesPhoto` and no new photo the item shows its colour like an item without a photo.
    func update(
        _ item: ClothingItem, with details: WardrobeStore.Details, photo: WardrobeStore.Photo?, removesPhoto: Bool
    ) async throws
    func archive(_ item: ClothingItem) throws
    func restore(_ item: ClothingItem) throws
    /// Deletes the item and its photo for good. Wear entries stay, without the item.
    func delete(_ item: ClothingItem) async throws

    /// Records the items as worn today, at most once a day for the same items.
    @discardableResult
    func wear(_ items: [ClothingItem], reasons: [String]) throws -> WearLog
    /// "Als getragen markieren": `nil` if the item was already worn today, alone or in an outfit.
    @discardableResult
    func wearSingle(_ item: ClothingItem) throws -> WearLog?
    func undoWear(_ log: WearLog) throws
}

extension WardrobeRepository {
    /// Also archived items: an outfit worn today stays complete.
    public var allItems: [ClothingItem] { activeItems + archivedItems }
}

public enum WardrobeError: Error, Equatable {
    /// There is no folder for photos, so nothing can be stored or deleted completely.
    case photosUnavailable
    /// The photo of a new item could not be written; the item was not added.
    case photoNotWritten
}
