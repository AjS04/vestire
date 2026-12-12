import SwiftUI
import SwiftData
import VestireCore

@main
struct VestireApp: App {
    @State private var weather = WeatherModel()
    @State private var colorProfile = ColorProfileModel()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(weather)
                .environment(colorProfile)
        }
        .modelContainer(for: VestireSchema.models)
    }
}
