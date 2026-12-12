#if DEBUG
import Foundation
import SwiftData
import VestireCore
import VestireServices

/// Isolated data for the UI tests (target `VestireUITests`), switched on by launch arguments.
/// Uses its own defaults and its own store on disk, so running the tests never touches the data of
/// the installed app. Weather is fixed: no network and no location prompt. Not part of Release builds.
@MainActor
struct UITestEnvironment {
    /// Keep in sync with `VestireApp` in `VestireUITests/Support/VestireApp.swift`.
    private enum Argument {
        static let enable = "-uitest"
        /// Start without any stored data.
        static let reset = "-uitest-reset"
        /// Start with the twelve sample items. Use together with `reset`.
        static let samples = "-uitest-samples"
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
                ClothingItem.makeSamples().forEach(container.mainContext.insert)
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
    }
}
#endif
