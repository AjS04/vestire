import CoreGraphics
import Foundation
import Vision
import VestireCore

/// Raw inputs for the K-03 suggesters: classifier labels and a small RGBA image.
public struct ItemAnalysis: Sendable, Equatable {
    /// `nil` when Vision classification failed (e.g. in the Simulator).
    public var labels: [ClassificationLabel]?
    /// Straight RGBA bytes, `side × side`. `nil` when the image could not be read.
    public var rgba: [UInt8]?
    public var side: Int

    public init(labels: [ClassificationLabel]?, rgba: [UInt8]?, side: Int) {
        self.labels = labels
        self.rgba = rgba
        self.side = side
    }

    /// Runs the Core suggesters on this analysis.
    public func suggestion(isCutout: Bool, learning: CategoryLearning = CategoryLearning()) -> ItemSuggestion {
        ItemSuggestion.make(labels: labels, rgba: rgba, width: side, height: side, isCutout: isCutout, learning: learning)
    }
}

/// Classifies the stored image with `VNClassifyImageRequest` and extracts a 64×64 pixel
/// sample for `DominantColor`. Runs off the main actor; never throws — a Vision failure
/// only leaves `labels` empty so the form falls back to neutral defaults.
public struct ItemAnalysisService: Sendable {
    public static let sampleSide = 64
    /// Labels below this are dropped before they reach Core (Core applies its own 0.3 cut-off).
    static let minimumKeptConfidence: Float = 0.05

    public init() {}

    @concurrent
    public func analyze(_ imageData: Data) async -> ItemAnalysis {
        guard let image = CutoutService.normalizedImage(from: imageData, maxLongEdge: 512) else {
            return ItemAnalysis(labels: nil, rgba: nil, side: Self.sampleSide)
        }
        let labels = Self.classify(image)
        let rgba = Self.rgbaSample(of: image, side: Self.sampleSide)
        return ItemAnalysis(labels: labels, rgba: rgba, side: Self.sampleSide)
    }

    static func classify(_ image: CGImage) -> [ClassificationLabel]? {
        let request = VNClassifyImageRequest()
        do {
            try VNImageRequestHandler(cgImage: image).perform([request])
        } catch {
            return nil
        }
        guard let results = request.results else { return nil }
        return results
            .filter { $0.confidence >= minimumKeptConfidence }
            .map { ClassificationLabel($0.identifier, confidence: $0.confidence) }
    }

    /// Draws `image` into a `side × side` RGBA buffer and un-premultiplies it.
    static func rgbaSample(of image: CGImage, side: Int) -> [UInt8]? {
        var bytes = [UInt8](repeating: 0, count: side * side * 4)
        let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: side, height: side,
                bitsPerComponent: 8, bytesPerRow: side * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.interpolationQuality = .medium
            context.draw(image, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard drawn else { return nil }

        for i in stride(from: 0, to: bytes.count, by: 4) {
            let alpha = bytes[i + 3]
            guard alpha > 0, alpha < 255 else { continue }
            for c in 0..<3 {
                bytes[i + c] = UInt8(min(255, (Int(bytes[i + c]) * 255 + Int(alpha) / 2) / Int(alpha)))
            }
        }
        return bytes
    }

    /// Every identifier Vision's classifier can return (used to keep `CategorySuggester.table` honest).
    static func supportedIdentifiers() -> Set<String> {
        Set((try? VNClassifyImageRequest().supportedIdentifiers()) ?? [])
    }
}
