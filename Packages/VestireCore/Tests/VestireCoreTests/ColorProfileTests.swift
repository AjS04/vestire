import Foundation
import Testing
@testable import VestireCore

@Suite("ColorQuestionnaire")
struct ColorQuestionnaireTests {
    typealias Veins = ColorQuestionnaire.Veins
    typealias Jewellery = ColorQuestionnaire.Jewellery
    typealias Contrast = ColorQuestionnaire.Contrast

    struct Row: Sendable, CustomTestStringConvertible {
        let veins: Veins, jewellery: Jewellery
        let soft: ColorType, medium: ColorType, strong: ColorType
        var testDescription: String { "\(veins.label) + \(jewellery.label)" }
    }

    /// All 27 combinations: 9 rows × 3 contrasts.
    static let table: [Row] = [
        // Warm
        Row(veins: .greenish, jewellery: .gold, soft: .fruehling, medium: .fruehling, strong: .herbst),
        Row(veins: .greenish, jewellery: .both, soft: .fruehling, medium: .fruehling, strong: .herbst),
        Row(veins: .unclear, jewellery: .gold, soft: .fruehling, medium: .fruehling, strong: .herbst),
        // Cool
        Row(veins: .bluish, jewellery: .silver, soft: .sommer, medium: .sommer, strong: .winter),
        Row(veins: .bluish, jewellery: .both, soft: .sommer, medium: .sommer, strong: .winter),
        Row(veins: .unclear, jewellery: .silver, soft: .sommer, medium: .sommer, strong: .winter),
        // Neutral: contradiction or no tendency
        Row(veins: .greenish, jewellery: .silver, soft: .fruehling, medium: .sommer, strong: .winter),
        Row(veins: .bluish, jewellery: .gold, soft: .fruehling, medium: .sommer, strong: .winter),
        Row(veins: .unclear, jewellery: .both, soft: .fruehling, medium: .sommer, strong: .winter),
    ]

    @Test("Every combination of answers", arguments: table)
    func scoring(row: Row) {
        func result(_ contrast: Contrast) -> ColorType? {
            ColorQuestionnaire(veins: row.veins, jewellery: row.jewellery, contrast: contrast).result
        }
        #expect(result(.soft) == row.soft)
        #expect(result(.medium) == row.medium)
        #expect(result(.strong) == row.strong)
    }

    @Test("The table covers every pair exactly once")
    func tableIsComplete() {
        let pairs = Set(Self.table.map { "\($0.veins)-\($0.jewellery)" })
        #expect(pairs.count == Veins.allCases.count * Jewellery.allCases.count)
        #expect(Self.table.count == pairs.count)
    }

    @Test("No result while an answer is missing")
    func incomplete() {
        #expect(ColorQuestionnaire().result == nil)
        #expect(ColorQuestionnaire(veins: .greenish, jewellery: .gold).result == nil)
        #expect(ColorQuestionnaire(jewellery: .gold, contrast: .soft).result == nil)
    }

    @Test("Three questions with three answers each")
    func content() {
        #expect(ColorQuestionnaire.questions.count == 3)
        #expect(Veins.allCases.count == 3 && Jewellery.allCases.count == 3 && Contrast.allCases.count == 3)
    }
}

@Suite("ColorType")
struct ColorTypeTests {
    @Test("Five everyday and five comparison colours, all valid and distinct", arguments: ColorType.allCases)
    func palettes(type: ColorType) {
        #expect(type.palette.count == 5)
        #expect(type.comparison.count == 5)
        let all = type.palette + type.comparison
        #expect(Set(all.map(\.hex)).count == 10)
        #expect(all.allSatisfy { RGBColor(hex: $0.hex) != nil })
    }

    @Test("Frühling uses the colours from Figma")
    func spring() {
        #expect(ColorType.fruehling.palette.map(\.hex) == ["#E8DECA", "#BE9972", "#A4AF96", "#BC8068", "#3D4944"])
        #expect(ColorType.fruehling.palette.map(\.name) == ["Creme", "Camel", "Salbei", "Terrakotta", "Waldgrün"])
    }

    @Test("Undertone matches the type and its palette", arguments: [
        (ColorType.fruehling, Undertone.warm), (.sommer, .cool), (.herbst, .warm), (.winter, .cool),
    ])
    func undertone(type: ColorType, expected: Undertone) {
        #expect(type.undertone == expected)
        #expect(type.palette.allSatisfy { $0.undertone == expected })
    }

    static let familyTable: [(ColorType, Set<ColorFamily>)] = [
        (.fruehling, [.beige, .braun, .gruen, .grau]),
        (.sommer, [.blau, .rot, .grau]),
        (.herbst, [.gelb, .braun, .orange, .blau]),
        (.winter, [.weiss, .schwarz, .blau, .gruen, .rosa]),
    ]

    /// Pins the families the engine gets, so a change of the classifier or a palette is noticed.
    @Test("Palette → colour families", arguments: familyTable)
    func families(type: ColorType, expected: Set<ColorFamily>) {
        #expect(type.colorFamilies == expected)
    }
}

@Suite("ColorFeedback")
struct ColorFeedbackTests {
    @Test("Every answer for every type", arguments: [
        // answer, Frühling, Sommer, Herbst, Winter
        (ColorFeedback.fits, [ColorType.fruehling, .sommer, .herbst, .winter]),
        (.cooler, [.sommer, .sommer, .winter, .winter]),
        (.bolder, [.fruehling, .winter, .fruehling, .winter]),
        (.unsure, [.fruehling, .sommer, .herbst, .winter]),
    ])
    func adjusted(feedback: ColorFeedback, expected: [ColorType]) {
        #expect(ColorType.allCases.map(feedback.adjusted) == expected)
    }

    @Test("Only 'unsicher' halves the palette weight")
    func weight() {
        #expect(ColorFeedback.allCases.map(\.paletteWeight) == [2, 2, 2, 1])
    }

    @Test("The profile stores the adjusted type and survives a round trip")
    func profile() throws {
        let profile = ColorProfile(
            result: .fruehling, feedback: .cooler, source: .questionnaire,
            createdAt: Date(timeIntervalSince1970: 1_800_000_000)
        )
        #expect(profile.type == .sommer)
        #expect(profile.palette == ColorType.sommer.colorFamilies)
        #expect(try JSONDecoder().decode(ColorProfile.self, from: JSONEncoder().encode(profile)) == profile)
    }
}

@Suite("ColorExplanation")
struct ColorExplanationTests {
    @Test("Sentence for a palette colour", arguments: [
        (ColorType.fruehling, 1, "Camel gehört zu deiner Palette. Warme, sanfte Töne harmonieren mit deinem warmen Unterton."),
        (.sommer, 0, "Taubenblau gehört zu deiner Palette. Kühle, sanfte Töne harmonieren mit deinem kühlen Unterton."),
        (.herbst, 2, "Senf gehört zu deiner Palette. Warme, erdige Töne harmonieren mit deinem warmen Unterton."),
        (.winter, 3, "Smaragd gehört zu deiner Palette. Kühle, klare Töne harmonieren mit deinem kühlen Unterton."),
    ])
    func inPalette(type: ColorType, index: Int, expected: String) {
        #expect(ColorExplanation.inPalette(type.palette[index], type: type) == expected)
    }

    @Test("Sentence for a comparison colour")
    func comparison() {
        #expect(ColorExplanation.comparison(.eisblau) == "Eisblau ist kühl und klar – an dir wirkt es eher härter.")
        #expect(ColorExplanation.comparison(.silbergrau) == "Silbergrau ist kühl und gedeckt – an dir wirkt es eher blasser.")
        #expect(ColorExplanation.comparison(.camel) == "Camel ist warm und gedeckt – an dir wirkt es eher blasser.")
        #expect(ColorExplanation.comparison(.orange) == "Orange ist warm und klar – an dir wirkt es eher härter.")
    }
}

@Suite("OutfitEngine · palette weight")
struct PaletteWeightTests {
    private let top = EngineItem(name: "Salbei", category: .oberteil, seasons: Set(Season.allCases), colorHex: "#5E8B5A")
    private let trousers = EngineItem(name: "Grau", category: .hose, seasons: Set(Season.allCases), colorHex: "#808080")

    private func score(weight: Int?, palette: Set<ColorFamily> = [.gruen]) -> Int {
        var request = OutfitRequest(palette: palette)
        if let weight { request.paletteWeight = weight }
        return OutfitEngine.explain([top, trousers], request: request).score
    }

    @Test("Default is +2 per item, 'unsicher' +1, no palette nothing")
    func weights() {
        // +2 for the calm colour combination in every case.
        #expect(score(weight: nil) == 4)
        #expect(score(weight: ColorFeedback.fits.paletteWeight) == 4)
        #expect(score(weight: ColorFeedback.unsure.paletteWeight) == 3)
        #expect(score(weight: nil, palette: []) == 2)
    }
}
