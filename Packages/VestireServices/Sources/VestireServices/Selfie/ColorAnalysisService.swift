import CoreGraphics
import CoreImage
import Foundation
import Vision
import VestireCore

/// Picture for the draping comparison. Only for display, only in memory.
public struct SelfiePortrait: Sendable {
    public let image: CGImage
    /// Where the chin is, as a share of width and height from the top left.
    public let chin: CGPoint

    public init(image: CGImage, chin: CGPoint) {
        self.image = image
        self.chin = chin
    }
}

/// Colour analysis of a selfie (A-02), entirely on the device: Vision finds the face, the rules in
/// `SelfieClassifier` turn skin and brow colours into one of four colour types.
///
/// The picture only exists in memory. Measurements stay local to this file: they are neither
/// returned nor stored nor logged. Keep it that way (spec 5.7, EU AI Act Art. 5).
public struct ColorAnalysisService: Sendable {
    /// Faces whose eyes are closer together than this (in sampled pixels) are too small to read.
    static let minimumEyeDistance = 24.0
    /// Eye distance relative to the width of the detected face; about 0.4 when looking at the camera.
    static let plausibleEyeDistance = 0.25...0.65

    public init() {}

    /// Reads an image upright, downscaled and, for camera pictures, cropped around the centre to what
    /// the preview showed (`aspectRatio` = width / height).
    @concurrent
    public func selfie(from data: Data, aspectRatio: Double? = nil) async -> CGImage? {
        guard let image = CutoutService.normalizedImage(from: data, maxLongEdge: 1600) else { return nil }
        guard let aspectRatio else { return image }
        return image.cropping(to: Self.centeredCrop(width: image.width, height: image.height, aspectRatio: aspectRatio))
    }

    /// Runs the three steps. `onStep` is called when a step begins and the step waits for it, so the
    /// caller can record the step before any work is done.
    /// Throws `ColorAnalysisFailure`, or `CancellationError` when the task was cancelled.
    @concurrent
    public func analyze(
        _ image: CGImage,
        onStep: @Sendable (ColorAnalysisStep) async -> Void = { _ in }
    ) async throws -> ColorAnalysisResult {
        // 1. Exactly one face, enough light
        await onStep(.light)
        try Task.checkCancellation()
        let face = try Self.singleFace(in: image)
        guard let pixels = SelfiePixels(image) else { throw ColorAnalysisFailure.unreadable }
        if let problem = SelfieClassifier.lightProblem(Self.light(of: face, in: pixels)) { throw problem }

        // 2. Undertone from cheeks and forehead
        await onStep(.undertone)
        try Task.checkCancellation()
        let samples = try Self.samples(of: face, in: image, pixels: pixels)
        guard let skin = SelfieClassifier.skin(samples) else { throw ColorAnalysisFailure.unreadable }
        let undertone = SelfieClassifier.undertone(ofSkin: skin)

        // 3. Contrast to the brows, colour type and palette
        await onStep(.palette)
        try Task.checkCancellation()
        guard let brows = SelfieClassifier.brows(samples) else { throw ColorAnalysisFailure.unreadable }
        return ColorAnalysisResult(
            type: SelfieClassifier.type(undertone: undertone, skin: skin, brows: brows),
            undertone: undertone,
            steps: ColorAnalysisStep.allCases.map { ColorAnalysisStepResult(step: $0, isCompleted: true) }
        )
    }

    /// The selfie cropped for the draping picture (Flow-06), with room for the fabric below the chin.
    /// `nil` when no single face is found; the caller then shows the silhouette.
    @concurrent
    public func portrait(of image: CGImage) async -> SelfiePortrait? {
        guard let box = try? Self.singleFace(in: image).boundingBox else { return nil }
        let face = CGRect(
            x: box.minX * Double(image.width), y: (1 - box.maxY) * Double(image.height),
            width: box.width * Double(image.width), height: box.height * Double(image.height)
        )
        let crop = Self.portraitCrop(face: face, width: image.width, height: image.height)
        guard let cropped = image.cropping(to: crop) else { return nil }
        return SelfiePortrait(
            image: cropped,
            chin: CGPoint(x: (face.midX - crop.minX) / crop.width, y: (face.maxY - crop.minY) / crop.height)
        )
    }

    // MARK: - Steps (internal for tests)

    /// 3:2, the face about half as high as the crop and the chin at 70 %, moved inside the picture.
    static func portraitCrop(face: CGRect, width: Int, height: Int) -> CGRect {
        let (imageWidth, imageHeight) = (Double(width), Double(height))
        let cropHeight = min(face.height * 2, imageWidth / 1.5, imageHeight)
        let cropWidth = min(cropHeight * 1.5, imageWidth)
        let x = min(max(face.midX - cropWidth / 2, 0), imageWidth - cropWidth)
        let y = min(max(face.maxY - cropHeight * 0.7, 0), imageHeight - cropHeight)
        return CGRect(x: x.rounded(), y: y.rounded(), width: cropWidth.rounded(.down), height: cropHeight.rounded(.down))
    }

    static func centeredCrop(width: Int, height: Int, aspectRatio: Double) -> CGRect {
        let (w, h) = (Double(width), Double(height))
        let size = w / h > aspectRatio
            ? CGSize(width: (h * aspectRatio).rounded(), height: h)
            : CGSize(width: w, height: (w / aspectRatio).rounded())
        return CGRect(x: ((w - size.width) / 2).rounded(), y: ((h - size.height) / 2).rounded(), width: size.width, height: size.height)
    }

    static func singleFace(in image: CGImage) throws -> VNFaceObservation {
        let request = VNDetectFaceRectanglesRequest()
        try perform(request, on: image)
        let faces = request.results ?? []
        guard let face = faces.first else { throw ColorAnalysisFailure.noFace }
        guard faces.count == 1 else { throw ColorAnalysisFailure.severalFaces }
        return face
    }

    static func light(of face: VNFaceObservation, in pixels: SelfiePixels) -> SelfieLight {
        let box = face.boundingBox
        let rect = CGRect(
            x: box.minX * Double(pixels.width), y: (1 - box.maxY) * Double(pixels.height),
            width: box.width * Double(pixels.width), height: box.height * Double(pixels.height)
        )
        // Inset: leaves out most of the hair and background around the face.
        let inner = rect.insetBy(dx: rect.width * 0.15, dy: rect.height * 0.15)
        return SelfieLight(
            face: pixels.colors(in: CGPath(rect: inner, transform: nil), step: 2),
            image: pixels.colors(in: CGPath(rect: pixels.bounds, transform: nil), step: 6)
        )
    }

    static func samples(of face: VNFaceObservation, in image: CGImage, pixels: SelfiePixels) throws -> SelfieSamples {
        let points = try eyesAndBrows(of: face, in: image, size: pixels.bounds.size)
        guard let regions = SelfieRegions(
            leftEye: points.leftEye, rightEye: points.rightEye, leftBrow: points.leftBrow, rightBrow: points.rightBrow
        ) else { throw ColorAnalysisFailure.unreadable }
        let faceWidth = face.boundingBox.width * Double(pixels.width)
        // Implausible landmarks, or a face turned far to the side: no result rather than a random one.
        guard plausibleEyeDistance.contains(regions.eyeDistance / faceWidth) else { throw ColorAnalysisFailure.unreadable }
        guard regions.eyeDistance >= minimumEyeDistance else { throw ColorAnalysisFailure.noFace }

        func lab(_ path: CGPath) -> [LabColor] { pixels.colors(in: path).map(LabColor.init) }
        return SelfieSamples(
            leftCheek: lab(regions.leftCheek), rightCheek: lab(regions.rightCheek),
            forehead: lab(regions.forehead), brows: regions.brows.flatMap(lab)
        )
    }

    /// Landmark points in pixels, origin at the top left.
    struct EyesAndBrows {
        var leftEye: [CGPoint]
        var rightEye: [CGPoint]
        var leftBrow: [CGPoint]
        var rightBrow: [CGPoint]
    }

    #if targetEnvironment(simulator)
    /// Vision's landmark model returns wrong positions in the Simulator (both eyes end up on the nose).
    /// `CIDetector` finds the eyes there; the brows are looked for just above. Only the positions come
    /// from here: light check, colours and rules are the same code as on the device.
    static func eyesAndBrows(of face: VNFaceObservation, in image: CGImage, size: CGSize) throws -> EyesAndBrows {
        let detector = CIDetector(ofType: CIDetectorTypeFace, context: nil, options: [CIDetectorAccuracy: CIDetectorAccuracyHigh])
        guard let found = detector?.features(in: CIImage(cgImage: image)).first as? CIFaceFeature,
              found.hasLeftEyePosition, found.hasRightEyePosition
        else { throw ColorAnalysisFailure.unreadable }
        func point(_ position: CGPoint) -> CGPoint {
            CGPoint(
                x: position.x / Double(image.width) * size.width,
                y: (1 - position.y / Double(image.height)) * size.height
            )
        }
        let (left, right) = (point(found.leftEyePosition), point(found.rightEyePosition))
        let distance = hypot(right.x - left.x, right.y - left.y)
        func brow(above eye: CGPoint) -> [CGPoint] {
            [(-0.3, -0.45), (0.3, -0.45), (0.3, -0.31), (-0.3, -0.31)].map {
                CGPoint(x: eye.x + $0.0 * distance, y: eye.y + $0.1 * distance)
            }
        }
        return EyesAndBrows(leftEye: [left], rightEye: [right], leftBrow: brow(above: left), rightBrow: brow(above: right))
    }
    #else
    static func eyesAndBrows(of face: VNFaceObservation, in image: CGImage, size: CGSize) throws -> EyesAndBrows {
        let request = VNDetectFaceLandmarksRequest()
        request.inputFaceObservations = [face]
        try perform(request, on: image)
        guard let landmarks = request.results?.first?.landmarks else { throw ColorAnalysisFailure.unreadable }
        func points(_ region: VNFaceLandmarkRegion2D?) -> [CGPoint] {
            // Vision's origin is at the bottom left.
            (region?.pointsInImage(imageSize: size) ?? []).map { CGPoint(x: $0.x, y: size.height - $0.y) }
        }
        return EyesAndBrows(
            leftEye: points(landmarks.leftEye), rightEye: points(landmarks.rightEye),
            leftBrow: points(landmarks.leftEyebrow), rightBrow: points(landmarks.rightEyebrow)
        )
    }
    #endif

    private static func perform(_ request: VNImageBasedRequest, on image: CGImage) throws {
        #if targetEnvironment(simulator)
        // The Simulator has no Neural Engine and its GPU can't run the face detector; the CPU can.
        for (stage, devices) in (try? request.supportedComputeStageDevices) ?? [:] {
            for case .cpu(let device) in devices { request.setComputeDevice(.cpu(device), for: stage) }
        }
        #endif
        do {
            try VNImageRequestHandler(cgImage: image).perform([request])
        } catch {
            // The error text is dropped on purpose; nothing about the picture is logged.
            throw ColorAnalysisFailure.unreadable
        }
    }
}
