import Foundation
import Observation
import VestireCore
import VestireServices

/// Shared weather state for Heute and Profil (P-03). Injected via `.environment`.
@MainActor
@Observable
final class WeatherModel {
    /// Don't hit the network more often than this when Heute reappears.
    static let refreshInterval: TimeInterval = 15 * 60

    private(set) var status: WeatherStatus
    private(set) var settings: WeatherSettings

    #if DEBUG
    /// Set from the ☁️ debug menu on Heute; overrides the real status.
    var debugOverride: WeatherStatus?
    #endif

    private let service: WeatherService?
    private let store: WeatherStore
    private var lastRefresh: Date?
    private var refreshTask: Task<Void, Never>?

    init(service: WeatherService = WeatherService(), store: WeatherStore = WeatherStore()) {
        self.service = service
        self.store = store
        self.settings = store.settings
        self.status = service.initialStatus()
    }

    /// Fixed status, never refreshes — for previews.
    private init(fixed status: WeatherStatus, settings: WeatherSettings) {
        self.service = nil
        self.store = WeatherStore(defaults: UserDefaults(suiteName: "WeatherModel.preview")!)
        self.settings = settings
        self.status = status
    }

    static func preview(_ status: WeatherStatus, settings: WeatherSettings = WeatherSettings()) -> WeatherModel {
        WeatherModel(fixed: status, settings: settings)
    }

    /// What Heute shows and feeds into the engine.
    var displayStatus: WeatherStatus {
        #if DEBUG
        if let debugOverride { return debugOverride }
        #endif
        return status
    }

    /// The manually chosen place, or the station of the last reading.
    var placeName: String? {
        guard settings.isEnabled else { return nil }
        if case .manual(let place) = settings.location { return place.name }
        switch displayStatus {
        case .current(let snapshot), .stale(let snapshot, _): return snapshot.stationName
        case .off, .loading, .unavailable: return nil
        }
    }

    // MARK: - Settings

    func setEnabled(_ isEnabled: Bool) {
        update { $0.isEnabled = isEnabled }
    }

    func setLocation(_ location: WeatherSettings.LocationSource) {
        update { $0.location = location }
    }

    private func update(_ change: (inout WeatherSettings) -> Void) {
        var new = settings
        change(&new)
        guard new != settings else { return }
        settings = new
        store.settings = new
        guard let service else { return }
        status = service.initialStatus()
        startRefresh(force: true)
    }

    // MARK: - Refresh

    /// Switches weather on and waits for the first answer; asks for the location if needed
    /// ("Meinen Alltag verbinden", Flow-02). Returns on failure too — weather stays optional.
    func connect() async {
        if !settings.isEnabled {
            setEnabled(true)
        } else {
            startRefresh(force: true)
        }
        await refreshTask?.value
    }

    /// Refreshes unless a recent request already succeeded. Never blocks the caller's UI.
    func refreshIfNeeded() {
        startRefresh(force: false)
    }

    private func startRefresh(force: Bool) {
        guard let service else { return }
        if !force {
            // Already running (e.g. Heute reappears after the permission prompt): let it finish.
            if refreshTask != nil { return }
            if let lastRefresh, Date.now.timeIntervalSince(lastRefresh) < Self.refreshInterval,
               case .current = status { return }
        }
        refreshTask?.cancel()
        refreshTask = Task {
            let result = await service.refresh()
            guard !Task.isCancelled else { return }
            status = result
            lastRefresh = .now
            refreshTask = nil
        }
    }
}
