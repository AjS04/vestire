import Testing
@testable import VestireCore

@Suite("Which screen opens before the selfie (A-01, A-04)")
struct SelfieEntryTests {
    @Test("Without consent the consent sheet comes first, even if the camera is refused")
    func consentFirst() {
        #expect(SelfieEntry.next(hasConsent: false, cameraDenied: false) == .consent)
        #expect(SelfieEntry.next(hasConsent: false, cameraDenied: true) == .consent)
    }

    @Test("A refused camera gets its own screen instead of an empty camera (A-04)")
    func refusedCamera() {
        #expect(SelfieEntry.next(hasConsent: true, cameraDenied: true) == .cameraDenied)
        #expect(SelfieEntry.next(hasConsent: true, cameraDenied: false) == .camera)
    }

    @Test("Back from the iOS settings the camera opens only if it is allowed now (A-04)")
    func backFromSettings() {
        #expect(SelfieEntry.afterSettings(cameraDenied: false) == .camera)
        #expect(SelfieEntry.afterSettings(cameraDenied: true) == .cameraDenied)
    }
}
