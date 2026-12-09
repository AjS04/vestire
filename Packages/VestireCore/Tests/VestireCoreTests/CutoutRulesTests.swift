import Testing
@testable import VestireCore

@Suite("CutoutRules")
struct CutoutRulesTests {
    /// Synthetic mask: `size × size` pixels, foreground inside `rect`.
    private func mask(size: Int, foreground rect: PixelRect?, value: Float = 1) -> [Float] {
        var values = [Float](repeating: 0, count: size * size)
        guard let rect else { return values }
        for y in rect.y..<(rect.y + rect.height) {
            for x in rect.x..<(rect.x + rect.width) {
                values[y * size + x] = value
            }
        }
        return values
    }

    // MARK: - Mask stats

    @Test("Coverage and bounding box of a square mask")
    func squareStats() {
        let rect = PixelRect(x: 20, y: 30, width: 50, height: 40)
        let stats = CutoutRules.stats(mask: mask(size: 100, foreground: rect), width: 100, height: 100)
        #expect(stats.coverage == 0.2)
        #expect(stats.boundingBox == rect)
    }

    @Test("Empty mask has zero coverage and no box")
    func emptyStats() {
        let stats = CutoutRules.stats(mask: mask(size: 10, foreground: nil), width: 10, height: 10)
        #expect(stats == MaskStats(coverage: 0, boundingBox: nil))
    }

    @Test("Soft values below the threshold count as background")
    func threshold() {
        let soft = mask(size: 10, foreground: PixelRect(x: 0, y: 0, width: 10, height: 10), value: 0.3)
        #expect(CutoutRules.stats(mask: soft, width: 10, height: 10).coverage == 0)
        let firm = mask(size: 10, foreground: PixelRect(x: 0, y: 0, width: 10, height: 10), value: 0.5)
        #expect(CutoutRules.stats(mask: firm, width: 10, height: 10).coverage == 1)
    }

    @Test("Row padding is skipped")
    func rowStride() {
        // 4×2 image stored with 6 elements per row; the padding is 1 and must be ignored.
        let values: [Float] = [
            0, 1, 0, 0, 1, 1,
            0, 0, 0, 0, 1, 1
        ]
        let stats = CutoutRules.stats(mask: values, width: 4, height: 2, rowStride: 6)
        #expect(stats.coverage == 1.0 / 8.0)
        #expect(stats.boundingBox == PixelRect(x: 1, y: 0, width: 1, height: 1))
    }

    @Test("A too-short buffer is treated as empty instead of crashing")
    func shortBuffer() {
        #expect(CutoutRules.stats(mask: [Float](repeating: 1, count: 5), width: 10, height: 10).coverage == 0)
    }

    // MARK: - Failure rules

    @Test("No instance fails")
    func noInstance() {
        #expect(CutoutRules.failure(instanceCount: 0, coverage: 0.5) == .noInstance)
    }

    @Test("Coverage under 4 % fails as too small", arguments: [0.0, 0.01, 0.0399])
    func tooSmall(coverage: Double) {
        #expect(CutoutRules.failure(instanceCount: 1, coverage: coverage) == .maskTooSmall(coverage: coverage))
    }

    @Test("Coverage over 96 % fails as too large", arguments: [0.9601, 0.99, 1.0])
    func tooLarge(coverage: Double) {
        #expect(CutoutRules.failure(instanceCount: 1, coverage: coverage) == .maskTooLarge(coverage: coverage))
    }

    @Test("Coverage between 4 % and 96 % (inclusive) passes", arguments: [0.04, 0.2, 0.5, 0.96])
    func passes(coverage: Double) {
        #expect(CutoutRules.failure(instanceCount: 2, coverage: coverage) == nil)
    }

    @Test("Synthetic masks end to end: speck, garment, whole frame")
    func syntheticMasks() {
        let size = 100
        let speck = CutoutRules.stats(mask: mask(size: size, foreground: PixelRect(x: 0, y: 0, width: 10, height: 10)), width: size, height: size)
        let garment = CutoutRules.stats(mask: mask(size: size, foreground: PixelRect(x: 20, y: 10, width: 60, height: 80)), width: size, height: size)
        let frame = CutoutRules.stats(mask: mask(size: size, foreground: PixelRect(x: 0, y: 0, width: 100, height: 99)), width: size, height: size)

        #expect(CutoutRules.failure(instanceCount: 1, coverage: speck.coverage) == .maskTooSmall(coverage: 0.01))
        #expect(CutoutRules.failure(instanceCount: 1, coverage: garment.coverage) == nil)
        #expect(CutoutRules.failure(instanceCount: 1, coverage: frame.coverage) == .maskTooLarge(coverage: 0.99))
    }

    // MARK: - Crop and size

    @Test("Crop adds 6 % padding on each side")
    func padding() {
        let box = PixelRect(x: 100, y: 200, width: 500, height: 1000)
        let crop = CutoutRules.paddedCrop(box, imageWidth: 1200, imageHeight: 1600)
        #expect(crop == PixelRect(x: 70, y: 140, width: 560, height: 1120))
    }

    @Test("Crop is clamped to the image")
    func clamped() {
        let box = PixelRect(x: 5, y: 0, width: 990, height: 1000)
        let crop = CutoutRules.paddedCrop(box, imageWidth: 1000, imageHeight: 1000)
        #expect(crop == PixelRect(x: 0, y: 0, width: 1000, height: 1000))
    }

    @Test("Downscale caps the long edge at 1600 px and keeps the aspect ratio")
    func downscale() {
        #expect(CutoutRules.downscaledSize(width: 4032, height: 3024) == (1600, 1200))
        #expect(CutoutRules.downscaledSize(width: 3024, height: 4032) == (1200, 1600))
    }

    @Test("Small images are never scaled up")
    func noUpscale() {
        #expect(CutoutRules.downscaledSize(width: 800, height: 600) == (800, 600))
        #expect(CutoutRules.downscaledSize(width: 1600, height: 900) == (1600, 900))
    }
}
