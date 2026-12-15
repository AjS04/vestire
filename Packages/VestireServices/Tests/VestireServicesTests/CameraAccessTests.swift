import Testing
@testable import VestireServices

@Suite("Camera in the add-item flow (Beleg D4)")
struct CameraAccessTests {
    @Test("Allowed opens, not asked yet shows the prompt, refused explains and offers alternatives")
    func steps() {
        #expect(CameraAccess.step(for: .allowed) == .open)
        #expect(CameraAccess.step(for: .notDetermined) == .ask)
        #expect(CameraAccess.step(for: .denied) == .explainDenied)
    }
}
