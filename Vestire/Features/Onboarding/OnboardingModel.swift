import AVFoundation
import Observation
import VestireCore

/// Where the onboarding flow starts.
enum OnboardingStart: Hashable, Identifiable {
    /// First launch: 01 Willkommen.
    case firstRun
    /// 03 Deine Farben, from Heute or Profil. `opensAnalysis`: "Farbanalyse starten" was already tapped.
    case colors(opensAnalysis: Bool)
    /// 03a, "Analyse wiederholen" in Profil.
    case questionnaire

    var id: Self { self }
}

/// State of the onboarding flow: the navigation path and the answers so far.
/// Nothing is stored before "Bestätigen" (Flow-06a).
@MainActor
@Observable
final class OnboardingModel {
    enum Step: Hashable {
        case welcome, everyday, colors
        /// 0…2
        case question(Int)
        case selfie, cameraDenied
        case result, confirm
    }

    let start: OnboardingStart
    /// First screen of this flow; it has no system back button.
    let root: Step
    var path: [Step] = []
    var questionnaire = ColorQuestionnaire()
    var feedback: ColorFeedback? = .fits
    var showsConsent = false

    /// Tells whether the camera was refused. Injected so previews and tests don't need a camera.
    private let isCameraDenied: () -> Bool

    init(start: OnboardingStart, isCameraDenied: @escaping () -> Bool = OnboardingModel.systemCameraDenied) {
        self.start = start
        self.isCameraDenied = isCameraDenied
        root = switch start {
        case .firstRun: .welcome
        case .colors: .colors
        case .questionnaire: .question(0)
        }
    }

    /// Only reads the status; never triggers the permission prompt.
    nonisolated static func systemCameraDenied() -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .denied, .restricted: true
        default: false
        }
    }

    var isFirstRun: Bool { start == .firstRun }
    private var current: Step { path.last ?? root }

    // MARK: - Navigation

    func show(_ step: Step) {
        path.append(step)
    }

    /// "Farbanalyse starten" and "Doch lieber ein Selfie": consent first, then the camera step.
    func startSelfie(hasConsent: Bool) {
        if hasConsent { openCameraStep() } else { showsConsent = true }
    }

    func openCameraStep() {
        showsConsent = false
        show(isCameraDenied() ? .cameraDenied : .selfie)
    }

    /// Back from the Settings app: continue if the camera is allowed now.
    func recheckCamera() {
        guard current == .cameraDenied, !isCameraDenied() else { return }
        path[path.count - 1] = .selfie
    }

    /// Opens the questions, or returns to them when they are already below the current step.
    func showQuestionnaire() {
        showsConsent = false
        if case .question = current { return }
        if let index = path.firstIndex(of: .question(0)) {
            path.removeSubrange((index + 1)...)
        } else if root == .question(0) {
            path = []
        } else {
            show(.question(0))
        }
    }

    func next(after question: Int) {
        show(question < 2 ? .question(question + 1) : .result)
    }

    /// "Analyse wiederholen": empty questionnaire from question 1.
    func repeatAnalysis() {
        questionnaire = ColorQuestionnaire()
        feedback = .fits
        showQuestionnaire()
    }

    // MARK: - Result

    var result: ColorType? { questionnaire.result }

    /// The profile to store after "Bestätigen".
    var confirmedProfile: ColorProfile? {
        guard let result, let feedback else { return nil }
        return ColorProfile(result: result, feedback: feedback, source: .questionnaire)
    }
}
