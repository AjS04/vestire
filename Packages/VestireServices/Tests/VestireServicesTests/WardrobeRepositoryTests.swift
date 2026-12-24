import Foundation
import Observation
import SwiftData
import Testing
import VestireCore
@testable import VestireServices

/// The rules every version of the repository follows, so previews and tests behave like the app.
@Suite("WardrobeRepository (P4)")
@MainActor
struct WardrobeRepositoryTests {
    enum Version: CaseIterable, Sendable { case live, inMemory }

    private let container: ModelContainer
    private let images: ImageStore

    init() throws {
        container = try ModelContainer(
            for: Schema(VestireSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        images = try ImageStore(directory: temporaryFolder())
    }

    private func repository(_ version: Version) -> any WardrobeRepository {
        switch version {
        case .live: LiveWardrobeRepository(context: container.mainContext, images: images)
        case .inMemory: InMemoryWardrobeRepository(images: images)
        }
    }

    // MARK: - Items

    @Test("Starts empty", arguments: Version.allCases)
    func empty(version: Version) {
        let wardrobe = repository(version)
        #expect(wardrobe.activeItems.isEmpty && wardrobe.archivedItems.isEmpty && wardrobe.wearLogs.isEmpty)
    }

    @Test("Adding stores details and photo; the newest item comes first", arguments: Version.allCases)
    func add(version: Version) async throws {
        let wardrobe = repository(version)
        let shirt = try await wardrobe.add(.shirt, photo: .init(data: Data([1]), fileExtension: "jpg"))
        let skirt = try await wardrobe.add(.skirt, photo: nil)

        #expect(wardrobe.activeItems.map(\.id) == [skirt.id, shirt.id])
        #expect(WardrobeStore.Details(shirt) == .shirt)
        #expect(skirt.imageFileName == nil)
        let file = try #require(shirt.imageFileName)
        #expect(file.hasSuffix(".jpg"))
        #expect(try await images.load(file) == Data([1]))
    }

    @Test("Updating changes details and photo, and the old file goes", arguments: Version.allCases)
    func update(version: Version) async throws {
        let wardrobe = repository(version)
        let item = try await wardrobe.add(.shirt, photo: .init(data: Data([1]), fileExtension: "png"))
        try await wardrobe.update(item, with: .skirt, photo: .init(data: Data([2]), fileExtension: "png"), removesPhoto: false)

        #expect(wardrobe.activeItems.map(WardrobeStore.Details.init) == [.skirt])
        #expect(try await images.load(try #require(item.imageFileName)) == Data([2]))
        #expect(try await images.count() == 1)

        try await wardrobe.update(item, with: .skirt, photo: nil, removesPhoto: true)
        #expect(item.imageFileName == nil)
        #expect(try await images.count() == 0)
    }

    @Test("Archiving and restoring move the item; the last archived comes first", arguments: Version.allCases)
    func archiveAndRestore(version: Version) async throws {
        let wardrobe = repository(version)
        let shirt = try await wardrobe.add(.shirt, photo: nil)
        let skirt = try await wardrobe.add(.skirt, photo: nil)

        try wardrobe.archive(skirt)
        #expect(wardrobe.activeItems.map(\.id) == [shirt.id])
        try wardrobe.archive(shirt)
        #expect(wardrobe.activeItems.isEmpty)
        #expect(wardrobe.archivedItems.map(\.id) == [shirt.id, skirt.id])
        #expect(Set(wardrobe.allItems.map(\.id)) == [shirt.id, skirt.id])

        try wardrobe.restore(skirt)
        #expect(wardrobe.activeItems.map(\.id) == [skirt.id])
        #expect(wardrobe.archivedItems.map(\.id) == [shirt.id])
        #expect(skirt.archivedAt == nil)
    }

    @Test("Deleting removes the item and its photo; its wear entry stays", arguments: Version.allCases)
    func delete(version: Version) async throws {
        let wardrobe = repository(version)
        let shirt = try await wardrobe.add(.shirt, photo: .init(data: Data([1]), fileExtension: "png"))
        let skirt = try await wardrobe.add(.skirt, photo: nil)
        try wardrobe.wear([shirt, skirt], reasons: [])

        try await wardrobe.delete(shirt)

        #expect(wardrobe.allItems.map(\.id) == [skirt.id])
        #expect(try await images.count() == 0)
        #expect(wardrobe.wearLogs.map(\.record.itemIDs) == [[skirt.id]])
    }

    /// The crash fixed in #87: a screen that still shows a deleted item must neither read it nor find it in a list.
    @Test("An item deleted while its details are open is gone from every list at the same moment", arguments: Version.allCases)
    func deletedWhileOpen(version: Version) async throws {
        let wardrobe = repository(version)
        let open = try await wardrobe.add(.shirt, photo: .init(data: Data([1]), fileExtension: "png"))
        let other = try await wardrobe.add(.skirt, photo: nil)
        try wardrobe.archive(open)
        #expect(!open.isGone)

        let deletion = Task { try await wardrobe.delete(open) }
        // Other screens redraw whenever the deletion waits, here for the photo file.
        while !open.isGone { await Task.yield() }
        #expect(wardrobe.allItems.map(\.id) == [other.id])

        try await deletion.value
        #expect(open.isGone)
        #expect(!other.isGone)
    }

    // MARK: - Wear logs

    @Test("Wearing records an outfit once a day, undo removes the entry", arguments: Version.allCases)
    func wearAndUndo(version: Version) async throws {
        let wardrobe = repository(version)
        let shirt = try await wardrobe.add(.shirt, photo: nil)
        let skirt = try await wardrobe.add(.skirt, photo: nil)

        let log = try wardrobe.wear([shirt, skirt], reasons: ["9 °C"])
        #expect(try wardrobe.wear([skirt, shirt], reasons: []).id == log.id)
        #expect(wardrobe.wearLogs.map(\.id) == [log.id])
        #expect(log.outfit?.reasons == ["9 °C"])

        let single = try wardrobe.wear([shirt], reasons: [])
        #expect(wardrobe.wearLogs.map(\.id) == [single.id, log.id])

        try wardrobe.undoWear(log)
        #expect(wardrobe.wearLogs.map(\.id) == [single.id])
        #expect(wardrobe.activeItems.count == 2)
    }

    @Test("A single item is marked once a day, and not when it is part of a worn outfit", arguments: Version.allCases)
    func wearSingle(version: Version) async throws {
        let wardrobe = repository(version)
        let shirt = try await wardrobe.add(.shirt, photo: nil)
        let skirt = try await wardrobe.add(.skirt, photo: nil)
        let jeans = try await wardrobe.add(.jeans, photo: nil)

        #expect(try wardrobe.wearSingle(jeans) != nil)
        #expect(try wardrobe.wearSingle(jeans) == nil)
        try wardrobe.wear([shirt, skirt], reasons: [])
        #expect(try wardrobe.wearSingle(shirt) == nil)
        #expect(wardrobe.wearLogs.count == 2)
    }

    // MARK: - Observation

    @Test("Screens that show a list are told about every change to it", arguments: Version.allCases)
    func observation(version: Version) async throws {
        let wardrobe = repository(version)
        let changes = Changes()

        changes.track { _ = wardrobe.activeItems }
        let item = try await wardrobe.add(.shirt, photo: nil)
        #expect(changes.count == 1, "add")

        changes.track { _ = wardrobe.activeItems.map(\.name) }
        try await wardrobe.update(item, with: .skirt, photo: nil, removesPhoto: false)
        #expect(changes.count == 2, "update")

        changes.track { _ = wardrobe.wearLogs }
        let log = try wardrobe.wear([item], reasons: [])
        #expect(changes.count == 3, "wear")

        changes.track { _ = wardrobe.wearLogs }
        try wardrobe.undoWear(log)
        #expect(changes.count == 4, "undo")

        changes.track { _ = wardrobe.wearLogs }
        try wardrobe.wearSingle(item)
        #expect(changes.count == 5, "wear a single item")

        changes.track { _ = wardrobe.activeItems }
        try wardrobe.archive(item)
        #expect(changes.count == 6, "archive")

        changes.track { _ = wardrobe.archivedItems }
        try wardrobe.restore(item)
        #expect(changes.count == 7, "restore")

        changes.track { _ = wardrobe.activeItems }
        try await wardrobe.delete(item)
        #expect(changes.count == 8, "delete")
    }

    /// Details of an archived item show the wardrobe and the wear entries, and both stay the same when it
    /// is deleted. They must hear about it anyway, or they keep showing an item that is gone (#87).
    @Test("Every open screen is told when an archived item is deleted", arguments: Version.allCases)
    func observationOfUnchangedLists(version: Version) async throws {
        let wardrobe = repository(version)
        let item = try await wardrobe.add(.shirt, photo: nil)
        try wardrobe.archive(item)
        let changes = Changes()

        changes.track { _ = wardrobe.activeItems }
        changes.track { _ = wardrobe.wearLogs }
        try await wardrobe.delete(item)

        #expect(changes.count == 2)
    }

    // MARK: - Failed saves

    @Test("A photo that can't be written: no item without its photo")
    func photoNotWritten() async throws {
        let folder = temporaryFolder()
        let broken = try ImageStore(directory: folder)
        // A file in place of the folder, so nothing can be written into it.
        try FileManager.default.removeItem(at: folder)
        try Data().write(to: folder)
        let wardrobe = LiveWardrobeRepository(context: container.mainContext, images: broken)

        await #expect(throws: WardrobeError.photoNotWritten) {
            _ = try await wardrobe.add(.shirt, photo: .init(data: Data([1]), fileExtension: "png"))
        }
        #expect(wardrobe.activeItems.isEmpty)
        #expect(!container.mainContext.hasChanges)
    }

    @Test("Without a folder for photos nothing is added, changed or deleted")
    func noPhotoFolder() async throws {
        let item = try await repository(.live).add(.shirt, photo: nil)
        let wardrobe = LiveWardrobeRepository(context: container.mainContext, images: nil)
        await #expect(throws: WardrobeError.photosUnavailable) { _ = try await wardrobe.add(.skirt, photo: nil) }
        await #expect(throws: WardrobeError.photosUnavailable) {
            try await wardrobe.update(item, with: .skirt, photo: nil, removesPhoto: false)
        }
        await #expect(throws: WardrobeError.photosUnavailable) { try await wardrobe.delete(item) }
        #expect(wardrobe.activeItems.map(WardrobeStore.Details.init) == [.shirt])
    }
}

/// A store on disk that is opened again: what is really there after a restart, and a store that refuses to save.
@Suite("LiveWardrobeRepository on disk (P4)")
@MainActor
struct WardrobeRepositoryOnDiskTests {
    private let folder = temporaryFolder()
    private let images: ImageStore

    init() throws {
        images = try ImageStore(directory: folder.appending(path: "Images", directoryHint: .isDirectory))
    }

    private func open(allowsSave: Bool = true) throws -> LiveWardrobeRepository {
        let configuration = ModelConfiguration(url: folder.appending(path: "Test.store"), allowsSave: allowsSave)
        let container = try ModelContainer(for: Schema(VestireSchema.models), configurations: configuration)
        return LiveWardrobeRepository(context: container.mainContext, images: images)
    }

    /// Shirt (with photo) and skirt, worn together; jeans in the archive.
    private func fill() async throws {
        let wardrobe = try open()
        let shirt = try await wardrobe.add(.shirt, photo: .init(data: Data([1]), fileExtension: "png"))
        let skirt = try await wardrobe.add(.skirt, photo: nil)
        try wardrobe.archive(try await wardrobe.add(.jeans, photo: nil))
        try wardrobe.wear([shirt, skirt], reasons: ["9 °C"])
    }

    @Test("Everything is still there after a restart")
    func restart() async throws {
        try await fill()
        let wardrobe = try open()
        #expect(wardrobe.activeItems.map(\.name) == ["Roter Rock", "Hemd"])
        #expect(wardrobe.archivedItems.map(\.name) == ["Jeans"])
        #expect(wardrobe.wearLogs.map(\.record.itemIDs) == [Set(wardrobe.activeItems.map(\.id))])
    }

    enum Operation: CaseIterable, Sendable { case add, update, archive, restore, delete, wear, wearAgain, wearSingle, undoWear }

    @Test("A failed save leaves nothing half-saved, neither in the lists nor for the next save", arguments: Operation.allCases)
    func failedSave(operation: Operation) async throws {
        try await fill()
        let wardrobe = try open(allowsSave: false)
        let before = Snapshot(wardrobe)
        let photo = WardrobeStore.Photo(data: Data([2]), fileExtension: "png")
        let shirt = try #require(wardrobe.activeItems.last), skirt = try #require(wardrobe.activeItems.first)
        let jeans = try #require(wardrobe.archivedItems.first), log = try #require(wardrobe.wearLogs.first)

        await #expect(throws: (any Error).self) {
            switch operation {
            case .add: try await wardrobe.add(.jeans, photo: photo)
            case .update: try await wardrobe.update(shirt, with: .jeans, photo: photo, removesPhoto: false)
            case .archive: try wardrobe.archive(shirt)
            case .restore: try wardrobe.restore(jeans)
            case .delete: try await wardrobe.delete(shirt)
            case .wear: try wardrobe.wear([skirt], reasons: ["neu"])
            // The same outfit on another day: a new entry for an outfit that is already stored.
            case .wearAgain: try WearTracker.wear([shirt, skirt], on: .now.addingTimeInterval(2 * 86_400), in: wardrobe.context)
            case .wearSingle: try wardrobe.wearSingle(jeans)
            case .undoWear: try wardrobe.undoWear(log)
            }
        }

        #expect(Snapshot(wardrobe) == before)
        // The items on screen can still be read, and the photo files are the same as before.
        #expect(!shirt.isGone && !jeans.isGone)
        #expect(try await images.count() == 1)
        #expect(try await images.load(try #require(shirt.imageFileName)) == Data([1]))
        // What the next save would write.
        #expect(wardrobe.context.insertedModelsArray.isEmpty)
        #expect(wardrobe.context.deletedModelsArray.isEmpty)
        #expect(try Snapshot(open()) == before)
    }

    /// Everything the screens show, as values.
    private struct Snapshot: Equatable {
        let active: [WardrobeStore.Details], archived: [WardrobeStore.Details]
        let files: [String?], archivedAt: [Date?], logs: [WearRecord]
        /// The other side of each link: on macOS 26 a rollback alone leaves a new outfit or entry in there.
        let outfitCounts: [Int], logCounts: [Int?]

        @MainActor
        init(_ wardrobe: any WardrobeRepository) {
            active = wardrobe.activeItems.map(WardrobeStore.Details.init)
            archived = wardrobe.archivedItems.map(WardrobeStore.Details.init)
            files = wardrobe.allItems.map(\.imageFileName)
            archivedAt = wardrobe.allItems.map(\.archivedAt)
            logs = wardrobe.wearLogs.map(\.record)
            outfitCounts = wardrobe.allItems.map(\.outfits.count)
            logCounts = wardrobe.wearLogs.map { $0.outfit?.wearLogs.count }
        }
    }
}

// MARK: - Helpers

private func temporaryFolder() -> URL {
    FileManager.default.temporaryDirectory.appending(path: "WardrobeRepositoryTests-\(UUID().uuidString)", directoryHint: .notDirectory)
}

/// Counts how often something that was read has changed, like a screen that redraws.
private final class Changes: @unchecked Sendable {
    private(set) var count = 0

    @MainActor
    func track(_ read: () -> Void) {
        withObservationTracking(read) { self.count += 1 }
    }
}

private extension WardrobeStore.Details {
    static let shirt = Self(name: "Hemd", category: .oberteil, colorHex: "#F5F2EA", seasons: [.sommer], brand: "Uniqlo", size: "M")
    static let skirt = Self(name: "Roter Rock", category: .rock, colorHex: "#B5485D", seasons: [.herbst], brand: nil, size: nil)
    static let jeans = Self(name: "Jeans", category: .hose, colorHex: "#2E3A59", seasons: Set(Season.allCases), brand: nil, size: nil)
}
