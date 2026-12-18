import CoreGraphics
import Foundation
import Observation
import VestireCore
import VestireServices

/// Where the onboarding flow starts.
enum OnboardingStart: Hashable, Identifiable {
    /// First launch: 01 Willkommen.
    case firstRun
    /// 03 Deine Farben, from Heute or Profil. `opensAnalysis`: "Farbanalyse starten" was already tapped.
    case colors(opensAnalysis: Bool)
    /// 03a, "Fragebogen" in Profil.
    case questionnaire
    /// 05a, first screen after the app was closed during the analysis.
    case interrupted(ColorAnalysisStep, isFirstRun: Bool)

    var id: Self { self }
}

/// State of the onboarding flow: the navigation path, the answers and the selfie so far.
/// Nothing is stored before "Bestätigen" (Flow-06a). The selfie lives only here, in memory,
/// and is gone when the flow closes.
@MainActor
@Observable
final class OnboardingModel {
    enum Step: Hashable {
        case welcome, everyday, colors
        /// 0…2
        case question(Int)
        case selfie, cameraDenied, analysis, interrupted
        case result, confirm
    }

    let start: OnboardingStart
    /// First screen of this flow; it has no system back button.
    let root: Step
    var path: [Step] = []
    var questionnaire = ColorQuestionnaire()
    var feedback: ColorFeedback? = .fits
    var showsConsent = false

    /// Selfie that is being analysed.
    private(set) var selfie: CGImage?
    /// Crop for the draping picture on Flow-06.
    private(set) var portrait: SelfiePortrait?
    /// Step the analysis is working on; `nil` while it isn't running.
    private(set) var analysisStep: ColorAnalysisStep?
    private(set) var isAnalysisDone = false
    /// Why the last selfie gave no result, shown on Flow-04.
    private(set) var selfieFailure: ColorAnalysisFailure?
    private var selfieResult: ColorType?
    private(set) var source: ColorProfile.Source = .questionnaire

    private let service = ColorAnalysisService()
    /// Tells whether the camera was refused. Injected so previews and tests don't need a camera.
    private let isCameraDenied: () -> Bool
    /// Each step stays visible at least this long; the analysis itself takes a fraction of a second.
    private static let minimumStepTime: Duration = {
        #if DEBUG
        if let time = UITestEnvironment.analysisStepTime { return time }
        #endif
        return .milliseconds(900)
    }()

    init(start: OnboardingStart, isCameraDenied: @escaping () -> Bool = { SelfieCamera.permission == .denied }) {
        self.start = start
        self.isCameraDenied = isCameraDenied
        root = switch start {
        case .firstRun: .welcome
        case .colors: .colors
        case .questionnaire: .question(0)
        case .interrupted: .interrupted
        }
    }

    var isFirstRun: Bool {
        switch start {
        case .firstRun, .interrupted(_, isFirstRun: true): true
        default: false
        }
    }

    private var current: Step { path.last ?? root }

    // MARK: - Navigation

    func show(_ step: Step) {
        path.append(step)
    }

    /// "Farbanalyse starten" and "Doch lieber ein Selfie": consent first, then the camera step.
    func startSelfie(hasConsent: Bool) {
        if SelfieEntry.next(hasConsent: hasConsent, cameraDenied: false) == .consent {
            showsConsent = true
        } else {
            openCameraStep()
        }
    }

    func openCameraStep() {
        showsConsent = false
        selfieFailure = nil
        if SelfieEntry.next(hasConsent: true, cameraDenied: isCameraDenied()) == .cameraDenied {
            show(.cameraDenied)
        } else if let index = path.lastIndex(of: .selfie) {
            path.removeSubrange((index + 1)...)
        } else {
            show(.selfie)
        }
    }

    /// The user refused the system prompt on Flow-04.
    func cameraWasDenied() {
        guard current == .selfie else { return }
        path[path.count - 1] = .cameraDenied
    }

    /// Back from the Settings app: continue if the camera is allowed now.
    func recheckCamera() {
        guard current == .cameraDenied, SelfieEntry.afterSettings(cameraDenied: isCameraDenied()) == .camera else { return }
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
        guard question >= 2 else { return show(.question(question + 1)) }
        discardSelfie()
        source = .questionnaire
        show(.result)
    }

    /// "Analyse wiederholen": another selfie, or an empty questionnaire from question 1.
    func repeatAnalysis() {
        feedback = .fits
        switch source {
        case .selfie:
            openCameraStep()
        case .questionnaire:
            questionnaire = ColorQuestionnaire()
            showQuestionnaire()
        }
    }

    // MARK: - Selfie analysis (A-02, A-05)

    /// - Parameter aspectRatio: what the camera preview showed; `nil` for pictures from the library.
    func useSelfie(_ data: Data, aspectRatio: Double?) async {
        selfieFailure = nil
        guard let image = await service.selfie(from: data, aspectRatio: aspectRatio) else {
            selfieFailure = .unreadable
            return
        }
        // Closed or left in the meantime
        guard current == .selfie else { return }
        discardSelfie()
        selfie = image
        show(.analysis)
    }

    func reportSelfieFailure() {
        selfieFailure = .unreadable
    }

    /// Runs while Flow-05 is on screen; leaving the screen cancels it. `record` keeps the running step
    /// for the next launch and gets `nil` as soon as the analysis is over, however it ended.
    func runAnalysis(record: @escaping @MainActor (ColorAnalysisStep?) -> Void) async {
        guard let selfie, !isAnalysisDone else { return }
        defer {
            record(nil)
            analysisStep = nil
        }
        let pace = StepPace(minimum: Self.minimumStepTime)
        do {
            let result = try await service.analyze(selfie) { step in
                // The service waits here, so the screen always shows the step it is really at.
                await pace.waitForPreviousStep()
                await self.begin(step, record: record)
            }
            let portrait = await service.portrait(of: selfie)
            await pace.waitForPreviousStep()
            try Task.checkCancellation()
            isAnalysisDone = true
            record(nil)
            try await Task.sleep(for: .milliseconds(500))

            self.portrait = portrait
            selfieResult = result.type
            source = .selfie
            if current == .analysis { path[path.count - 1] = .result }
        } catch let failure as ColorAnalysisFailure {
            discardSelfie()
            selfieFailure = failure
            if current == .analysis { path.removeLast() }
        } catch {
            // Cancelled: back, close or another route.
            discardSelfie()
        }
    }

    private func begin(_ step: ColorAnalysisStep, record: @MainActor (ColorAnalysisStep?) -> Void) {
        guard !Task.isCancelled else { return }
        record(step)
        analysisStep = step
    }

    private func discardSelfie() {
        selfie = nil
        portrait = nil
        selfieResult = nil
        isAnalysisDone = false
    }

    // MARK: - Result

    var result: ColorType? {
        source == .selfie ? selfieResult : questionnaire.result
    }

    /// The profile to store after "Bestätigen".
    var confirmedProfile: ColorProfile? {
        guard let result, let feedback else { return nil }
        return ColorProfile(result: result, feedback: feedback, source: source)
    }
}

/// Keeps the steps readable: waits until the previous one was visible for `minimum`.
private actor StepPace {
    private let minimum: Duration
    private var last: ContinuousClock.Instant?

    init(minimum: Duration) { self.minimum = minimum }

    func waitForPreviousStep() async {
        if let last { try? await Task.sleep(until: last + minimum, clock: .continuous) }
        last = .now
    }
}
