import Foundation
import Testing
import VestireCore
@testable import VestireServices

@Suite("ColorProfileStore")
struct ColorProfileStoreTests {
    private let suiteName = "ColorProfileStoreTests-\(UUID().uuidString)"
    private static let date = Date(timeIntervalSince1970: 1_800_000_000)

    private func makeStore() -> ColorProfileStore {
        ColorProfileStore(defaults: UserDefaults(suiteName: suiteName)!)
    }

    @Test("Empty at first start")
    func empty() {
        #expect(makeStore().profile == nil)
        #expect(makeStore().consentDate == nil)
    }

    @Test("Profile with feedback answer is still there after a restart")
    func saveProfile() {
        let profile = ColorProfile(result: .herbst, feedback: .unsure, source: .questionnaire, createdAt: Self.date)
        makeStore().profile = profile
        #expect(makeStore().profile == profile)
        #expect(makeStore().profile?.feedback == .unsure)
        #expect(makeStore().profile?.paletteWeight == 1)
    }

    @Test("Consent keeps its timestamp and is independent of the profile")
    func consent() {
        makeStore().consentDate = Self.date
        #expect(makeStore().consentDate == Self.date)
        #expect(makeStore().profile == nil)
    }

    @Test("Setting nil removes the profile, consent stays")
    func removeProfile() {
        let store = makeStore()
        store.consentDate = Self.date
        store.profile = ColorProfile(result: .winter, feedback: .fits, source: .questionnaire, createdAt: Self.date)
        store.profile = nil
        #expect(store.profile == nil)
        #expect(store.consentDate == Self.date)
    }

    @Test("Unreadable data counts as no profile")
    func corrupt() {
        UserDefaults(suiteName: suiteName)!.set(Data("x".utf8), forKey: ColorProfileStore.profileKey)
        #expect(makeStore().profile == nil)
    }

    @Test("The running step survives a restart until it is cleared", arguments: ColorAnalysisStep.allCases)
    func runningStep(step: ColorAnalysisStep) {
        #expect(makeStore().runningStep == nil)
        makeStore().runningStep = step
        #expect(makeStore().runningStep == step)
        #expect(makeStore().profile == nil)
        makeStore().runningStep = nil
        #expect(makeStore().runningStep == nil)
    }

    @Test("Delete all clears profile, consent and the analysis flag")
    func deleteAll() {
        let store = makeStore()
        store.profile = ColorProfile(result: .winter, feedback: .fits, source: .questionnaire, createdAt: Self.date)
        store.consentDate = Self.date
        store.runningStep = .undertone
        store.deleteAll()
        #expect(store.profile == nil)
        #expect(store.consentDate == nil)
        #expect(store.runningStep == nil)
    }
}
