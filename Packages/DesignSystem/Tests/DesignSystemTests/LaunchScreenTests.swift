import Foundation
import Testing
@testable import DesignSystem

/// The launch screen can't use a token, so its colour set repeats `surface/background` (#165).
/// If the two differ, the app flashes when it opens.
struct LaunchScreenTests {
    private struct ColorSet: Decodable {
        struct Entry: Decodable {
            struct Appearance: Decodable { let value: String }
            struct Color: Decodable { let components: [String: String] }

            let appearances: [Appearance]?
            let color: Color
        }

        let colors: [Entry]
    }

    @Test("LaunchBackground has the values of surface/background")
    func matchesToken() throws {
        let file = URL(filePath: #filePath).deletingLastPathComponent()
            .appending(path: "../../../../Vestire/Resources/Assets.xcassets/LaunchBackground.colorset/Contents.json")
            .standardized
        let entries = try JSONDecoder().decode(ColorSet.self, from: Data(contentsOf: file)).colors
        let light = try #require(entries.first { $0.appearances == nil })
        let dark = try #require(entries.first { $0.appearances?.map(\.value) == ["dark"] })

        #expect(entries.count == 2)
        #expect(try hex(light) == ColorToken.background.light)
        #expect(try hex(dark) == ColorToken.background.dark)
    }

    /// "0xF4", "0xF3" and "0xEF" → 0xF4F3EF.
    private func hex(_ entry: ColorSet.Entry) throws -> UInt32 {
        try ["red", "green", "blue"].reduce(0) { value, name in
            let text = try #require(entry.color.components[name])
            return try value << 8 | #require(UInt32(text.dropFirst(2), radix: 16))
        }
    }
}
