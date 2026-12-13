import Foundation
import VestireCore

extension OutfitRequest {
    /// Items worn in the last 3 days are avoided.
    private static let recentDays = 3

    /// Everything the app knows about today. Shared, so Heute and Kleidungsdetail rank the same way.
    /// Today's own logs are left out, so wearing (or undoing) never changes today's suggestion.
    @MainActor
    static func today(weather: WeatherModel, colorProfile: ColorProfileModel, wearLogs: [WearLog]) -> OutfitRequest {
        OutfitRequest(
            date: .now,
            weather: weather.displayStatus.context,
            palette: colorProfile.profile?.palette ?? [],
            paletteWeight: colorProfile.profile?.paletteWeight ?? defaultPaletteWeight,
            recentlyWorn: WearTracker.recentlyWorn(
                before: .now, days: recentDays, in: wearLogs.map(\.record), calendar: .current
            )
        )
    }
}
