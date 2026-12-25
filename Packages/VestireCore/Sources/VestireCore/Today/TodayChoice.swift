import Foundation

/// The outfit the user picked for one day under "Andere Outfits" (H-02). It replaces the suggestion on
/// Heute until the day is over. The first suggestion of the day is stored in the same form.
public struct TodayChoice: Codable, Hashable, Sendable {
    public let date: Date
    /// In the order of the outfit (main piece first).
    public let itemIDs: [UUID]

    public init(date: Date, itemIDs: [UUID]) {
        self.date = date
        self.itemIDs = itemIDs
    }

    /// The chosen items, or `nil` when the choice no longer applies: it is from another day, or an
    /// item is not in the wardrobe any more (archived or deleted).
    public func items(in wardrobe: [EngineItem], on date: Date, calendar: Calendar = .current) -> [EngineItem]? {
        guard calendar.isDate(self.date, inSameDayAs: date), !itemIDs.isEmpty else { return nil }
        let items = itemIDs.compactMap { id in wardrobe.first { $0.id == id } }
        return items.count == itemIDs.count ? items : nil
    }
}

/// The accessory of one day (#152): the first one that was shown, and whether the user took it off.
public struct DayAccessory: Codable, Hashable, Sendable {
    public let date: Date
    public let itemID: UUID
    /// "Ohne Accessoire" on Outfitdetail. "Mit Accessoire" brings back the same one.
    public let isTakenOff: Bool

    public init(date: Date, itemID: UUID, isTakenOff: Bool = false) {
        self.date = date
        self.itemID = itemID
        self.isTakenOff = isTakenOff
    }

    /// What the engine has to know on `date`; nothing if it is from another day.
    public func today(on date: Date, calendar: Calendar = .current) -> AccessoryToday {
        guard calendar.isDate(self.date, inSameDayAs: date) else { return .open }
        return isTakenOff ? .without : .keep(itemID)
    }
}

/// Answer to "Passt das zu dir?" for one outfit (Flow-07.1). Only stored in v1; no rule uses it.
public struct OutfitFeedback: Codable, Hashable, Sendable {
    public enum Answer: String, Codable, CaseIterable, Sendable {
        case fits, ratherNot

        public var label: String {
            switch self {
            case .fits: "Ja, passt"
            case .ratherNot: "Eher nicht"
            }
        }
    }

    public let date: Date
    /// The clothes: with another accessory, or without, the answer still counts (`OutfitSuggestion.combination`).
    public let itemIDs: Set<UUID>
    public let answer: Answer

    public init(date: Date, itemIDs: Set<UUID>, answer: Answer) {
        self.date = date
        self.itemIDs = itemIDs
        self.answer = answer
    }
}
