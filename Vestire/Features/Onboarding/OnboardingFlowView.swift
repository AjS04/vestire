import SwiftUI
import DesignSystem
import VestireCore

/// Onboarding and colour questionnaire (Flows 01–06, A-01, A-03, A-04, A-06, A-07).
/// Shown once at first launch; later Heute and Profil open it at "Deine Farben" or the questions.
/// Every step has a close button; leaving early never stores a profile.
struct OnboardingFlowView: View {
    @State private var model: OnboardingModel
    private let onFinish: () -> Void

    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(\.scenePhase) private var scenePhase
    @State private var didStart = false

    init(start: OnboardingStart, onFinish: @escaping () -> Void) {
        _model = State(initialValue: OnboardingModel(start: start))
        self.onFinish = onFinish
    }

    /// For previews: opens the flow at a given step.
    init(model: OnboardingModel, onFinish: @escaping () -> Void = {}) {
        _model = State(initialValue: model)
        self.onFinish = onFinish
    }

    var body: some View {
        NavigationStack(path: $model.path) {
            screen(model.root)
                .navigationDestination(for: OnboardingModel.Step.self, destination: screen)
        }
        .tint(VColor.textPrimary)
        .sheet(isPresented: $model.showsConsent) {
            ConsentSheet(
                onAgree: {
                    colorProfile.giveConsent()
                    model.openCameraStep()
                },
                onQuestionnaire: model.showQuestionnaire
            )
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { model.recheckCamera() }
        }
        .onAppear {
            guard !didStart else { return }
            didStart = true
            if model.start == .colors(opensAnalysis: true) { startSelfie() }
        }
    }

    private func screen(_ step: OnboardingModel.Step) -> some View {
        content(step)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(label(step))
                        .vFont(VFont.footnote.limited(to: 20))
                        .foregroundStyle(VColor.textSecondary)
                        .accessibilityLabel(spokenLabel(step))
                }
                if step == .welcome {
                    ToolbarItem(placement: .topBarLeading) {
                        Text("vestire")
                            .vFont(VFont.wordmark.limited(to: 25))
                            .foregroundStyle(VColor.textPrimary)
                            .fixedSize()
                            // Aligns with the content margin below.
                            .padding(.leading, VSpacing.s)
                    }
                    .sharedBackgroundVisibility(.hidden)
                } else if step == model.root {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Zurück", systemImage: "chevron.left", action: onFinish)
                            .tint(VColor.textPrimary)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Schließen", systemImage: "xmark", action: onFinish)
                        .tint(VColor.textPrimary)
                        .accessibilityLabel(model.isFirstRun ? "Einführung schließen" : "Farbanalyse schließen")
                }
            }
    }

    @ViewBuilder
    private func content(_ step: OnboardingModel.Step) -> some View {
        switch step {
        case .welcome:
            WelcomeView { model.show(.everyday) }
        case .everyday:
            EverydayView { model.show(.colors) }
        case .colors:
            YourColorsView(onStart: startSelfie, onQuestionnaire: model.showQuestionnaire, onLater: onFinish)
        case .question(let index):
            QuestionnaireView(
                index: index,
                questionnaire: $model.questionnaire,
                onNext: { model.next(after: index) },
                onSelfie: startSelfie
            )
        case .selfie:
            SelfiePlaceholderView(onQuestionnaire: model.showQuestionnaire, onLater: onFinish)
        case .cameraDenied:
            CameraDeniedView(onQuestionnaire: model.showQuestionnaire)
        case .result:
            if let type = model.result {
                ColorProfileContent(type: type)
                    .vActionBar {
                        VButton("Meinen Kleiderschrank entdecken") { model.show(.confirm) }
                    }
            }
        case .confirm:
            if let type = model.result {
                ConfirmProfileView(
                    type: type,
                    feedback: $model.feedback,
                    onConfirm: confirm,
                    onRepeat: model.repeatAnalysis
                )
            }
        }
    }

    private func startSelfie() {
        model.startSelfie(hasConsent: colorProfile.consentDate != nil)
    }

    private func confirm() {
        guard let profile = model.confirmedProfile else { return }
        colorProfile.save(profile)
        onFinish()
    }

    // MARK: - Step label

    private func number(_ step: OnboardingModel.Step) -> Int {
        switch step {
        case .welcome: 1
        case .everyday: 2
        case .colors: 3
        case .question, .selfie, .cameraDenied: 4
        case .result, .confirm: 6
        }
    }

    private func label(_ step: OnboardingModel.Step) -> String {
        if case .question(let index) = step { return "FARBEN · FRAGE \(index + 1) / 3" }
        // Opened from Heute or Profil this is not "Dein Start" any more.
        return model.isFirstRun ? "DEIN START · \(number(step)) / 6" : "FARBPROFIL"
    }

    private func spokenLabel(_ step: OnboardingModel.Step) -> String {
        if case .question(let index) = step { return "Farben, Frage \(index + 1) von 3" }
        return model.isFirstRun ? "Dein Start, Schritt \(number(step)) von 6" : "Farbprofil"
    }
}

/// Shared layout of the steps: scrolling content with the spec's paddings on `surface/background`.
struct OnboardingScreen<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.m) { content }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, VSpacing.page)
                .padding(.top, VSpacing.m)
                .padding(.bottom, VSpacing.xl)
        }
        .scrollBounceBehavior(.basedOnSize)
        .background(VColor.background)
    }
}

/// 34 SB title with an optional 16 R intro.
struct OnboardingTitle: View {
    let title: String
    var intro: String?

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text(title)
                .vFont(VFont.screenTitle)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            if let intro {
                Text(intro)
                    .vFont(VFont.body)
                    .foregroundStyle(VColor.textSecondary)
            }
        }
    }
}

extension OnboardingModel {
    /// A model that is already at `path`, with answers for "Warmer Frühling".
    static func preview(_ start: OnboardingStart = .firstRun, path: [Step] = []) -> OnboardingModel {
        let model = OnboardingModel(start: start, isCameraDenied: { false })
        model.questionnaire = ColorQuestionnaire(veins: .greenish, jewellery: .gold, contrast: .soft)
        model.path = path
        return model
    }
}

#Preview("Light · Start") {
    OnboardingFlowView(model: .preview())
        .environment(ColorProfileModel.preview())
        .environment(WeatherModel.preview(.loading))
}

#Preview("Dark · Ergebnis") {
    OnboardingFlowView(model: .preview(path: [.everyday, .colors, .question(0), .question(1), .question(2), .result]))
        .environment(ColorProfileModel.preview())
        .environment(WeatherModel.preview(.loading))
        .preferredColorScheme(.dark)
}
