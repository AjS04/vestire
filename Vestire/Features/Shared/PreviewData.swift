import SwiftData
import VestireCore

/// In-memory SwiftData containers for SwiftUI previews.
@MainActor
enum PreviewData {
    static func container(withSamples: Bool = true) -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        do {
            let container = try ModelContainer(
                for: ClothingItem.self, Outfit.self, WearLog.self,
                configurations: configuration
            )
            if withSamples {
                for item in ClothingItem.makeSamples() {
                    container.mainContext.insert(item)
                }
            }
            return container
        } catch {
            fatalError("Preview container failed: \(error)")
        }
    }
}
