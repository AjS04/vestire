import SwiftData
import VestireCore

/// In-memory SwiftData containers for SwiftUI previews.
@MainActor
enum PreviewData {
    /// - Parameters:
    ///   - wornToday: also records an outfit (shirt, jeans, sneakers) as worn today.
    ///   - wornThisMonth: also records outfits of the last weeks, for Statistik.
    static func container(withSamples: Bool = true, wornToday: Bool = false, wornThisMonth: Bool = false) -> ModelContainer {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        do {
            let container = try ModelContainer(
                for: ClothingItem.self, Outfit.self, WearLog.self,
                configurations: configuration
            )
            if withSamples {
                let samples = ClothingItem.makeSamples()
                for item in samples {
                    container.mainContext.insert(item)
                }
                if wornThisMonth { try WearTracker.wearSampleHistory(samples, in: container.mainContext) }
                if wornToday {
                    try WearTracker.wear([samples[0], samples[3], samples[9]], in: container.mainContext)
                }
            }
            return container
        } catch {
            fatalError("Preview container failed: \(error)")
        }
    }
}
