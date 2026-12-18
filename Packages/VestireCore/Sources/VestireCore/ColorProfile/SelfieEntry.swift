/// Which screen "Farbanalyse starten" leads to (A-01, A-04). The camera status is passed in, so this
/// stays testable without a camera.
public enum SelfieEntry: Equatable, Sendable {
    /// Consent sheet (Flow-03b); the camera is not asked before.
    case consent
    /// Flow-04a "Die Kamera ist aus." instead of an empty camera.
    case cameraDenied
    /// Flow-04 with the camera.
    case camera

    public static func next(hasConsent: Bool, cameraDenied: Bool) -> SelfieEntry {
        guard hasConsent else { return .consent }
        return cameraDenied ? .cameraDenied : .camera
    }

    /// Back from the iOS settings on Flow-04a.
    public static func afterSettings(cameraDenied: Bool) -> SelfieEntry {
        cameraDenied ? .cameraDenied : .camera
    }
}
