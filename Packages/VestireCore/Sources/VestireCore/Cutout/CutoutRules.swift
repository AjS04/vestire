import Foundation

/// Why a cut-out was rejected (K-02 · Flow-13a).
public enum CutoutFailureReason: Error, Equatable, Sendable {
    /// Vision found no foreground instance.
    case noInstance
    /// The mask covers less than `CutoutRules.minCoverage` of the image (a speck, not a garment).
    case maskTooSmall(coverage: Double)
    /// The mask covers more than `CutoutRules.maxCoverage` of the image (background was not separated).
    case maskTooLarge(coverage: Double)
    /// Vision threw or could not run (e.g. unsupported on this device).
    case visionError(String)
}

/// Integer pixel rectangle, origin top-left (row 0 is the top row of the image).
public struct PixelRect: Equatable, Sendable {
    public var x: Int
    public var y: Int
    public var width: Int
    public var height: Int

    public init(x: Int, y: Int, width: Int, height: Int) {
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

/// What a foreground mask covers.
public struct MaskStats: Equatable, Sendable {
    /// Share of pixels that belong to the foreground, 0…1.
    public var coverage: Double
    /// Tight box around all foreground pixels; `nil` when the mask is empty.
    public var boundingBox: PixelRect?

    public init(coverage: Double, boundingBox: PixelRect?) {
        self.coverage = coverage
        self.boundingBox = boundingBox
    }
}

/// Pure decision rules for the photo cut-out. No Vision here, so everything is unit-testable
/// with synthetic masks; `VestireServices.CutoutService` feeds in the real Vision mask.
public enum CutoutRules {
    public static let minCoverage = 0.04
    public static let maxCoverage = 0.96
    /// Padding around the garment when cropping, as a share of the box size.
    public static let cropPadding = 0.06
    /// Long edge of the image Vision works on (and of the stored photo).
    public static let maxLongEdge = 1600
    /// Mask values at or above this count as foreground.
    public static let foregroundThreshold: Float = 0.5

    /// Measures a mask given as one float per pixel (0 = background, 1 = foreground).
    /// - Parameter rowStride: elements per row; may be larger than `width` (padded pixel buffers).
    public static func stats<C: RandomAccessCollection>(
        mask: C,
        width: Int,
        height: Int,
        rowStride: Int? = nil
    ) -> MaskStats where C.Element == Float, C.Index == Int {
        let stride = rowStride ?? width
        guard width > 0, height > 0, mask.count >= stride * (height - 1) + width else {
            return MaskStats(coverage: 0, boundingBox: nil)
        }

        var count = 0
        var minX = Int.max, minY = Int.max, maxX = Int.min, maxY = Int.min
        let start = mask.startIndex
        for y in 0..<height {
            let row = start + y * stride
            for x in 0..<width where mask[row + x] >= foregroundThreshold {
                count += 1
                if x < minX { minX = x }
                if x > maxX { maxX = x }
                if y < minY { minY = y }
                if y > maxY { maxY = y }
            }
        }

        let coverage = Double(count) / Double(width * height)
        guard count > 0 else { return MaskStats(coverage: 0, boundingBox: nil) }
        return MaskStats(
            coverage: coverage,
            boundingBox: PixelRect(x: minX, y: minY, width: maxX - minX + 1, height: maxY - minY + 1)
        )
    }

    /// Decides whether a cut-out is usable. Returns `nil` when it is.
    public static func failure(instanceCount: Int, coverage: Double) -> CutoutFailureReason? {
        if instanceCount == 0 { return .noInstance }
        if coverage < minCoverage { return .maskTooSmall(coverage: coverage) }
        if coverage > maxCoverage { return .maskTooLarge(coverage: coverage) }
        return nil
    }

    /// Grows `box` by `padding` of its own size on every side, clamped to the image.
    public static func paddedCrop(
        _ box: PixelRect,
        imageWidth: Int,
        imageHeight: Int,
        padding: Double = cropPadding
    ) -> PixelRect {
        let padX = Int((Double(box.width) * padding).rounded())
        let padY = Int((Double(box.height) * padding).rounded())
        let minX = max(0, box.x - padX)
        let minY = max(0, box.y - padY)
        let maxX = min(imageWidth, box.x + box.width + padX)
        let maxY = min(imageHeight, box.y + box.height + padY)
        return PixelRect(x: minX, y: minY, width: maxX - minX, height: maxY - minY)
    }

    /// Size after scaling down so the long edge is at most `maxLongEdge`. Never scales up.
    public static func downscaledSize(width: Int, height: Int, maxLongEdge: Int = maxLongEdge) -> (width: Int, height: Int) {
        let longEdge = max(width, height)
        guard longEdge > maxLongEdge, longEdge > 0 else { return (width, height) }
        let scale = Double(maxLongEdge) / Double(longEdge)
        return (
            max(1, Int((Double(width) * scale).rounded())),
            max(1, Int((Double(height) * scale).rounded()))
        )
    }
}
