import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import VestireServices
import VestireCore

@Suite("ItemAnalysisService")
struct ItemAnalysisServiceTests {
    /// PNG: left half opaque red, right half fully transparent.
    private func halfTransparentPNG(side: Int = 128) throws -> Data {
        let context = try #require(CGContext(
            data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.clear(CGRect(x: 0, y: 0, width: side, height: side))
        context.setFillColor(CGColor(srgbRed: 0xB8 / 255, green: 0x35 / 255, blue: 0x2B / 255, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: side / 2, height: side))
        let image = try #require(context.makeImage())
        let data = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, nil)
        #expect(CGImageDestinationFinalize(destination))
        return data as Data
    }

    @Test("Pixel sample keeps alpha and straight colours")
    func pixelSample() throws {
        let image = try #require(CutoutService.normalizedImage(from: try halfTransparentPNG()))
        let rgba = try #require(ItemAnalysisService.rgbaSample(of: image, side: 64))
        #expect(rgba.count == 64 * 64 * 4)

        let opaque = stride(from: 0, to: rgba.count, by: 4).filter { rgba[$0 + 3] >= 128 }.count
        #expect(abs(opaque - 64 * 32) <= 64) // half the pixels, ± one column

        let color = DominantColor.find(rgba: rgba, width: 64, height: 64, ignoresBorder: false)
        #expect(color.map(ColorFamily.init) == .rot)
    }

    @Test("Unreadable data gives no labels and no pixels")
    func unreadable() async {
        let analysis = await ItemAnalysisService().analyze(Data([0, 1, 2, 3]))
        #expect(analysis.labels == nil)
        #expect(analysis.rgba == nil)
        #expect(analysis.suggestion(isCutout: true) == ItemSuggestion())
    }

    @Test("The tables for category and Art only use labels Vision can actually return")
    func tableMatchesVision() throws {
        let supported = ItemAnalysisService.supportedIdentifiers()
        try #require(!supported.isEmpty, "Vision classifier not available on this machine")
        let unknown = Set(CategorySuggester.table.keys).union(KindSuggester.table.keys).subtracting(supported)
        #expect(unknown.isEmpty, "Not in Vision's taxonomy: \(unknown.sorted())")
    }

    /// Real Vision classification. Opt-in like the cut-out test:
    /// `VESTIRE_VISION_TESTS=1 swift test --package-path Packages/VestireServices`.
    @Test(
        "Sample garment is analysed (real Vision)",
        .enabled(if: ProcessInfo.processInfo.environment["VESTIRE_VISION_TESTS"] != nil)
    )
    func sampleGarment() async throws {
        let url = try #require(Bundle.module.url(forResource: "sample-garment", withExtension: "jpg", subdirectory: "Fixtures"))
        let analysis = await ItemAnalysisService().analyze(try Data(contentsOf: url))
        let labels = try #require(analysis.labels)
        print("Top labels:", labels.sorted { $0.confidence > $1.confidence }.prefix(8).map { "\($0.identifier) \($0.confidence)" })
        let suggestion = analysis.suggestion(isCutout: false)
        print("Suggestion:", suggestion, suggestion.name ?? "-")
        #expect(suggestion.colorFamily == .blau)
    }
}
