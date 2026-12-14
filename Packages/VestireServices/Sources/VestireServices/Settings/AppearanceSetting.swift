/// Profil → Erscheinungsbild (P-05): follow the iPhone, or always Light or Dark.
public enum AppearanceSetting: String, CaseIterable, Sendable {
    case system, light, dark

    /// `UserDefaults` key, deleted with "Alle App-Daten löschen" (`AppDefaults`).
    public static let key = "appearance"

    public var label: String {
        switch self {
        case .system: "System"
        case .light: "Hell"
        case .dark: "Dunkel"
        }
    }
}
