import XCTest

/// Colours measured in screenshots.
extension UIImage {
    /// 0 is black, 1 is white.
    func meanBrightness() throws -> Double {
        let pixels = try rgba(width: 32, height: 32, of: XCTUnwrap(cgImage))
        let sum = pixels.reduce(0) { $0 + 0.2126 * $1.x + 0.7152 * $1.y + 0.0722 * $1.z }
        return sum / Double(pixels.count)
    }

    /// WCAG contrast between the most common colour in the area (the background) and the colour that
    /// differs most from it (the middle of the letters). Only meaningful for text without a picture.
    func textContrast(in frame: CGRect) throws -> Double {
        let area = CGRect(x: frame.minX * scale, y: frame.minY * scale, width: frame.width * scale, height: frame.height * scale)
        guard let part = try XCTUnwrap(cgImage).cropping(to: area.integral), part.width > 0, part.height > 0 else { return 1 }
        let pixels = try rgba(width: part.width, height: part.height, of: part)
        let counts = Dictionary(pixels.map { ($0, 1) }, uniquingKeysWith: +)
        guard let background = counts.max(by: { $0.value < $1.value })?.key else { return 1 }
        // A colour that appears only a few times can be noise.
        return counts.filter { $0.value >= 5 }.keys.map { Self.contrast($0, background) }.max() ?? 1
    }

    private static func contrast(_ a: SIMD3<Double>, _ b: SIMD3<Double>) -> Double {
        func luminance(_ color: SIMD3<Double>) -> Double {
            func linear(_ value: Double) -> Double { value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4) }
            return 0.2126 * linear(color.x) + 0.7152 * linear(color.y) + 0.0722 * linear(color.z)
        }
        let (first, second) = (luminance(a), luminance(b))
        return (max(first, second) + 0.05) / (min(first, second) + 0.05)
    }

    private func rgba(width: Int, height: Int, of image: CGImage) throws -> [SIMD3<Double>] {
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        try bytes.withUnsafeMutableBytes { buffer in
            let context = try XCTUnwrap(CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: XCTUnwrap(CGColorSpace(name: CGColorSpace.sRGB)), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return stride(from: 0, to: bytes.count, by: 4).map {
            SIMD3(Double(bytes[$0]), Double(bytes[$0 + 1]), Double(bytes[$0 + 2])) / 255
        }
    }
}
