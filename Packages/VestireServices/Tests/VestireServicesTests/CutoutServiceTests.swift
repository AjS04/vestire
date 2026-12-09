import CoreGraphics
import Foundation
import ImageIO
import Testing
import UniformTypeIdentifiers
@testable import VestireServices
import VestireCore

@Suite("CutoutService · image preparation")
struct CutoutServiceTests {
    /// Solid-colour JPEG of `width × height` pixels with an optional EXIF orientation.
    private func jpeg(width: Int, height: Int, orientation: Int = 1) throws -> Data {
        let context = try #require(CGContext(
            data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        context.setFillColor(CGColor(red: 0.2, green: 0.3, blue: 0.5, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        let image = try #require(context.makeImage())
        let data = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(data, UTType.jpeg.identifier as CFString, 1, nil))
        CGImageDestinationAddImage(destination, image, [kCGImagePropertyOrientation: orientation] as CFDictionary)
        #expect(CGImageDestinationFinalize(destination))
        return data as Data
    }

    @Test("Large photos are downscaled to a 1600 px long edge")
    func downscales() throws {
        let image = try #require(CutoutService.normalizedImage(from: try jpeg(width: 4000, height: 3000)))
        #expect(image.width == 1600)
        #expect(image.height == 1200)
    }

    @Test("Small photos keep their size")
    func keepsSmall() throws {
        let image = try #require(CutoutService.normalizedImage(from: try jpeg(width: 640, height: 480)))
        #expect(image.width == 640)
        #expect(image.height == 480)
    }

    @Test("EXIF orientation is applied (portrait iPhone photo stored landscape)")
    func appliesOrientation() throws {
        // Orientation 6 = rotate 90° clockwise to display: stored 2000×1000, shown 1000×2000.
        let image = try #require(CutoutService.normalizedImage(from: try jpeg(width: 2000, height: 1000, orientation: 6)))
        #expect(image.width == 800)
        #expect(image.height == 1600)
    }

    @Test("Unreadable data fails instead of throwing")
    func unreadable() async throws {
        let result = try await CutoutService().cutout(from: Data("kein Bild".utf8))
        guard case .failure(.visionError) = result else {
            Issue.record("Expected a visionError failure, got \(result)")
            return
        }
    }

    @Test("Without-cut-out JPEG is normalised and decodable")
    func normalizedJPEG() async throws {
        let data = try #require(await CutoutService().normalizedJPEG(from: try jpeg(width: 3200, height: 2400)))
        let image = try #require(CutoutService.normalizedImage(from: data))
        #expect(image.width == 1600)
    }

    /// Runs real Vision on the bundled sample. Vision's foreground model needs real hardware,
    /// so this is opt-in: `VESTIRE_VISION_TESTS=1 swift test --package-path Packages/VestireServices`.
    @Test(
        "Sample garment is cut out to a transparent PNG",
        .enabled(if: ProcessInfo.processInfo.environment["VESTIRE_VISION_TESTS"] != nil)
    )
    func realVision() async throws {
        let url = try #require(Bundle.module.url(forResource: "sample-garment", withExtension: "jpg", subdirectory: "Fixtures"))
        let result = try await CutoutService().cutout(from: try Data(contentsOf: url))
        guard case .success(let png) = result else {
            Issue.record("Expected success, got \(result)")
            return
        }
        let source = try #require(CGImageSourceCreateWithData(png as CFData, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        #expect(image.alphaInfo != .none && image.alphaInfo != .noneSkipLast && image.alphaInfo != .noneSkipFirst)
        // Sample is 1800×2400 → 1200×1600; the shirt fills about 80 % of the width, so the crop is smaller.
        #expect(image.width < 1200)
        #expect(image.height < 1600)
        try png.write(to: FileManager.default.temporaryDirectory.appending(path: "vestire-cutout-test.png"))
    }
}
