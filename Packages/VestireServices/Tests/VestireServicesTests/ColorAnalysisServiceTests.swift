import CoreGraphics
import Foundation
import Testing
import VestireCore
@testable import VestireServices

private func rectangle(_ rect: CGRect) -> CGPath { CGPath(rect: rect, transform: nil) }

private func points(around x: Double, _ y: Double, halfWidth: Double, halfHeight: Double) -> [CGPoint] {
    [(-1.0, -1.0), (1, -1), (1, 1), (-1, 1)].map { CGPoint(x: x + $0.0 * halfWidth, y: y + $0.1 * halfHeight) }
}

@Suite("Selfie sampling")
struct SelfieSamplingTests {
    /// 40 × 20: left half red, right half blue, with a green strip along the top.
    private func testImage() throws -> CGImage {
        let context = try #require(CGContext(
            data: nil, width: 40, height: 20, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        func fill(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ rect: CGRect) {
            context.setFillColor(CGColor(srgbRed: r, green: g, blue: b, alpha: 1))
            context.fill(rect)
        }
        fill(1, 0, 0, CGRect(x: 0, y: 0, width: 20, height: 20))
        fill(0, 0, 1, CGRect(x: 20, y: 0, width: 20, height: 20))
        // Core Graphics counts from the bottom: this is the top of the picture.
        fill(0, 1, 0, CGRect(x: 0, y: 16, width: 40, height: 4))
        return try #require(context.makeImage())
    }

    @Test("Pixels are read from the top left, and only inside the region")
    func pixels() throws {
        let pixels = try #require(SelfiePixels(try testImage()))
        let top = pixels.colors(in: rectangle(CGRect(x: 0, y: 0, width: 40, height: 4)))
        #expect(top.count == 160)
        #expect(top.allSatisfy { $0.green > 0.9 && $0.red < 0.1 })
        let left = pixels.colors(in: rectangle(CGRect(x: 2, y: 6, width: 10, height: 10)))
        #expect(left.count == 100)
        #expect(left.allSatisfy { $0.red > 0.9 })
        // Partly and completely outside
        #expect(pixels.colors(in: rectangle(CGRect(x: 35, y: 15, width: 20, height: 20))).count == 25)
        #expect(pixels.colors(in: rectangle(CGRect(x: 100, y: 100, width: 5, height: 5))).isEmpty)
    }

    @Test("Cheeks lie below the eyes, the forehead above the brows", arguments: [false, true])
    func regions(isMirrored: Bool) throws {
        let eyes = [points(around: 100, 200, halfWidth: 20, halfHeight: 8), points(around: 200, 200, halfWidth: 20, halfHeight: 8)]
        let brows = [points(around: 100, 170, halfWidth: 25, halfHeight: 4), points(around: 200, 170, halfWidth: 25, halfHeight: 4)]
        let (first, second) = isMirrored ? (1, 0) : (0, 1)
        let regions = try #require(SelfieRegions(
            leftEye: eyes[first], rightEye: eyes[second], leftBrow: brows[first], rightBrow: brows[second]
        ))
        #expect(regions.eyeDistance == 100)
        for cheek in [regions.leftCheek, regions.rightCheek] {
            #expect(cheek.boundingBox.minY > 208)
        }
        #expect(regions.forehead.boundingBox.maxY < 166)
        #expect(abs(regions.forehead.boundingBox.midX - 150) < 0.01)
    }

    @Test("A head tilted by 90° keeps the same arrangement")
    func tiltedRegions() throws {
        // Eyes one above the other, brows to the right → the mouth is on the left.
        let regions = try #require(SelfieRegions(
            leftEye: points(around: 200, 100, halfWidth: 8, halfHeight: 20),
            rightEye: points(around: 200, 200, halfWidth: 8, halfHeight: 20),
            leftBrow: points(around: 230, 100, halfWidth: 4, halfHeight: 25),
            rightBrow: points(around: 230, 200, halfWidth: 4, halfHeight: 25)
        ))
        #expect(regions.leftCheek.boundingBox.maxX < 192)
        #expect(regions.forehead.boundingBox.minX > 234)
    }

    @Test("Missing landmarks give no regions")
    func missingLandmarks() {
        let eye = points(around: 1, 1, halfWidth: 1, halfHeight: 1)
        #expect(SelfieRegions(leftEye: [], rightEye: eye, leftBrow: eye, rightBrow: eye) == nil)
        #expect(SelfieRegions(leftEye: eye, rightEye: eye, leftBrow: eye, rightBrow: eye) == nil)
    }

    @Test("Camera pictures are cropped to what the preview showed")
    func crop() {
        #expect(ColorAnalysisService.centeredCrop(width: 1200, height: 1600, aspectRatio: 1)
            == CGRect(x: 0, y: 200, width: 1200, height: 1200))
        #expect(ColorAnalysisService.centeredCrop(width: 1600, height: 1200, aspectRatio: 1)
            == CGRect(x: 200, y: 0, width: 1200, height: 1200))
    }

    @Test("The draping crop stays inside the picture and keeps the chin above the fabric", arguments: [
        CGRect(x: 400, y: 300, width: 400, height: 500), CGRect(x: 0, y: 0, width: 300, height: 400),
        CGRect(x: 900, y: 700, width: 300, height: 400), CGRect(x: 500, y: 500, width: 100, height: 120),
    ])
    func portraitCrop(face: CGRect) {
        let crop = ColorAnalysisService.portraitCrop(face: face, width: 1200, height: 1159)
        #expect(CGRect(x: 0, y: 0, width: 1200, height: 1159).contains(crop))
        #expect(abs(crop.width / crop.height - 1.5) < 0.02)
        #expect(crop.contains(CGPoint(x: face.midX, y: face.midY)))
    }

    @Test("Unreadable data gives no selfie")
    func unreadable() async {
        #expect(await ColorAnalysisService().selfie(from: Data("x".utf8)) == nil)
    }
}

/// The whole pipeline with real Vision on drawn test portraits. Opt-in like the other Vision tests:
/// `VESTIRE_VISION_TESTS=1 swift test --package-path Packages/VestireServices`.
@Suite("Selfie analysis with Vision", .enabled(if: ProcessInfo.processInfo.environment["VESTIRE_VISION_TESTS"] != nil))
struct ColorAnalysisVisionTests {
    private let service = ColorAnalysisService()

    private func portrait(_ name: String) async throws -> CGImage {
        let url = try #require(Bundle.module.url(forResource: name, withExtension: "jpg", subdirectory: "Fixtures"))
        return try #require(await service.selfie(from: try Data(contentsOf: url)))
    }

    @Test("Drawn portraits get the expected type", arguments: [
        ("sample-portrait-warm", ColorType.fruehling, Undertone.warm),
        ("sample-portrait-cool", .winter, .cool),
    ])
    func types(name: String, type: ColorType, undertone: Undertone) async throws {
        let steps = StepLog()
        let result = try await service.analyze(try await portrait(name)) { await steps.add($0) }
        #expect(result.type == type)
        #expect(result.undertone == undertone)
        #expect(result.steps.map(\.isCompleted) == [true, true, true])
        #expect(await steps.steps == ColorAnalysisStep.allCases)
    }

    @Test("Dark skin in good light is not mistaken for a dark picture")
    func deepSkin() async throws {
        let result = try await service.analyze(try await portrait("portrait-deep"))
        #expect(result.steps.count == 3)
    }

    @Test("An underexposed picture is rejected in the light check")
    func tooDark() async throws {
        let image = try await portrait("sample-portrait-dark")
        let steps = StepLog()
        await #expect(throws: ColorAnalysisFailure.tooDark) { try await service.analyze(image) { await steps.add($0) } }
        #expect(await steps.steps == [.light])
    }

    @Test("No face and two faces are rejected")
    func faceCount() async throws {
        let garment = try await portrait("sample-garment")
        await #expect(throws: ColorAnalysisFailure.noFace) { try await service.analyze(garment) }

        let face = try await portrait("sample-portrait-warm")
        let context = try #require(CGContext(
            data: nil, width: face.width * 2, height: face.height, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        for x in [0, face.width] {
            context.draw(face, in: CGRect(x: x, y: 0, width: face.width, height: face.height))
        }
        let two = try #require(context.makeImage())
        await #expect(throws: ColorAnalysisFailure.severalFaces) { try await service.analyze(two) }
    }

    @Test("Cancelling stops the analysis")
    func cancel() async throws {
        let image = try await portrait("sample-portrait-warm")
        let task = Task {
            try await service.analyze(image) { _ in
                try? await Task.sleep(for: .seconds(30))
            }
        }
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
    }
}

private actor StepLog {
    private(set) var steps: [ColorAnalysisStep] = []
    func add(_ step: ColorAnalysisStep) { steps.append(step) }
}
