import SwiftUI
import DesignSystem

/// Shows the onboarding once at first launch, then the tabs. Closing the onboarding counts as done.
struct RootView: View {
    static let hasCompletedOnboardingKey = "hasCompletedOnboarding"

    @AppStorage(RootView.hasCompletedOnboardingKey) private var hasCompletedOnboarding = false

    var body: some View {
        ZStack {
            if hasCompletedOnboarding {
                RootTabView().transition(.opacity)
            } else {
                OnboardingFlowView(start: .firstRun) { hasCompletedOnboarding = true }
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: hasCompletedOnboarding)
    }
}

#Preview("Light") {
    RootView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(.loading))
        .environment(ColorProfileModel.preview())
}

#Preview("Dark") {
    RootView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(.loading))
        .environment(ColorProfileModel.preview())
        .preferredColorScheme(.dark)
}
