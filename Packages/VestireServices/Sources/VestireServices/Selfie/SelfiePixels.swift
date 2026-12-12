import CoreGraphics
import Foundation
import VestireCore

/// Small RGBA copy of the selfie, in memory. Coordinates are pixels with the origin at the top left.
struct SelfiePixels {
    static let maximumLongEdge = 768

    let width: Int
    let height: Int
    private let bytes: [UInt8]

    init?(_ image: CGImage) {
        let scale = min(1, Double(Self.maximumLongEdge) / Double(max(image.width, image.height)))
        let width = max(1, Int(Double(image.width) * scale))
        let height = max(1, Int(Double(image.height) * scale))
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress, width: width, height: height,
                bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
            ) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        self.width = width
        self.height = height
        self.bytes = bytes
    }

    var bounds: CGRect { CGRect(x: 0, y: 0, width: width, height: height) }

    private func color(_ x: Int, _ y: Int) -> RGBColor {
        let i = (y * width + x) * 4
        return RGBColor(red: Double(bytes[i]) / 255, green: Double(bytes[i + 1]) / 255, blue: Double(bytes[i + 2]) / 255)
    }

    /// Colours inside `path`; `step` skips pixels where not every one is needed.
    func colors(in path: CGPath, step: Int = 1) -> [RGBColor] {
        let box = path.boundingBox.intersection(bounds)
        guard !box.isNull, !box.isEmpty else { return [] }
        var result: [RGBColor] = []
        for y in stride(from: Int(box.minY), to: min(height, Int(box.maxY.rounded(.up))), by: step) {
            for x in stride(from: Int(box.minX), to: min(width, Int(box.maxX.rounded(.up))), by: step)
            where path.contains(CGPoint(x: Double(x) + 0.5, y: Double(y) + 0.5)) {
                result.append(color(x, y))
            }
        }
        return result
    }
}

/// Where skin and brows are sampled, derived from the eye and brow landmarks.
/// Eyes, brows, lips, nose and hair are outside the skin regions.
struct SelfieRegions {
    let leftCheek: CGPath
    let rightCheek: CGPath
    let forehead: CGPath
    let brows: [CGPath]
    let eyeDistance: Double

    /// - Parameters: landmark points in pixels, origin at the top left.
    init?(leftEye: [CGPoint], rightEye: [CGPoint], leftBrow: [CGPoint], rightBrow: [CGPoint]) {
        guard let left = Self.center(leftEye), let right = Self.center(rightEye),
              let browCenter = Self.center(leftBrow + rightBrow), leftBrow.count > 2, rightBrow.count > 2
        else { return nil }
        let distance: Double = hypot(right.x - left.x, right.y - left.y)
        guard distance > 0 else { return nil }
        eyeDistance = distance

        // Along the eyes, and at a right angle away from the brows — so a tilted head works too.
        let along = CGVector(dx: (right.x - left.x) / distance, dy: (right.y - left.y) / distance)
        let fromBrows = CGVector(dx: (left.x + right.x) / 2 - browCenter.x, dy: (left.y + right.y) / 2 - browCenter.y)
        let side: Double = fromBrows.dx * -along.dy + fromBrows.dy * along.dx < 0 ? -1 : 1
        let down = CGVector(dx: -along.dy * side, dy: along.dx * side)

        func box(around point: CGPoint, down offset: Double, halfWidth: Double, halfHeight: Double) -> CGPath {
            let center = CGPoint(x: point.x + down.dx * offset * distance, y: point.y + down.dy * offset * distance)
            let w = halfWidth * distance
            let h = halfHeight * distance
            let path = CGMutablePath()
            path.addLines(between: [(-w, -h), (w, -h), (w, h), (-w, h)].map { (x: Double, y: Double) in
                CGPoint(x: center.x + along.dx * x + down.dx * y, y: center.y + along.dy * x + down.dy * y)
            })
            path.closeSubpath()
            return path
        }
        leftCheek = box(around: left, down: 0.62, halfWidth: 0.14, halfHeight: 0.12)
        rightCheek = box(around: right, down: 0.62, halfWidth: 0.14, halfHeight: 0.12)
        forehead = box(around: browCenter, down: -0.35, halfWidth: 0.3, halfHeight: 0.1)
        brows = [leftBrow, rightBrow].map { points in
            let path = CGMutablePath()
            path.addLines(between: points)
            path.closeSubpath()
            return path
        }
    }

    private static func center(_ points: [CGPoint]) -> CGPoint? {
        guard !points.isEmpty else { return nil }
        return CGPoint(
            x: points.reduce(0) { $0 + $1.x } / Double(points.count),
            y: points.reduce(0) { $0 + $1.y } / Double(points.count)
        )
    }
}
