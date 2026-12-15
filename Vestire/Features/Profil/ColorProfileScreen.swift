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
                ColorProfileContent(type: profile.type, source: profile.source) { redo }
                    // A repeated analysis starts again with the first colours.
                    .id(profile)
                    .vActionBar {
                        VButton("Meinen Kleiderschrank entdecken") { dismiss() }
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

    /// Both ways to a new profile. The old one stays until the new one is confirmed.
    private var redo: some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            Text("Farbprofil neu bestimmen")
                .vFont(VFont.sectionHeader)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            VListGroup(cornerRadius: VRadius.image) {
                VListRow("Selfie-Analyse", systemImage: "camera") { flow = .colors(opensAnalysis: true) }
                VListRow("Fragebogen", value: "ca. 1 Min.", systemImage: "paintpalette") { flow = .questionnaire }
            }
        }
        .padding(.top, VSpacing.s)
    }
}

#Preview("Light · Frühling") {
    NavigationStack { ColorProfileScreen() }
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.preview())
}

#Preview("Dark · leer") {
    NavigationStack { ColorProfileScreen() }
        .environment(ColorProfileModel.preview())
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.preview())
        .preferredColorScheme(.dark)
}
