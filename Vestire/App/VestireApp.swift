import SwiftUI
import SwiftData
import VestireCore

@main
struct VestireApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
        }
        .modelContainer(for: VestireSchema.models)
    }
}
