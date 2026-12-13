import SwiftUI
import SwiftData
import VestireCore

@main
struct VestireApp: App {
    @State private var weather = WeatherModel()
    @State private var colorProfile = ColorProfileModel()
    @State private var today = TodayModel()

    var body: some Scene {
        WindowGroup {
            #if DEBUG
            if let test = UITestEnvironment.current {
                RootView()
                    .environment(test.weather)
                    .environment(test.colorProfile)
                    .environment(test.today)
                    .modelContainer(test.container)
                    .defaultAppStorage(test.defaults)
            } else {
                root
            }
            #else
            root
            #endif
        }
    }

    private var root: some View {
        RootView()
            .environment(weather)
            .environment(colorProfile)
            .environment(today)
            .modelContainer(for: VestireSchema.models)
    }
}
