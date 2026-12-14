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
    /// Location permission; read again whenever the app becomes active.
    private(set) var authorization: LocationAuthorization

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
        self.authorization = service.locationAuthorization
    }

    /// Fixed status, never refreshes — for previews.
    private init(fixed status: WeatherStatus, settings: WeatherSettings, authorization: LocationAuthorization) {
        self.service = nil
        self.store = WeatherStore(defaults: UserDefaults(suiteName: "WeatherModel.preview")!)
        self.settings = settings
        self.status = status
        self.authorization = authorization
    }

    static func preview(
        _ status: WeatherStatus, settings: WeatherSettings = WeatherSettings(), authorization: LocationAuthorization = .allowed
    ) -> WeatherModel {
        WeatherModel(fixed: status, settings: settings, authorization: authorization)
    }

    /// What Vestire may use. Profil, Datenschutz and Heute all read this (P-02).
    var permissions: PermissionStatus {
        PermissionStatus(settings: settings, weather: shownStatus, authorization: authorization)
    }

    /// What Heute shows and feeds into the engine.
    var displayStatus: WeatherStatus { shownStatus.matching(permissions.location) }

    private var shownStatus: WeatherStatus {
        #if DEBUG
        if let debugOverride { return debugOverride }
        #endif
        return status
    }

    /// The manually chosen place, or the station of the last reading.
    var placeName: String? { permissions.location.place }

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

    /// Refreshes unless a recent request already succeeded or the location permission changed.
    /// Never blocks the caller's UI.
    func refreshIfNeeded() {
        let old = authorization
        updateAuthorization()
        startRefresh(force: old != authorization && old != .notDetermined)
    }

    /// Ends a running request and waits for it, so it can't store anything afterwards (P-01).
    func stop() async {
        refreshTask?.cancel()
        await refreshTask?.value
    }

    private func updateAuthorization() {
        if let service { authorization = service.locationAuthorization }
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
            // The user may just have answered the location prompt.
            updateAuthorization()
            guard !Task.isCancelled else { return }
            status = result
            lastRefresh = .now
            refreshTask = nil
        }
    }
}
