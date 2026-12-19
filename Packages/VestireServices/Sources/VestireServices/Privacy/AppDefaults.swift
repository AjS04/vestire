import Foundation

/// Every `UserDefaults` key the app owns. A new key must be added here, otherwise it would survive
/// "Alle App-Daten löschen" (P-01); `StorageRegistryTests` fails until it is listed.
public enum AppDefaults {
    /// Set when the onboarding was finished or closed. Without it the app starts with the onboarding.
    public static let onboardingKey = "hasCompletedOnboarding"

    /// Removed by "Selfies und Farbprofil löschen".
    static let colorProfileKeys = ColorProfileStore.keys

    /// Removed by "Alle App-Daten löschen".
    static let allKeys = colorProfileKeys + TodayStore.keys + WeatherStore.keys + CalendarStore.keys + CategoryLearningStore.keys + [onboardingKey, AppearanceSetting.key]
}
