import SwiftUI
import DesignSystem
import VestireCore

/// Profil → Farbprofil (A-06): the stored profile, or the way to get one.
struct ColorProfileScreen: View {
    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(\.dismiss) private var dismiss
    @State private var flow: OnboardingStart?

    var body: some View {
        Group {
            if let profile = colorProfile.profile {
                ColorProfileContent(type: profile.type)
                    // A repeated analysis starts again with the first colours.
                    .id(profile)
                    .vActionBar {
                        VButton("Meinen Kleiderschrank entdecken") { dismiss() }
                        VButton("Analyse wiederholen", kind: .tertiary) { flow = .questionnaire }
                    }
            } else {
                ScrollView {
                    VEmptyState(
                        systemImage: "paintpalette",
                        title: "Noch kein Farbprofil",
                        message: "Finde heraus, welche Farben zu dir passen. Vestire achtet dann bei deinen Outfits darauf."
                    )
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, VSpacing.page)
                    .padding(.vertical, VSpacing.xl)
                }
                .background(VColor.background)
                .vActionBar {
                    VButton("Farbanalyse starten") { flow = .colors(opensAnalysis: true) }
                }
            }
        }
        .navigationTitle("Farbprofil")
        .navigationBarTitleDisplayMode(.inline)
        // Room for the explanation below the colours; the way back is in the navigation bar.
        .toolbar(.hidden, for: .tabBar)
        .fullScreenCover(item: $flow) { start in
            OnboardingFlowView(start: start) { flow = nil }
        }
    }
}

#Preview("Light · Frühling") {
    NavigationStack { ColorProfileScreen() }
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(WeatherModel.preview(.loading))
}

#Preview("Dark · leer") {
    NavigationStack { ColorProfileScreen() }
        .environment(ColorProfileModel.preview())
        .environment(WeatherModel.preview(.loading))
        .preferredColorScheme(.dark)
}
