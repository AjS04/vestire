import Foundation
#if os(iOS)
import AVFoundation
#endif

/// Camera permission for "Foto aufnehmen" in the add-item flow (K-01, Beleg D4).
public enum CameraAccess {
    public enum Permission: Sendable { case notDetermined, allowed, denied }

    /// What tapping "Foto aufnehmen" does.
    public enum Step: Equatable, Sendable {
        /// Open the camera.
        case open
        /// Show the iOS prompt first (the tapped row already said what the camera is for).
        case ask
        /// Refused or restricted: explain, offer the iOS settings and the photo library instead.
        case explainDenied
    }

    public static func step(for permission: Permission) -> Step {
        switch permission {
        case .allowed: .open
        case .notDetermined: .ask
        case .denied: .explainDenied
        }
    }

    #if os(iOS)
    /// Reads the status; never shows the prompt.
    public static var permission: Permission {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized: .allowed
        case .notDetermined: .notDetermined
        default: .denied
        }
    }

    /// Shows the iOS prompt the first time.
    public static func request() async -> Bool {
        await AVCaptureDevice.requestAccess(for: .video)
    }
    #endif
}
