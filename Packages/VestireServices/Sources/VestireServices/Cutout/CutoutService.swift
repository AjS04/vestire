import CoreImage
import Foundation
import ImageIO
import UniformTypeIdentifiers
import Vision
import VestireCore

/// Result of a cut-out attempt (K-01 success, K-02 failure).
public enum CutoutResult: Sendable, Equatable {
    /// Transparent PNG cropped to the garment.
    case success(cutout: Data)
    case failure(reason: CutoutFailureReason)
}

/// Frees a garment from its background on device with Vision's
/// `VNGenerateForegroundInstanceMaskRequest`.
///
/// Pipeline: normalise orientation → downscale to `CutoutRules.maxLongEdge` → foreground mask
/// (off the main actor) → check `CutoutRules` → apply mask → crop to the mask with padding → PNG.
/// Everything runs in memory; no temp files are written.
public struct CutoutService: Sendable {
    public init() {}

    /// Cuts out the garment in `imageData` (JPEG, HEIC, PNG …).
    /// Throws only `CancellationError`; every other problem is a `.failure`.
    @concurrent
    public func cutout(from imageData: Data) async throws -> CutoutResult {
        guard let image = Self.normalizedImage(from: imageData) else {
            return .failure(reason: .visionError("Bild konnte nicht gelesen werden."))
        }
        try Task.checkCancellation()

        let request = VNGenerateForegroundInstanceMaskRequest()
        let handler = VNImageRequestHandler(cgImage: image)
        let box = CancelBox(request)
        do {
            try await withTaskCancellationHandler {
                try handler.perform([request])
            } onCancel: {
                box.cancel()
            }
        } catch {
            try Task.checkCancellation()
            return .failure(reason: .visionError(error.localizedDescription))
        }
        try Task.checkCancellation()

        guard let observation = request.results?.first, !observation.allInstances.isEmpty else {
            return .failure(reason: .noInstance)
        }

        do {
            let mask = try observation.generateScaledMaskForImage(forInstances: observation.allInstances, from: handler)
            let stats = Self.stats(of: mask)
            if let reason = CutoutRules.failure(instanceCount: observation.allInstances.count, coverage: stats.coverage) {
                return .failure(reason: reason)
            }
            guard let box = stats.boundingBox else { return .failure(reason: .noInstance) }
            try Task.checkCancellation()

            let masked = try observation.generateMaskedImage(
                ofInstances: observation.allInstances,
                from: handler,
                croppedToInstancesExtent: false
            )
            let crop = CutoutRules.paddedCrop(box, imageWidth: image.width, imageHeight: image.height)
            guard let png = Self.croppedPNG(from: masked, crop: crop) else {
                return .failure(reason: .visionError("Freigestelltes Bild konnte nicht erzeugt werden."))
            }
            return .success(cutout: png)
        } catch {
            try Task.checkCancellation()
            return .failure(reason: .visionError(error.localizedDescription))
        }
    }

    /// The photo with orientation applied and downscaled, as JPEG — what
    /// "Ohne Freistellen speichern" stores.
    @concurrent
    public func normalizedJPEG(from imageData: Data, quality: Double = 0.85) async -> Data? {
        guard let image = Self.normalizedImage(from: imageData) else { return nil }
        return Self.encode(image, type: .jpeg, quality: quality)
    }

    // MARK: - Steps (internal for tests)

    /// Applies the EXIF orientation and caps the long edge at `maxLongEdge`. Never upscales.
    static func normalizedImage(from data: Data, maxLongEdge: Int = CutoutRules.maxLongEdge) -> CGImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let width = properties[kCGImagePropertyPixelWidth] as? Int,
              let height = properties[kCGImagePropertyPixelHeight] as? Int
        else { return nil }

        let target = CutoutRules.downscaledSize(width: width, height: height, maxLongEdge: maxLongEdge)
        let options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceThumbnailMaxPixelSize: max(target.width, target.height),
            kCGImageSourceShouldCacheImmediately: true
        ]
        return CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary)
    }

    /// Reads the Vision mask (one 32-bit float per pixel) into `MaskStats`.
    static func stats(of mask: CVPixelBuffer) -> MaskStats {
        CVPixelBufferLockBaseAddress(mask, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(mask, .readOnly) }
        guard CVPixelBufferGetPixelFormatType(mask) == kCVPixelFormatType_OneComponent32Float,
              let base = CVPixelBufferGetBaseAddress(mask)
        else { return MaskStats(coverage: 0, boundingBox: nil) }

        let width = CVPixelBufferGetWidth(mask)
        let height = CVPixelBufferGetHeight(mask)
        let stride = CVPixelBufferGetBytesPerRow(mask) / MemoryLayout<Float>.size
        let buffer = UnsafeBufferPointer(start: base.assumingMemoryBound(to: Float.self), count: stride * height)
        return CutoutRules.stats(mask: buffer, width: width, height: height, rowStride: stride)
    }

    /// Crops the masked (transparent background) image and encodes it as PNG with alpha.
    static func croppedPNG(from masked: CVPixelBuffer, crop: PixelRect) -> Data? {
        let ciImage = CIImage(cvPixelBuffer: masked)
        let context = CIContext(options: [.cacheIntermediates: false])
        guard let full = context.createCGImage(ciImage, from: ciImage.extent),
              let cropped = full.cropping(to: CGRect(x: crop.x, y: crop.y, width: crop.width, height: crop.height))
        else { return nil }
        return encode(cropped, type: .png)
    }

    static func encode(_ image: CGImage, type: UTType, quality: Double = 1) -> Data? {
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, type.identifier as CFString, 1, nil) else { return nil }
        let options: [CFString: Any] = [kCGImageDestinationLossyCompressionQuality: quality]
        CGImageDestinationAddImage(destination, image, options as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return data as Data
    }
}

/// Lets the task-cancellation handler cancel the running Vision request.
/// `VNRequest.cancel()` is documented as callable from any thread.
private final class CancelBox: @unchecked Sendable {
    private let request: VNRequest
    init(_ request: VNRequest) { self.request = request }
    func cancel() { request.cancel() }
}
