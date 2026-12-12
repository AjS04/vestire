#if os(iOS)
import AVFoundation
import Foundation

/// Front camera for Flow-04. Pictures are handed over as `Data` in memory; nothing is written to disk.
/// All session work happens on a private queue, so the main thread never waits for the camera.
public final class SelfieCamera: NSObject, @unchecked Sendable {
    public enum Permission: Sendable { case notDetermined, allowed, denied }
    public enum CameraError: Error { case unavailable, captureFailed }

    /// For the preview layer only.
    public let session = AVCaptureSession()

    private let queue = DispatchQueue(label: "de.hszg.vestire.selfie-camera")
    // Only touched on `queue`.
    private let output = AVCapturePhotoOutput()
    private var input: AVCaptureDeviceInput?
    private var rotation: AVCaptureDevice.RotationCoordinator?
    private var pending: CheckedContinuation<Data, Error>?

    /// Reads the status; never shows the system prompt.
    public static var permission: Permission {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: .allowed
        case .notDetermined: .notDetermined
        default: .denied
        }
    }

    /// Shows the system prompt the first time. Call it only after the user gave consent (A-01).
    public static func requestPermission() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }

    /// True when there is both a front and a back camera.
    public static var canSwitch: Bool { device(.front) != nil && device(.back) != nil }

    private static func device(_ position: AVCaptureDevice.Position) -> AVCaptureDevice? {
        AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: position)
    }

    /// Starts the preview with the front camera. Throws when there is no camera (Simulator).
    public func start() async throws {
        try await onQueue { [self] in
            if input == nil { try configure(.front) }
            if !session.isRunning { session.startRunning() }
        }
    }

    public func stop() {
        queue.async { [self] in
            if session.isRunning { session.stopRunning() }
        }
    }

    public func switchCamera() async throws {
        try await onQueue { [self] in
            try configure(input?.device.position == .front ? .back : .front)
        }
    }

    /// Takes one picture, encoded as HEIC or JPEG.
    public func capture() async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            queue.async { [self] in
                guard session.isRunning, pending == nil, let connection = output.connection(with: .video) else {
                    continuation.resume(throwing: CameraError.unavailable)
                    return
                }
                if let angle = rotation?.videoRotationAngleForHorizonLevelCapture,
                   connection.isVideoRotationAngleSupported(angle) {
                    connection.videoRotationAngle = angle
                }
                // Same orientation as the preview, like a mirror.
                if connection.isVideoMirroringSupported {
                    connection.automaticallyAdjustsVideoMirroring = false
                    connection.isVideoMirrored = input?.device.position == .front
                }
                pending = continuation
                let settings = AVCapturePhotoSettings()
                settings.flashMode = .off
                output.capturePhoto(with: settings, delegate: self)
            }
        }
    }

    // MARK: - On `queue`

    private func configure(_ position: AVCaptureDevice.Position) throws {
        guard let device = Self.device(position) else { throw CameraError.unavailable }
        let newInput = try AVCaptureDeviceInput(device: device)
        session.beginConfiguration()
        defer { session.commitConfiguration() }
        session.sessionPreset = .photo
        let oldInput = input
        if let oldInput { session.removeInput(oldInput) }
        guard session.canAddInput(newInput) else {
            if let oldInput { session.addInput(oldInput) }
            throw CameraError.unavailable
        }
        session.addInput(newInput)
        input = newInput
        rotation = AVCaptureDevice.RotationCoordinator(device: device, previewLayer: nil)
        if !session.outputs.contains(output) {
            guard session.canAddOutput(output) else { throw CameraError.unavailable }
            session.addOutput(output)
        }
    }

    private func onQueue(_ work: @escaping @Sendable () throws -> Void) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            queue.async { continuation.resume(with: Result(catching: work)) }
        }
    }
}

extension SelfieCamera: AVCapturePhotoCaptureDelegate {
    public func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        let data = error == nil ? photo.fileDataRepresentation() : nil
        finish(data)
    }

    /// Also called when no photo was delivered, e.g. because the session stopped.
    public func photoOutput(
        _ output: AVCapturePhotoOutput, didFinishCaptureFor resolvedSettings: AVCaptureResolvedPhotoSettings, error: Error?
    ) {
        finish(nil)
    }

    private func finish(_ data: Data?) {
        queue.async { [self] in
            guard let pending else { return }
            self.pending = nil
            if let data { pending.resume(returning: data) } else { pending.resume(throwing: CameraError.captureFailed) }
        }
    }
}
#endif
