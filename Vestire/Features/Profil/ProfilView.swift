import SwiftUI
import DesignSystem
import VestireServices

/// Profil tab (Flow-21–24). For now only the weather setting (P-03); colour profile and privacy follow.
struct ProfilView: View {
    @Environment(WeatherModel.self) private var weather

    var body: some View {
        NavigationStack {
            List {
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
                    Text("Farbprofil und Datenschutz folgen hier bald.")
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
}

#Preview("Dark") {
    ProfilView()
        .environment(WeatherModel.preview(.off, settings: WeatherSettings(isEnabled: false)))
        .preferredColorScheme(.dark)
}
