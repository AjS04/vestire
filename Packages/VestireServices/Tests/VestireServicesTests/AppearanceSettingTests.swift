import Foundation
import Testing
@testable import VestireServices

@Suite("AppearanceSetting (P-05)")
struct AppearanceSettingTests {
    @Test("The stored values must not change, otherwise an update loses the choice")
    func storedValues() {
        #expect(AppearanceSetting.allCases.map(\.rawValue) == ["system", "light", "dark"])
    }

    @Test("German labels in the order of the design")
    func labels() {
        #expect(AppearanceSetting.allCases.map(\.label) == ["System", "Hell", "Dunkel"])
    }

    @Test("The choice goes with all app data, not with the colour profile")
    func deletion() {
        #expect(AppDefaults.allKeys.contains(AppearanceSetting.key))
        #expect(!AppDefaults.colorProfileKeys.contains(AppearanceSetting.key))
    }
}
