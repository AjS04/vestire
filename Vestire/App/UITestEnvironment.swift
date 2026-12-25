#if DEBUG
import Foundation
import SwiftData
import VestireCore
import VestireServices

/// Isolated data for the UI tests (target `VestireUITests`), switched on by launch arguments.
/// Uses its own defaults and its own folder (`StorageLocations.current`), so running the tests never
/// touches the data of the installed app, not even "Alle App-Daten löschen".
/// Weather is fixed: no network and no location prompt. Not part of Release builds.
@MainActor
struct UITestEnvironment {
    /// Keep in sync with `VestireApp` in `VestireUITests/Support/VestireApp.swift`.
    private enum Argument {
        static let enable = "-uitest"
        /// Start without any stored data.
        static let reset = "-uitest-reset"
        /// Start with the twelve sample items. Use together with `reset`.
        static let samples = "-uitest-samples"
        /// Also a neutral belt, which goes with every outfit in any weather (#152). Use together with `samples`.
        static let accessory = "-uitest-accessory"
        /// Archive all sample items (K-09). Use together with `samples`.
        static let archived = "-uitest-archived"
        /// Every item was worn 12 days ago, whatever is suggested today. Use together with `samples`.
        static let history = "-uitest-history"
        /// Outfits and single items worn in the last weeks, for Statistik. Use together with `samples`.
        static let month = "-uitest-month"
        /// Start with the colour profile "Klarer Winter".
        static let profile = "-uitest-profile"
        /// Start in "Dunkel".
        static let dark = "-uitest-dark"
        /// Keep each analysis step visible long enough to close the app during it.
        static let slowAnalysis = "-uitest-slow-analysis"
        /// Weather from 4 hours ago, refreshing failed offline ("veraltet", Beleg D3).
        static let staleWeather = "-uitest-weather-stale"
        /// No weather known and refreshing failed offline.
        static let noWeather = "-uitest-weather-offline"
        /// iOS has never asked for the location (the weather stays fixed).
        static let locationUnasked = "-uitest-location-unasked"
        /// The database file is damaged, so it can't be opened (`StoreFailedView`). Use with `reset`.
        static let brokenStore = "-uitest-broken-store"
    }

    private static let suiteName = "de.hszg.vestire.uitests"
    private static let arguments = ProcessInfo.processInfo.arguments

    /// `nil` in a normal launch.
    static let current: UITestEnvironment? = arguments.contains(Argument.enable) ? UITestEnvironment() : nil

    nonisolated static var analysisStepTime: Duration? {
        ProcessInfo.processInfo.arguments.contains(Argument.slowAnalysis) ? .seconds(4) : nil
    }

    let defaults: UserDefaults
    let eraser: DataEraser

    private init() {
        guard let defaults = UserDefaults(suiteName: Self.suiteName) else { fatalError("No defaults for UI tests") }
        self.defaults = defaults
        eraser = DataEraser(defaults: defaults, defaultsDomain: Self.suiteName)
        do {
            if Self.arguments.contains(Argument.reset) { try eraser.eraseAll() }
            if Self.arguments.contains(Argument.dark) {
                defaults.set(AppearanceSetting.dark.rawValue, forKey: AppearanceSetting.key)
            }
            if Self.arguments.contains(Argument.profile) {
                ColorProfileStore(defaults: defaults).profile = ColorProfile(result: .winter, feedback: .fits, source: .questionnaire)
            }
            if Self.arguments.contains(Argument.brokenStore) {
                try StorageLocations.current.prepare()
                try Self.damageStore()
            } else {
                let container = try AppData.makeContainer()
                if Self.arguments.contains(Argument.samples) {
                    var samples = ClothingItem.makeSamples()
                    if Self.arguments.contains(Argument.accessory) {
                        samples.append(ClothingItem(
                            name: "Ledergürtel", category: .accessoire, colorHex: "#6B4E3D", traits: GarmentTraits(kind: .guertel)
                        ))
                    }
                    // The outfit of the day depends on the IDs: fixed ones suggest the same on every start of a day.
                    for (index, item) in samples.enumerated() {
                        item.id = UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", index + 1))!
                    }
                    samples.forEach(container.mainContext.insert)
                    if Self.arguments.contains(Argument.archived) { samples.forEach { $0.archive() } }
                    if Self.arguments.contains(Argument.history),
                       let date = Calendar.current.date(byAdding: .day, value: -12, to: .now) {
                        try WearTracker.wear(samples, on: date, in: container.mainContext)
                    }
                    if Self.arguments.contains(Argument.month) {
                        try WearTracker.wearSampleHistory(samples, in: container.mainContext)
                    }
                    try container.mainContext.save()
                }
            }
        } catch {
            fatalError("UI test store failed: \(error)")
        }
    }

    /// Replaces the database with bytes SQLite can't read; "Alle App-Daten löschen" removes them.
    private static func damageStore() throws {
        let store = StorageLocations.current.store
        for suffix in ["-wal", "-shm"] {
            try? FileManager.default.removeItem(at: URL(fileURLWithPath: store.path(percentEncoded: false) + suffix))
        }
        try Data(repeating: 0x42, count: 8192).write(to: store)
    }

    private static var weather: WeatherStatus {
        if arguments.contains(Argument.noWeather) { return .unavailable(.offline) }
        let reading = { (age: TimeInterval) in
            WeatherSnapshot(
                context: WeatherContext(temperatureC: 18, isRaining: false),
                observedAt: .now.addingTimeInterval(-age), stationName: "Görlitz"
            )
        }
        if arguments.contains(Argument.staleWeather) { return .stale(reading(4 * 3600), .offline) }
        return .current(reading(0))
    }

    /// What is stored now; after "Alle App-Daten löschen" nothing.
    func makeData() throws -> AppData {
        let container = try AppData.makeContainer()
        return AppData(container: container, dependencies: Dependencies(
            wardrobe: LiveWardrobeRepository(context: container.mainContext),
            weather: .preview(
                Self.weather,
                authorization: Self.arguments.contains(Argument.locationUnasked) ? .notDetermined : .allowed
            ),
            colorProfile: ColorProfileModel(store: ColorProfileStore(defaults: defaults)),
            // The iOS permission is real, so the tests go through the prompt; calendars and events are fixed.
            calendar: CalendarModel(source: PreviewCalendarSource(authorization: nil), store: CalendarStore(defaults: defaults)),
            today: TodayModel(store: TodayStore(defaults: defaults))
        ))
    }
}
#endif
