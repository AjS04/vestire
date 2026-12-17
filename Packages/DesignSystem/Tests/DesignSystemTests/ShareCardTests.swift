import SwiftUI
import Testing
import Vision
@testable import DesignSystem

/// P-06: what is really in the picture that leaves the app.
@MainActor
@Suite("Share card")
struct ShareCardTests {
    private func card(names: [String] = []) -> VShareCard<Color> {
        VShareCard(headline: "Mein Outfit", names: names, appName: "vestire") { Color.red }
    }

    @Test("The picture shows the outfit, the headline and the app name, and nothing else")
    func texts() throws {
        let image = try #require(card().rendered())
        #expect(try readTexts(in: image) == ["Mein Outfit", "vestire"])
    }

    @Test("Names are only in the picture if they are passed in")
    func names() throws {
        let plain = try #require(card().rendered())
        let named = try #require(card(names: ["Dunkle Jeans", "Regenjacke"]).rendered())
        #expect(named.height > plain.height)
        let texts = try readTexts(in: named)
        #expect(texts.contains { $0.contains("Dunkle Jeans") })
        #expect(texts.contains { $0.contains("Regenjacke") })
    }

    @Test("The picture is sharp and has no transparent corners")
    func sizeAndCorner() throws {
        let image = try #require(card().rendered())
        #expect(image.width == Int(VShareCard<Color>.width * 3))
        var pixel: [UInt8] = [0, 0, 0, 0]
        let context = try #require(CGContext(
            data: &pixel, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(try #require(image.cropping(to: CGRect(x: 0, y: 0, width: 1, height: 1))), in: CGRect(x: 0, y: 0, width: 1, height: 1))
        #expect(pixel[3] == 255)
    }

    private func readTexts(in image: CGImage) throws -> [String] {
        let request = VNRecognizeTextRequest()
        request.recognitionLevel = .accurate
        request.recognitionLanguages = ["de-DE"]
        request.usesLanguageCorrection = false
        try VNImageRequestHandler(cgImage: image).perform([request])
        return (request.results ?? []).compactMap { $0.topCandidates(1).first?.string }
    }
}
