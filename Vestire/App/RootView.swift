import SwiftUI
import DesignSystem
import VestireServices

/// Shows the onboarding once at first launch, then the tabs. Closing the onboarding counts as done.
/// If the app was closed during a selfie analysis, "Analyse unterbrochen" comes first (A-05).
struct RootView: View {
    @AppStorage(AppDefaults.onboardingKey) private var hasCompletedOnboarding = false

    @Environment(ColorProfileModel.self) private var colorProfile
    /// "Analyse unterbrochen" above the tabs.
    @State private var recovery: OnboardingStart?

    var body: some View {
        ZStack {
            if hasCompletedOnboarding {
                RootTabView().transition(.opacity)
                    .fullScreenCover(item: $recovery) { start in
                        OnboardingFlowView(start: start) { recovery = nil }
                    }
                    .onAppear {
                        if let step = colorProfile.interruptedStep { recovery = .interrupted(step, isFirstRun: false) }
                    }
            } else {
                OnboardingFlowView(start: firstRunStart) { hasCompletedOnboarding = true }
                    .transition(.opacity)
            }
        }
        .vAnimation(.easeInOut(duration: 0.25), value: hasCompletedOnboarding)
    }

    private var firstRunStart: OnboardingStart {
        colorProfile.interruptedStep.map { .interrupted($0, isFirstRun: true) } ?? .firstRun
    }
}

#Preview("Light") {
    DependenciesPreview { _ in RootView() }
}

#Preview("Dark") {
    DependenciesPreview { _ in RootView() }
        .preferredColorScheme(.dark)
}
