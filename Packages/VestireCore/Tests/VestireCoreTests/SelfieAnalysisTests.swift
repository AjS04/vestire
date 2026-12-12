import Foundation
import Testing
@testable import VestireCore

/// Synthetic skin colour with a given lightness, hue angle and chroma.
private func lab(l: Double, hue: Double, chroma: Double = 22) -> LabColor {
    LabColor(l: l, a: chroma * cos(hue * .pi / 180), b: chroma * sin(hue * .pi / 180))
}

private func grey(_ l: Double) -> LabColor { LabColor(l: l, a: 0, b: 0) }

@Suite("CIELAB conversion")
struct LabColorTests {
    /// Reference values for sRGB, D65.
    static let references: [(String, Double, Double, Double)] = [
        ("#FFFFFF", 100, 0, 0), ("#000000", 0, 0, 0), ("#777777", 50.03, 0, 0),
        ("#FF0000", 53.24, 80.09, 67.20), ("#00FF00", 87.73, -86.18, 83.18), ("#0000FF", 32.30, 79.19, -107.86),
    ]

    @Test("Matches reference values", arguments: references)
    func reference(hex: String, l: Double, a: Double, b: Double) throws {
        let color = LabColor(try #require(RGBColor(hex: hex)))
        #expect(abs(color.l - l) < 0.05)
        #expect(abs(color.a - a) < 0.05)
        #expect(abs(color.b - b) < 0.05)
    }

    @Test("Hue angle and chroma")
    func hue() {
        #expect(LabColor(l: 50, a: 10, b: 0).hueAngle == 0)
        #expect(LabColor(l: 50, a: 0, b: 10).hueAngle == 90)
        #expect(LabColor(l: 50, a: 10, b: -10).hueAngle == 315)
        #expect(LabColor(l: 50, a: 3, b: 4).chroma == 5)
    }

    @Test("Median ignores outliers; empty input has none")
    func median() {
        #expect(LabColor.median([]) == nil)
        #expect(LabColor.median([grey(10), grey(60), grey(62), grey(61), grey(99)]) == grey(61))
        #expect(LabColor.median([grey(60), grey(62)]) == grey(61))
    }
}

@Suite("Selfie classifier")
struct SelfieClassifierTests {
    private let t = SelfieThresholds.standard

    private func type(hue: Double, skin: Double, brows: Double) -> ColorType {
        let skin = lab(l: skin, hue: hue)
        return SelfieClassifier.type(undertone: SelfieClassifier.undertone(ofSkin: skin), skin: skin, brows: grey(brows))
    }

    // MARK: Colour type

    /// Hue, skin L*, brow L*, expected type — every row of the table in spec 5.4.
    static let table: [(Double, Double, Double, ColorType)] = [
        (66, 72, 62, .fruehling), (66, 72, 45, .fruehling), (66, 72, 25, .herbst),
        (46, 72, 62, .sommer), (46, 72, 45, .sommer), (46, 72, 25, .winter),
        (56, 72, 62, .fruehling), (56, 72, 45, .sommer), (56, 72, 25, .winter),
    ]

    @Test("Every combination of undertone and contrast", arguments: table)
    func everyType(hue: Double, skin: Double, brows: Double, expected: ColorType) {
        #expect(type(hue: hue, skin: skin, brows: brows) == expected)
    }

    @Test("All four types are reachable at every depth", arguments: [25.0, 40, 55, 70, 85])
    func independentOfDepth(skin: Double) {
        #expect(type(hue: 66, skin: skin, brows: skin * 0.8) == .fruehling)
        #expect(type(hue: 46, skin: skin, brows: skin * 0.8) == .sommer)
        #expect(type(hue: 66, skin: skin, brows: skin * 0.4) == .herbst)
        #expect(type(hue: 46, skin: skin, brows: skin * 0.4) == .winter)
    }

    // MARK: Undertone

    @Test("Undertone boundaries")
    func undertoneBoundaries() {
        func undertone(_ hue: Double, chroma: Double = 22) -> Undertone {
            SelfieClassifier.undertone(ofSkin: lab(l: 65, hue: hue, chroma: chroma))
        }
        #expect(undertone(t.coolBelow - 0.01) == .cool)
        #expect(undertone(t.coolBelow + 0.01) == .neutral)
        #expect(undertone(t.warmFrom - 0.01) == .neutral)
        #expect(undertone(t.warmFrom + 0.01) == .warm)
        // Pink to violet wraps around 0°.
        #expect(undertone(350) == .cool)
    }

    @Test("Nearly grey skin samples are neutral, whatever the hue", arguments: [20.0, 46, 66, 120])
    func lowChroma(hue: Double) {
        #expect(SelfieClassifier.undertone(ofSkin: lab(l: 65, hue: hue, chroma: t.minimumChroma - 0.1)) == .neutral)
    }

    // MARK: Contrast

    @Test("Contrast boundaries")
    func contrastBoundaries() {
        func contrast(_ brows: Double) -> ColorQuestionnaire.Contrast {
            SelfieClassifier.contrast(skin: grey(80), brows: grey(brows))
        }
        #expect(contrast(60.1) == .soft)
        #expect(contrast(60) == .medium)
        #expect(contrast(40.1) == .medium)
        #expect(contrast(40) == .strong)
        // Brows lighter than the skin, or no skin lightness at all.
        #expect(contrast(90) == .soft)
        #expect(SelfieClassifier.contrast(skin: grey(0), brows: grey(0)) == .soft)
    }

    // MARK: Light check

    private func light(face: Double = 60, image: Double = 60, black: Double = 0, white: Double = 0) -> ColorAnalysisFailure? {
        SelfieClassifier.lightProblem(SelfieLight(faceL: face, imageL: image, blackShare: black, whiteShare: white))
    }

    @Test("Light check boundaries")
    func lightBoundaries() {
        #expect(light() == nil)
        #expect(light(face: t.darkFaceL - 0.1, image: t.darkImageL - 0.1) == .tooDark)
        #expect(light(face: t.darkFaceL, image: t.darkImageL - 0.1) == nil)
        #expect(light(face: t.darkFaceL - 0.1, image: t.darkImageL) == nil)
        #expect(light(black: t.maximumBlackShare) == nil)
        #expect(light(black: t.maximumBlackShare + 0.01) == .tooDark)
        #expect(light(white: t.maximumWhiteShare) == nil)
        #expect(light(white: t.maximumWhiteShare + 0.01) == .tooBright)
    }

    @Test("A dark face in a normally lit picture is accepted")
    func darkSkinInGoodLight() {
        #expect(light(face: 18, image: 50) == nil)
    }

    @Test("Light is measured from pixels")
    func lightFromPixels() {
        let black = RGBColor(red: 0, green: 0, blue: 0)
        let white = RGBColor(red: 1, green: 1, blue: 1)
        let light = SelfieLight(face: [black, white, white, white], image: [black, white])
        #expect(abs(light.faceL - 75) < 0.01)
        #expect(abs(light.imageL - 50) < 0.01)
        #expect(light.blackShare == 0.25)
        #expect(light.whiteShare == 0.75)
    }

    // MARK: Samples

    @Test("Forehead counts unless hair covers it")
    func forehead() {
        let cheek = [grey(70)]
        func skin(forehead: [LabColor]) -> LabColor? {
            SelfieClassifier.skin(SelfieSamples(leftCheek: cheek, rightCheek: cheek, forehead: forehead, brows: []))
        }
        #expect(skin(forehead: Array(repeating: grey(74), count: 5)) == grey(74))
        #expect(skin(forehead: Array(repeating: grey(30), count: 5)) == grey(70))
        #expect(skin(forehead: []) == grey(70))
        let none = SelfieSamples(leftCheek: [], rightCheek: [], forehead: [], brows: [])
        #expect(SelfieClassifier.skin(none) == nil)
        #expect(SelfieClassifier.brows(none) == nil)
    }

    @Test("Brows use the darkest pixels, not the skin in between")
    func darkestBrows() {
        let samples = SelfieSamples(
            leftCheek: [], rightCheek: [], forehead: [],
            brows: Array(repeating: grey(70), count: 6) + Array(repeating: grey(25), count: 4)
        )
        #expect(SelfieClassifier.brows(samples) == grey(25))
    }
}

@Suite("Analysis result")
struct ColorAnalysisResultTests {
    @Test("Contains nothing besides type, undertone and step results")
    func fields() {
        let steps = ColorAnalysisStep.allCases.map { ColorAnalysisStepResult(step: $0, isCompleted: true) }
        let result = ColorAnalysisResult(type: .winter, undertone: .cool, steps: steps)
        #expect(Mirror(reflecting: result).children.map(\.label) == ["type", "undertone", "steps"])
        #expect(Mirror(reflecting: steps[0]).children.map(\.label) == ["step", "isCompleted"])
        #expect(!(result is any Encodable))
    }

    @Test("Every failure has a hint")
    func hints() {
        #expect(ColorAnalysisFailure.tooDark.hint == "Zu dunkel – bitte bei Tageslicht wiederholen.")
        #expect(Set(ColorAnalysisFailure.allCases.map(\.hint)).count == ColorAnalysisFailure.allCases.count)
    }
}
