import SwiftUI
import VestireCore
import VestireServices

extension Dependencies {
    /// For previews: a wardrobe in memory (the twelve sample items unless another one is given) and fixed weather.
    static func preview(
        _ type: ColorType? = nil,
        wardrobe: InMemoryWardrobeRepository = InMemoryWardrobeRepository(samples: true),
        weather: WeatherStatus = .loading,
        calendar: CalendarModel = .preview()
    ) -> Dependencies {
        Dependencies(
            wardrobe: wardrobe, weather: .preview(weather), colorProfile: .preview(type), calendar: calendar, today: .preview()
        )
    }
}

/// Creates the dependencies once and hands them to the screen, like the app does.
struct DependenciesPreview<Screen: View>: View {
    @State private var dependencies: Dependencies
    private let screen: (Dependencies) -> Screen

    init(_ dependencies: Dependencies = .preview(), @ViewBuilder screen: @escaping (Dependencies) -> Screen) {
        _dependencies = State(initialValue: dependencies)
        self.screen = screen
    }

    var body: some View {
        screen(dependencies).dependencies(dependencies)
    }
}
