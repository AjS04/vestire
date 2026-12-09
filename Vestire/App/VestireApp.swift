import SwiftUI
import SwiftData
import VestireCore

@main
struct VestireApp: App {
    @State private var weather = WeatherModel()

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environment(weather)
        }
        .modelContainer(for: VestireSchema.models)
    }
}
