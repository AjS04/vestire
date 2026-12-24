import Foundation
import VestireCore

/// Persists today's chosen outfit (H-02), the first suggestion of the day (#129), its accessory (#152) and the
/// answers to "Passt das zu dir?" (Flow-07.1) in `UserDefaults`. Device only: item IDs, dates and answers,
/// nothing else about the wardrobe.
public struct TodayStore: @unchecked Sendable {
    // UserDefaults is thread-safe; it is just not annotated as Sendable.
    private let defaults: UserDefaults

    static let choiceKey = "today.choice"
    static let firstSuggestionKey = "today.firstSuggestion"
    static let accessoryKey = "today.accessory"
    static let feedbackKey = "today.outfitFeedback"
    static let keys = [choiceKey, firstSuggestionKey, accessoryKey, feedbackKey]

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// The latest choice. Whether it still applies is decided by `TodayChoice.items(in:on:calendar:)`.
    public var choice: TodayChoice? {
        get { read(TodayChoice.self, Self.choiceKey) }
        nonmutating set { write(newValue, Self.choiceKey) }
    }

    /// The first suggestion of the day. Heute keeps it when the weather changes (`OutfitEngine.suggestion(keeping:)`).
    public var firstSuggestion: TodayChoice? {
        get { read(TodayChoice.self, Self.firstSuggestionKey) }
        nonmutating set { write(newValue, Self.firstSuggestionKey) }
    }

    /// The accessory of the day. It stays for the day, or is taken off for it.
    public var accessory: DayAccessory? {
        get { read(DayAccessory.self, Self.accessoryKey) }
        nonmutating set { write(newValue, Self.accessoryKey) }
    }

    /// All answers, oldest first. Not used by any rule in v1.
    public var feedback: [OutfitFeedback] { read([OutfitFeedback].self, Self.feedbackKey) ?? [] }

    /// Stores the answer. A new answer for the same outfit on the same day replaces the old one.
    public func save(_ new: OutfitFeedback, calendar: Calendar = .current) {
        let others = feedback.filter {
            $0.itemIDs != new.itemIDs || !calendar.isDate($0.date, inSameDayAs: new.date)
        }
        write(others + [new], Self.feedbackKey)
    }

    private func read<Value: Decodable>(_ type: Value.Type, _ key: String) -> Value? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(type, from: $0) }
    }

    private func write(_ value: (some Encodable)?, _ key: String) {
        guard let value, let data = try? JSONEncoder().encode(value) else { return defaults.removeObject(forKey: key) }
        defaults.set(data, forKey: key)
    }
}
