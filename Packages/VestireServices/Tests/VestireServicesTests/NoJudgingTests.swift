import Foundation
import Testing

/// Vestire never says that clothes the user owns don't suit them (#150): it says what goes with them.
/// Reads every text of the app and its packages, so a new one can't slip through.
@Suite("No text judges the user's clothes (A-06, H-05, K-07)")
struct NoJudgingTests {
    private static let words = [
        "härter", "blasser", "blass", "außerhalb deiner Palette", "nicht in deiner Palette", "nicht zu deiner Palette",
        "steht dir nicht", "stehen dir nicht", "passt nicht zu dir", "passen nicht zu dir", "passt nicht zu deine",
        "passen nicht zu deine", "nicht deine Farbe", "unvorteilhaft", "unpassend", "ungünstig", "schmeichelt",
        "beißt sich", "beißen sich", "falsche Farbe", "besser nicht", "lieber nicht", "solltest du nicht",
    ]

    private static func judging(_ texts: [String]) -> [String] {
        texts.filter { text in words.contains { text.localizedCaseInsensitiveContains($0) } }
    }

    @Test("No judging word in any text of the app and the packages")
    func wording() {
        let texts = SourceCode.texts
        #expect(texts.count > 1500)
        #expect(texts.contains { $0.contains("Alle deine Teile bleiben in den Vorschlägen.") })
        #expect(Self.judging(texts) == [])
    }

    @Test("The words are found, also in the middle of a text")
    func finds() {
        #expect(Self.judging(["\"Eisblau ist kühl – an dir wirkt es eher HÄRTER.\"", "\"Passt zu deinen Farben\""]).count == 1)
    }
}
