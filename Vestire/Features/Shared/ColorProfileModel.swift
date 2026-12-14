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
    /// Set when the app was closed during a selfie analysis: the step it had reached (A-05).
    private(set) var interruptedStep: ColorAnalysisStep?

    private let store: ColorProfileStore

    init(store: ColorProfileStore = ColorProfileStore()) {
        self.store = store
        profile = store.profile
        consentDate = store.consentDate
        interruptedStep = store.runningStep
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

    /// Remembers the running step, so the next launch notices an interrupted analysis. `nil` = finished.
    func setRunningStep(_ step: ColorAnalysisStep?) {
        store.runningStep = step
    }

    /// The user has seen "Analyse unterbrochen" and decided how to go on.
    func clearInterruption() {
        guard interruptedStep != nil else { return }
        interruptedStep = nil
        store.runningStep = nil
    }

    /// Use `AppSession.eraseColorProfile()` in the app, which also empties the temporary files.
    func deleteAll() {
        store.deleteAll()
        interruptedStep = nil
        profile = nil
        consentDate = nil
    }
}
