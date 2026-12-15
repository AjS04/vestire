import Foundation

/// A calendar on the device, as far as the selection needs it (Flow-24).
public struct CalendarInfo: Identifiable, Hashable, Sendable {
    public let id: String
    public let title: String
    /// The system's birthday calendar. Not selected by default, as in Figma.
    public let isBirthdays: Bool

    public init(id: String, title: String, isBirthdays: Bool) {
        self.id = id
        self.title = title
        self.isBirthdays = isBirthdays
    }
}

/// User choices for P-04: whether the calendar is connected and which calendars Vestire may read.
/// Stored on the device only; contains calendar IDs, never events.
public struct CalendarSettings: Codable, Hashable, Sendable {
    public var isConnected: Bool
    public var selectedIDs: Set<String>

    public init(isConnected: Bool = false, selectedIDs: Set<String> = []) {
        self.isConnected = isConnected
        self.selectedIDs = selectedIDs
    }

    /// "Ausgewählte Kalender verbinden". Keeps an earlier choice; without one, selects every calendar
    /// except birthdays.
    public mutating func connect(available calendars: [CalendarInfo]) {
        isConnected = true
        if selected(in: calendars).isEmpty {
            selectedIDs = Set(calendars.filter { !$0.isBirthdays }.map(\.id))
        }
    }

    public mutating func toggle(_ id: String) {
        if selectedIDs.contains(id) { selectedIDs.remove(id) } else { selectedIDs.insert(id) }
    }

    /// The selected calendars that still exist, in the order of `calendars`.
    public func selected(in calendars: [CalendarInfo]) -> [CalendarInfo] {
        calendars.filter { selectedIDs.contains($0.id) }
    }
}

/// Persists `CalendarSettings` in `UserDefaults`.
public struct CalendarStore: @unchecked Sendable {
    // UserDefaults is thread-safe; it is just not annotated as Sendable.
    private let defaults: UserDefaults

    static let settingsKey = "calendar.settings"
    static let keys = [settingsKey]

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    public var settings: CalendarSettings {
        get {
            guard let data = defaults.data(forKey: Self.settingsKey) else { return CalendarSettings() }
            return (try? JSONDecoder().decode(CalendarSettings.self, from: data)) ?? CalendarSettings()
        }
        nonmutating set {
            guard let data = try? JSONEncoder().encode(newValue) else { return }
            defaults.set(data, forKey: Self.settingsKey)
        }
    }
}
