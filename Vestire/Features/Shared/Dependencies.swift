import Observation
import SwiftUI
import VestireCore
import VestireServices

/// What the view models work with: the wardrobe, and everything the app knows about today.
/// One object for all screens, created with the loaded data (`AppData`). Previews pass a wardrobe in memory.
@MainActor
@Observable
final class Dependencies {
    let wardrobe: any WardrobeRepository
    let weather: WeatherModel
    let colorProfile: ColorProfileModel
    let calendar: CalendarModel
    let today: TodayModel

    init(
        wardrobe: any WardrobeRepository, weather: WeatherModel, colorProfile: ColorProfileModel, calendar: CalendarModel,
        today: TodayModel
    ) {
        self.wardrobe = wardrobe
        self.weather = weather
        self.colorProfile = colorProfile
        self.calendar = calendar
        self.today = today
    }

    /// The outfit rules for today. The same for every screen, so all of them rank outfits the same way.
    var request: OutfitRequest {
        .today(weather: weather, colorProfile: colorProfile, calendar: calendar, today: today, wearLogs: wardrobe.wearLogs)
    }
}

extension View {
    /// Hands the dependencies to the tabs, and the single models to Profil and the onboarding.
    func dependencies(_ dependencies: Dependencies) -> some View {
        environment(dependencies)
            .environment(dependencies.weather)
            .environment(dependencies.colorProfile)
            .environment(dependencies.calendar)
            .environment(dependencies.today)
    }
}
