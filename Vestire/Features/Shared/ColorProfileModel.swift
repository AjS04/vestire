import Foundation
import Observation
import VestireCore
import VestireServices

/// Shared colour profile for onboarding, Heute and Profil. Injected via `.environment`.
@MainActor
@Observable
final class ColorProfileModel {
    private(set) var profile: ColorProfile?
    /// When the user agreed to the selfie analysis; `nil` = the camera must not be requested.
    private(set) var consentDate: Date?

    private let store: ColorProfileStore

    init(store: ColorProfileStore = ColorProfileStore()) {
        self.store = store
        profile = store.profile
        consentDate = store.consentDate
    }

    static func preview(_ type: ColorType? = nil) -> ColorProfileModel {
        let defaults = UserDefaults(suiteName: "ColorProfileModel.preview.\(UUID().uuidString)")!
        let store = ColorProfileStore(defaults: defaults)
        store.profile = type.map { ColorProfile(result: $0, feedback: .fits, source: .questionnaire) }
        return ColorProfileModel(store: store)
    }

    func save(_ profile: ColorProfile) {
        store.profile = profile
        self.profile = profile
    }

    func giveConsent() {
        let now = Date.now
        store.consentDate = now
        consentDate = now
    }

    func deleteAll() {
        store.deleteAll()
        profile = nil
        consentDate = nil
    }
}
