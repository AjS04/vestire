#if DEBUG
import Foundation
import SwiftData
import VestireCore
import VestireServices

/// Isolated data for the UI tests (target `VestireUITests`), switched on by launch arguments.
/// Uses its own defaults and its own store on disk, so running the tests never touches the data of
/// the installed app. Only photo files share the normal folder; a test that adds one deletes it.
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
        /// Archive all sample items (K-09). Use together with `samples`.
        static let archived = "-uitest-archived"
        /// Pullover, jeans and sneakers were worn 12 days ago. Use together with `samples`.
        static let history = "-uitest-history"
        /// Keep each analysis step visible long enough to close the app during it.
        static let slowAnalysis = "-uitest-slow-analysis"
    }

    private static let suiteName = "de.hszg.vestire.uitests"
    private static let arguments = ProcessInfo.processInfo.arguments

    /// `nil` in a normal launch.
    static let current: UITestEnvironment? = arguments.contains(Argument.enable) ? UITestEnvironment() : nil

    nonisolated static var analysisStepTime: Duration? {
        ProcessInfo.processInfo.arguments.contains(Argument.slowAnalysis) ? .seconds(4) : nil
    }

    let defaults: UserDefaults
    let container: ModelContainer
    let weather: WeatherModel
    let colorProfile: ColorProfileModel
    let today: TodayModel

    private init() {
        guard let defaults = UserDefaults(suiteName: Self.suiteName) else { fatalError("No defaults for UI tests") }
        let folder = URL.applicationSupportDirectory.appending(path: "UITests", directoryHint: .isDirectory)
        if Self.arguments.contains(Argument.reset) {
            defaults.removePersistentDomain(forName: Self.suiteName)
            try? FileManager.default.removeItem(at: folder)
        }
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            container = try ModelContainer(
                for: Schema(VestireSchema.models),
                configurations: ModelConfiguration(url: folder.appending(path: "wardrobe.store"))
            )
            if Self.arguments.contains(Argument.samples) {
                let samples = ClothingItem.makeSamples()
                samples.forEach(container.mainContext.insert)
                if Self.arguments.contains(Argument.archived) { samples.forEach { $0.archive() } }
                if Self.arguments.contains(Argument.history),
                   let date = Calendar.current.date(byAdding: .day, value: -12, to: .now) {
                    try WearTracker.wear([samples[1], samples[3], samples[9]], on: date, in: container.mainContext)
                }
                try container.mainContext.save()
            }
        } catch {
            fatalError("UI test store failed: \(error)")
        }
        self.defaults = defaults
        weather = .preview(.current(WeatherSnapshot(
            context: WeatherContext(temperatureC: 18, isRaining: false), observedAt: .now, stationName: "Görlitz"
        )))
        colorProfile = ColorProfileModel(store: ColorProfileStore(defaults: defaults))
        today = TodayModel(store: TodayStore(defaults: defaults))
    }
}
#endif
