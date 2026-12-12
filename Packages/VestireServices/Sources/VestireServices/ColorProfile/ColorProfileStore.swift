import Foundation
import VestireCore

/// Persists the colour profile and the selfie consent in `UserDefaults` (decision O7).
/// Device only. The answer to "Passt das zu dir?" is part of the profile.
public struct ColorProfileStore: @unchecked Sendable {
    // UserDefaults is thread-safe; it is just not annotated as Sendable.
    private let defaults: UserDefaults

    static let profileKey = "color.profile"
    static let consentKey = "color.selfieConsentDate"

    public init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// `nil` until the user confirmed a result.
    public var profile: ColorProfile? {
        get {
            defaults.data(forKey: Self.profileKey).flatMap { try? JSONDecoder().decode(ColorProfile.self, from: $0) }
        }
        nonmutating set {
            guard let newValue, let data = try? JSONEncoder().encode(newValue) else {
                defaults.removeObject(forKey: Self.profileKey)
                return
            }
            defaults.set(data, forKey: Self.profileKey)
        }
    }

    /// When the user agreed to the selfie analysis. Without it the camera is never requested (A-01).
    public var consentDate: Date? {
        get { defaults.object(forKey: Self.consentKey) as? Date }
        nonmutating set { defaults.set(newValue, forKey: Self.consentKey) }
    }

    /// Removes profile and consent (used by "Alle App-Daten löschen", P-01).
    public func deleteAll() {
        defaults.removeObject(forKey: Self.profileKey)
        defaults.removeObject(forKey: Self.consentKey)
    }
}
