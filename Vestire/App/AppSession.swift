import Foundation
import Observation
import SwiftData
import SwiftUI
import VestireCore
import VestireServices

/// Everything the app has loaded from disk.
@MainActor
struct AppData {
    let id = UUID()
    let container: ModelContainer
    let weather: WeatherModel
    let colorProfile: ColorProfileModel
    let today: TodayModel
    let calendar: CalendarModel

    static func load() throws -> AppData {
        AppData(
            container: try makeContainer(), weather: WeatherModel(), colorProfile: ColorProfileModel(), today: TodayModel(),
            calendar: CalendarModel()
        )
    }

    static func makeContainer() throws -> ModelContainer {
        let locations = StorageLocations.current
        try locations.prepare()
        let container = try ModelContainer(
            for: Schema(VestireSchema.models), configurations: ModelConfiguration(url: locations.store)
        )
        // Without it the iOS default applies, which is the same level, so a failure is no reason to stop.
        try? locations.protectStore()
        return container
    }
}

/// Holds the loaded data and deletes it (P-01). After "Alle App-Daten löschen" it loads everything
/// again from the empty folders, so the app starts at the onboarding without a relaunch.
@MainActor
@Observable
final class AppSession {
    /// `nil` while all data is being deleted, after that failed, or when the data can't be opened.
    private(set) var data: AppData?
    private(set) var eraseFailed = false
    /// The stored data could not be opened (`StoreFailedView`).
    private(set) var loadFailed = false
    /// "Erneut versuchen" failed again; nothing was deleted.
    private(set) var retryFailed = false

    @ObservationIgnored private let eraser: DataEraser
    @ObservationIgnored private let load: @MainActor () throws -> AppData

    init(eraser: DataEraser = DataEraser(), load: @escaping @MainActor () throws -> AppData = AppData.load) {
        self.eraser = eraser
        self.load = load
        do {
            data = try load()
        } catch {
            // Never deletes on its own: the user decides on `StoreFailedView`.
            loadFailed = true
        }
    }

    /// "Erneut versuchen" on `StoreFailedView`.
    func retryLoad() {
        do {
            data = try load()
            loadFailed = false
            retryFailed = false
        } catch {
            retryFailed = true
        }
    }

    /// "Selfies und Farbprofil löschen". Returns `false` if something is left.
    func eraseColorProfile() -> Bool {
        data?.colorProfile.deleteAll()
        do {
            try eraser.eraseColorProfile()
            return true
        } catch {
            return false
        }
    }

    /// "Alle App-Daten löschen". First everything that uses the data goes away: views, the weather
    /// request and the database. Then the files are deleted.
    func eraseAll() async {
        eraseFailed = false
        loadFailed = false
        retryFailed = false
        let weather = data?.weather
        var container = data?.container
        // The confirmation dialog closes first; a dialog over a view that disappears would stay.
        try? await Task.sleep(for: .milliseconds(300))
        data = nil
        try? await Task.sleep(for: .milliseconds(300))
        await weather?.stop()
        try? container?.erase()
        container = nil
        ThumbnailCache.shared.removeAll()
        do {
            try eraser.eraseAll()
        } catch {
            eraseFailed = true
            return
        }
        do {
            data = try load()
        } catch {
            loadFailed = true
        }
    }
}

/// The two actions on Datenschutz; set by `VestireApp`.
struct EraseActions {
    var colorProfile: @MainActor () -> Bool = { true }
    var all: @MainActor () -> Void = {}
}

extension EnvironmentValues {
    @Entry var erase = EraseActions()
}
