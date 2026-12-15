import Foundation
import Testing

/// Entdecken only shows what the user already has (E-01): no shopping, no prices, no shops.
/// Reads the source code, so a new text can't slip through.
@Suite("No shopping on Entdecken (E-01)")
struct NoShoppingTests {
    private static let repository = URL(filePath: #filePath)
        .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        .deletingLastPathComponent().deletingLastPathComponent()
    private static let words = ["kauf", "€", "shop", "preis"]
    /// The headline from the design, which says the opposite of shopping.
    private static let allowed = "Neu kombiniert, nicht neu gekauft"

    /// All text in quotes outside of comment lines.
    private static func strings() throws -> [String] {
        let folder = repository.appending(path: "Vestire/Features/Entdecken")
        var files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        files.append(repository.appending(path: "Packages/VestireCore/Sources/VestireCore/ColorProfile/ColorIdea.swift"))
        return try files.filter { $0.pathExtension == "swift" }.flatMap { file in
            try String(contentsOf: file, encoding: .utf8).split(separator: "\n")
                .filter { !$0.trimmingCharacters(in: .whitespaces).hasPrefix("//") }
                .flatMap { $0.matches(of: /"[^"]*"/).map { String($0.output) } }
        }
    }

    @Test("No text about buying, prices or shops")
    func wording() throws {
        let strings = try Self.strings()
        #expect(strings.count > 60)
        #expect(strings.contains { $0.contains(Self.allowed) })
        let found = strings.map { $0.replacingOccurrences(of: Self.allowed, with: "") }
            .filter { text in Self.words.contains { text.localizedCaseInsensitiveContains($0) } }
        #expect(found == [])
    }
}
