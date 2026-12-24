import Foundation
import SwiftData
import Testing
import VestireCore
@testable import VestireServices

/// P-01: after deleting, nothing is left on disk or in the defaults.
@MainActor
@Suite("DataEraser (P-01)")
final class DataEraserTests {
    private let root = FileManager.default.temporaryDirectory
        .appending(path: "DataEraserTests-\(UUID().uuidString)", directoryHint: .isDirectory)
    private let suite = "DataEraserTests.\(UUID().uuidString)"
    private let defaults: UserDefaults
    private let locations: StorageLocations
    private let eraser: DataEraser

    init() throws {
        defaults = try #require(UserDefaults(suiteName: suite))
        let base = StorageLocations(root: root)
        locations = StorageLocations(
            applicationSupport: base.applicationSupport, caches: base.caches, temporary: base.temporary,
            systemState: [root.appending(path: "Snapshots", directoryHint: .isDirectory)]
        )
        eraser = DataEraser(locations: locations, defaults: defaults, defaultsDomain: suite)
    }

    deinit {
        UserDefaults.standard.removePersistentDomain(forName: suite)
        try? FileManager.default.removeItem(at: root)
    }

    /// Stores something in every place the app uses, through the real stores.
    private func fillEverything() async throws {
        try locations.prepare()
        do {
            let container = try ModelContainer(for: Schema(VestireSchema.models), configurations: ModelConfiguration(url: locations.store))
            let items = ClothingItem.makeSamples()
            items.forEach(container.mainContext.insert)
            try WearTracker.wear(Array(items.prefix(3)), in: container.mainContext)
            try container.mainContext.save()
        }
        try await ImageStore(directory: locations.images).save(Data("photo".utf8))
        for folder in [locations.caches, locations.temporary] + locations.systemState {
            let nested = folder.appending(path: "nested", directoryHint: .isDirectory)
            try FileManager.default.createDirectory(at: nested, withIntermediateDirectories: true)
            try Data("x".utf8).write(to: nested.appending(path: "file"))
        }

        let colors = ColorProfileStore(defaults: defaults)
        colors.profile = ColorProfile(result: .winter, feedback: .fits, source: .selfie)
        colors.consentDate = .now
        colors.runningStep = .allCases.first
        let today = TodayStore(defaults: defaults)
        today.choice = TodayChoice(date: .now, itemIDs: [UUID()])
        today.firstSuggestion = TodayChoice(date: .now, itemIDs: [UUID()])
        today.accessory = DayAccessory(date: .now, itemID: UUID())
        today.save(OutfitFeedback(date: .now, itemIDs: [UUID()], answer: .fits))
        let weather = WeatherStore(defaults: defaults)
        weather.settings = WeatherSettings(isEnabled: false)
        weather.cache(PermissionStatusTests.reading, for: WeatherSettings())
        CalendarStore(defaults: defaults).settings = CalendarSettings(isConnected: true, selectedIDs: ["arbeit"])
        var learning = CategoryLearning()
        learning.record(chosen: .rock, suggested: nil, labels: [ClassificationLabel("clothing", confidence: 0.9)])
        CategoryLearningStore(defaults: defaults).learning = learning
        defaults.set(true, forKey: AppDefaults.onboardingKey)
        defaults.set(AppearanceSetting.dark.rawValue, forKey: AppearanceSetting.key)
    }

    private func contents(_ folder: URL) throws -> [String] {
        try FileManager.default.contentsOfDirectory(atPath: folder.path(percentEncoded: false)).sorted()
    }

    private var storedKeys: Set<String> { Set((defaults.persistentDomain(forName: suite) ?? [:]).keys) }

    @Test("The setup fills every registered key, so the tests below check all of them")
    func setupIsComplete() async throws {
        try await fillEverything()
        #expect(storedKeys == Set(AppDefaults.allKeys))
        #expect(AppDefaults.allKeys.count == Set(AppDefaults.allKeys).count)
    }

    @Test("Alle App-Daten löschen: folders are empty, defaults are cleared")
    func eraseAll() async throws {
        try await fillEverything()
        defaults.set("left by a framework", forKey: "unknown")
        #expect(try contents(locations.applicationSupport).contains("default.store"))

        try eraser.eraseAll()

        for folder in [locations.applicationSupport, locations.caches, locations.temporary] + locations.systemState {
            #expect(try contents(folder) == [], "\(folder.lastPathComponent)")
        }
        #expect(storedKeys == [])
        #expect(ColorProfileStore(defaults: defaults).profile == nil)
        #expect(TodayStore(defaults: defaults).feedback.isEmpty)
        #expect(TodayStore(defaults: defaults).firstSuggestion == nil)
        #expect(TodayStore(defaults: defaults).accessory == nil)
        #expect(CategoryLearningStore(defaults: defaults).learning.isEmpty)
        #expect(WeatherStore(defaults: defaults).settings == WeatherSettings())
    }

    @Test("Afterwards a new, empty wardrobe can be created and used")
    func startAgain() async throws {
        let images = try ImageStore(directory: locations.images)
        try await fillEverything()
        try eraser.eraseAll()

        try locations.prepare()
        let container = try ModelContainer(for: Schema(VestireSchema.models), configurations: ModelConfiguration(url: locations.store))
        #expect(try container.mainContext.fetchCount(FetchDescriptor<ClothingItem>()) == 0)
        #expect(try container.mainContext.fetchCount(FetchDescriptor<WearLog>()) == 0)
        container.mainContext.insert(ClothingItem(name: "Neu", category: .hose, colorHex: "#000000"))
        try container.mainContext.save()
        // The shared image store is older than the deletion.
        let name = try await images.save(Data("new".utf8))
        #expect(try await images.load(name) == Data("new".utf8))
    }

    @Test("Selfies und Farbprofil löschen: only the colour profile and temporary files go")
    func eraseColorProfile() async throws {
        try await fillEverything()
        let before = try contents(locations.applicationSupport)

        try eraser.eraseColorProfile()

        #expect(storedKeys == Set(AppDefaults.allKeys).subtracting(ColorProfileStore.keys))
        #expect(try contents(locations.temporary) == [])
        #expect(try contents(locations.applicationSupport) == before)
        #expect(try contents(locations.images).count == 1)
    }

    @Test("The database and its side files are protected until the first unlock (V2)", .enabled(if: FileProtectionSupport.isAvailable))
    func databaseIsProtected() throws {
        try locations.prepare()
        for suffix in ["", "-wal"] {
            let path = locations.store.path(percentEncoded: false) + suffix
            try Data([0x01]).write(to: URL(filePath: path))
            // New files already have this level on macOS, so start with another one.
            try FileManager.default.setAttributes([.protectionKey: FileProtectionType.complete], ofItemAtPath: path)
        }
        try locations.protectStore()
        for suffix in ["", "-wal"] {
            let attributes = try FileManager.default.attributesOfItem(atPath: locations.store.path(percentEncoded: false) + suffix)
            #expect(attributes[.protectionKey] as? FileProtectionType == .completeUntilFirstUserAuthentication)
        }
    }

    @Test("Deleting without any data is fine")
    func nothingStored() throws {
        try eraser.eraseAll()
        try eraser.eraseColorProfile()
        #expect(storedKeys == [])
    }
}
