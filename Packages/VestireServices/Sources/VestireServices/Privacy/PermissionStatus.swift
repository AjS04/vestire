import Foundation

/// Whether the app may use the location, as iOS reports it.
public enum LocationAuthorization: Hashable, Sendable {
    case notDetermined, allowed, denied
}

/// What Vestire may use: the one source for Profil, Datenschutz and Heute, so all three always show
/// the same state (P-02).
public struct PermissionStatus: Hashable, Sendable {
    public enum Location: Hashable, Sendable {
        /// Weather is switched off, so no location is used.
        case off
        /// Location access is refused in iOS and no place was chosen.
        case denied
        /// Approximate location; `place` is the weather station, once it is known.
        case automatic(place: String?)
        /// A place chosen under Profil → Wetter. The device's location is not used.
        case manual(place: String)

        /// Short state for a row, e.g. "Görlitz".
        public var label: String {
            switch self {
            case .off: "Aus"
            case .denied: "Nicht erlaubt"
            case .automatic(let place): place ?? "Automatisch"
            case .manual(let place): place
            }
        }

        /// The state with where the place comes from, e.g. "Görlitz · automatisch".
        public var detailLabel: String {
            switch self {
            case .off, .denied, .automatic(nil): label
            case .automatic: "\(label) · automatisch"
            case .manual: "\(label) · manuell"
            }
        }

        /// The place the weather is for, if known.
        public var place: String? {
            switch self {
            case .off, .denied: nil
            case .automatic(let place): place
            case .manual(let place): place
            }
        }
    }

    public enum Calendar: Hashable, Sendable {
        /// Never connected, or "Ohne Kalender fortfahren".
        case notConnected
        /// Calendar access is refused or restricted in iOS.
        case denied
        /// Connected; Vestire reads the events of this many selected calendars.
        case connected(calendars: Int)

        public init(authorization: CalendarAuthorization, isConnected: Bool, selectedCount: Int) {
            self = switch (authorization, isConnected) {
            case (.denied, _): .denied
            case (.allowed, true): .connected(calendars: selectedCount)
            default: .notConnected
            }
        }

        /// Short state for a row, e.g. "2 Kalender".
        public var label: String {
            switch self {
            case .notConnected: "Nicht verbunden"
            case .denied: "Nicht erlaubt"
            case .connected(0): "Kein Kalender ausgewählt"
            case .connected(let count): "\(count) Kalender"
            }
        }

        /// Whether events are read at all.
        public var readsEvents: Bool {
            if case .connected(let count) = self { count > 0 } else { false }
        }
    }

    public let location: Location
    public let calendar: Calendar

    public init(
        settings: WeatherSettings, weather: WeatherStatus, authorization: LocationAuthorization,
        calendar: Calendar = .notConnected
    ) {
        self.calendar = calendar
        location = if !settings.isEnabled {
            .off
        } else if case .manual(let place) = settings.location {
            .manual(place: place.name)
        } else if authorization == .denied {
            .denied
        } else {
            .automatic(place: weather.snapshot?.stationName)
        }
    }
}

extension PermissionStatus {
    /// The same location state with the calendar's state, which the calendar model knows.
    public init(_ status: PermissionStatus, calendar: Calendar) {
        location = status.location
        self.calendar = calendar
    }
}

extension WeatherStatus {
    var snapshot: WeatherSnapshot? {
        switch self {
        case .current(let snapshot), .stale(let snapshot, _): snapshot
        case .off, .loading, .unavailable: nil
        }
    }

    /// The status to show for a location state. The two can differ for a moment, e.g. when the
    /// location was refused in the iOS settings and the weather has not been loaded again yet.
    public func matching(_ location: PermissionStatus.Location) -> WeatherStatus {
        switch (location, self) {
        case (.off, _): .off
        case (.denied, .current(let snapshot)), (.denied, .stale(let snapshot, _)): .stale(snapshot, .locationDenied)
        case (.denied, _): .unavailable(.locationDenied)
        case (_, .off), (_, .unavailable(.locationDenied)): .loading
        case (_, .stale(let snapshot, .locationDenied)): .current(snapshot)
        default: self
        }
    }
}
