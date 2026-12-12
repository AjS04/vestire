import SwiftUI
import DesignSystem
import VestireServices

/// Profil tab (Flow-21–24). For now the colour profile (A-06) and the weather setting (P-03); privacy follows.
struct ProfilView: View {
    @Environment(WeatherModel.self) private var weather
    @Environment(ColorProfileModel.self) private var colorProfile
    #if DEBUG
    @AppStorage(RootView.hasCompletedOnboardingKey) private var hasCompletedOnboarding = false
    #endif

    var body: some View {
        NavigationStack {
            List {
                Section("Dein Stil") {
                    NavigationLink {
                        ColorProfileScreen()
                    } label: {
                        LabeledContent {
                            Text(colorProfile.profile?.type.displayName ?? "Noch keins")
                        } label: {
                            Label("Farbprofil", systemImage: "paintpalette")
                        }
                    }
                }
                .listRowBackground(VColor.card)

                Section {
                    NavigationLink {
                        WeatherSettingsView()
                    } label: {
                        LabeledContent {
                            Text(weather.settings.summary)
                        } label: {
                            Label("Wetter", systemImage: "cloud.sun")
                        }
                    }
                } header: {
                    Text("Vorschläge")
                } footer: {
                    Text("Der Datenschutz-Bereich folgt hier bald.")
                }
                .listRowBackground(VColor.card)

                #if DEBUG
                Section("Entwicklung") {
                    NavigationLink {
                        ComponentGallery()
                            .navigationTitle("Komponenten")
                            .navigationBarTitleDisplayMode(.inline)
                    } label: {
                        Label("Komponenten", systemImage: "square.grid.2x2")
                    }
                    Button("Onboarding erneut zeigen", systemImage: "arrow.counterclockwise") {
                        hasCompletedOnboarding = false
                    }
                    Button("Farbprofil und Einwilligung löschen", systemImage: "trash") { colorProfile.deleteAll() }
                }
                .listRowBackground(VColor.card)
                #endif
            }
            .scrollContentBackground(.hidden)
            .background(VColor.background)
            .tint(VColor.actionPrimary)
            .navigationTitle("Profil")
        }
    }
}

#Preview("Light") {
    ProfilView()
        .environment(WeatherModel.preview(.loading))
        .environment(ColorProfileModel.preview(.fruehling))
}

#Preview("Dark") {
    ProfilView()
        .environment(WeatherModel.preview(.off, settings: WeatherSettings(isEnabled: false)))
        .environment(ColorProfileModel.preview())
        .preferredColorScheme(.dark)
}
