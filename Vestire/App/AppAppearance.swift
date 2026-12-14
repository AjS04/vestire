import SwiftUI
import VestireServices

/// Applies the choice from Profil → Erscheinungsbild to the whole app, including sheets and dialogs.
struct AppAppearance: ViewModifier {
    @AppStorage(AppearanceSetting.key) private var appearance = AppearanceSetting.system

    func body(content: Content) -> some View {
        content.preferredColorScheme(appearance.colorScheme)
    }
}

extension AppearanceSetting {
    /// `nil` follows the iPhone.
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}
