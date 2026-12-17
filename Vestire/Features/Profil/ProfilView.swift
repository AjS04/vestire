import SwiftUI
import DesignSystem
import VestireServices

/// Flow-21 · Profil (P-02): what Vestire knows and may use, and the way to change it.
/// No name, photo (R5) or language row (R6).
struct ProfilView: View {
    private enum Route: Hashable { case colorProfile, statistics, weather, calendar, privacy, appearance }

    var onOpenToday: () -> Void = {}

    @Environment(WeatherModel.self) private var weather
    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(CalendarModel.self) private var calendar
    @AppStorage(AppearanceSetting.key) private var appearance = AppearanceSetting.system
    @State private var path: [Route] = []

    var body: some View {
        let permissions = PermissionStatus(weather.permissions, calendar: calendar.permission)

        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.l) {
                    VPageHeader("vestire", subtitle: "Profil", style: .wordmark) {}
                    VStack(alignment: .leading, spacing: VSpacing.s) {
                        Text("Dein Vestire.")
                            .vFont(VFont.screenTitle)
                            .foregroundStyle(VColor.textPrimary)
                            .accessibilityAddTraits(.isHeader)
                        if let place = permissions.location.place {
                            Text(place)
                                .vFont(VFont.subheadline)
                                .foregroundStyle(VColor.textSecondary)
                                .accessibilityLabel("Wetter für \(place)")
                        }
                    }

                    section("Dein Stil") {
                        VListRow("Farbprofil", value: colorProfile.profile?.type.displayName ?? "Noch keins", systemImage: "paintpalette") {
                            path = [.colorProfile]
                        }
                        VListRow("Deine Statistik", value: "Letzte 30 Tage", systemImage: "chart.bar") { path = [.statistics] }
                    }
                    section("Dein Alltag") {
                        VListRow(
                            "Wetter", value: permissions.location.label, systemImage: "cloud.sun",
                            isLoading: weather.displayStatus == .loading, hasError: permissions.location == .denied
                        ) { path = [.weather] }
                        VListRow(
                            "Kalender", value: permissions.calendar.label, systemImage: "calendar",
                            hasError: permissions.calendar == .denied
                        ) { path = [.calendar] }
                    }
                    section("App & Datenschutz") {
                        VListRow("Datenschutz", systemImage: "checkmark.shield") { path = [.privacy] }
                        VListRow("Erscheinungsbild", value: appearance.label, systemImage: "circle.lefthalf.filled") {
                            path = [.appearance]
                        }
                    }
                    #if DEBUG
                    ProfilDebugSection()
                    #endif

                    Text("Vestire · Version \(Self.version)")
                        .vFont(VFont.caption)
                        .foregroundStyle(VColor.textSecondary)
                        .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.bottom, VSpacing.xl)
            }
            .background(VColor.background)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .colorProfile: ColorProfileScreen()
                case .statistics: StatistikView(onShowToday: onOpenToday)
                case .weather: WeatherSettingsView()
                case .calendar: KalenderView { path = [] }
                case .privacy: DatenschutzView()
                case .appearance: ErscheinungsbildView()
                }
            }
        }
    }

    private func section(_ title: String, @ViewBuilder rows: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text(title.uppercased())
                .vFont(VFont.footnote.weight(.semibold))
                .foregroundStyle(VColor.textSecondary)
                // VoiceOver should not spell the capitals.
                .accessibilityLabel(title)
                .accessibilityAddTraits(.isHeader)
            VListGroup(content: rows)
        }
    }

    private static let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "–"
}

#if DEBUG
/// Component gallery and a way back to the onboarding. Not part of Release builds.
private struct ProfilDebugSection: View {
    @AppStorage(AppDefaults.onboardingKey) private var hasCompletedOnboarding = false
    @State private var showsComponents = false

    var body: some View {
        VListGroup {
            VListRow("Komponenten", systemImage: "square.grid.2x2") { showsComponents = true }
            VListRow("Onboarding zeigen (Debug)", systemImage: "arrow.counterclockwise") { hasCompletedOnboarding = false }
        }
        .sheet(isPresented: $showsComponents) { KomponentenView() }
    }
}
#endif

private let previewWeather = WeatherStatus.current(WeatherSnapshot(
    context: .init(temperatureC: 18, isRaining: false), observedAt: .now, stationName: "Görlitz"
))

#Preview("Light") {
    ProfilView()
        .environment(WeatherModel.preview(previewWeather))
        .environment(CalendarModel.preview())
        .environment(ColorProfileModel.preview(.fruehling))
}

#Preview("Dark · nichts verbunden") {
    ProfilView()
        .environment(WeatherModel.preview(.off, settings: WeatherSettings(isEnabled: false)))
        .environment(CalendarModel.preview())
        .environment(ColorProfileModel.preview())
        .preferredColorScheme(.dark)
}
