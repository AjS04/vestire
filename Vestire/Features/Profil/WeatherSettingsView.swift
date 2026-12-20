import SwiftUI
import DesignSystem
import VestireServices

/// Profil → Wetter (P-03): switch weather off, or choose a place instead of the location.
struct WeatherSettingsView: View {
    @Environment(WeatherModel.self) private var weather

    private enum Mode: Hashable { case approximate, manual }

    @State private var mode: Mode = .approximate
    @State private var query = ""
    @State private var results: [ManualPlace] = []
    @State private var isSearching = false
    /// Message under the search field: input too short, nothing found, or the search failed.
    @State private var searchMessage: String?

    var body: some View {
        Form {
            Section {
                Toggle("Wetter berücksichtigen", isOn: Binding(
                    get: { weather.settings.isEnabled },
                    set: { weather.setEnabled($0) }
                ))
            } footer: {
                Text("Vestire fragt das Wetter beim Deutschen Wetterdienst (über Bright Sky) ab. An den Wetterdienst geht nur ein auf etwa 10 km gerundeter Ort – sonst nichts.")
                    .foregroundStyle(VColor.textSecondary)
            }
            .listRowBackground(VColor.card)

            if weather.settings.isEnabled {
                Section {
                    Picker("Ort", selection: $mode) {
                        Text("Ungefährer Standort").tag(Mode.approximate)
                        Text("Ort selbst wählen").tag(Mode.manual)
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    // The system grey is too light on this background.
                    Text("Ort").foregroundStyle(VColor.textPrimary)
                }
                .listRowBackground(VColor.card)

                if mode == .manual {
                    manualSection
                }
            }
        }
        .scrollContentBackground(.hidden)
        // The page margin instead of the system's 16 pt, like every other screen (#115).
        .contentMargins(.horizontal, VSpacing.page, for: .scrollContent)
        .background(VColor.background)
        .tint(VColor.actionPrimary)
        .vBarTitle("Wetter")
        .onAppear { mode = Self.mode(for: weather.settings) }
        .onChange(of: mode) { _, newMode in
            if newMode == .approximate { weather.setLocation(.approximate) }
        }
    }

    @ViewBuilder
    private var manualSection: some View {
        Section {
            if case .manual(let place) = weather.settings.location {
                LabeledContent("Aktueller Ort") { Text(place.name).foregroundStyle(VColor.textSecondary) }
            }
            TextField("Stadt suchen", text: $query, prompt: Text("Stadt suchen, z. B. Görlitz").foregroundStyle(VColor.textSecondary))
                .textContentType(.addressCity)
                .submitLabel(.search)
                .onSubmit { Task { await search() } }

            if isSearching {
                ProgressView()
            } else if let searchMessage {
                Label(searchMessage, systemImage: "exclamationmark.circle")
                    .vFont(VFont.footnote)
                    .foregroundStyle(VColor.textPrimary)
            }

            ForEach(results, id: \.self) { place in
                Button {
                    weather.setLocation(.manual(place))
                    results = []
                    query = ""
                } label: {
                    Text(place.name)
                        .foregroundStyle(VColor.textPrimary)
                }
            }
        } footer: {
            Text("Ohne Standortfreigabe: Vestire nutzt dann nur diesen Ort. Dein Suchbegriff geht an Apple, um die Stadt zu finden.")
                .foregroundStyle(VColor.textSecondary)
        }
        .listRowBackground(VColor.card)
    }

    private func search() async {
        results = []
        if let error = PlaceQuery.validationError(query) {
            searchMessage = error
            return
        }
        isSearching = true
        searchMessage = nil
        defer { isSearching = false }
        do {
            let found = try await PlaceSearch.places(matching: query)
            results = Array(found.prefix(5))
            searchMessage = PlaceQuery.message(for: found.isEmpty ? .nothingFound : .found)
        } catch {
            searchMessage = PlaceQuery.message(for: .failed)
        }
    }

    private static func mode(for settings: WeatherSettings) -> Mode {
        if case .manual = settings.location { return .manual }
        return .approximate
    }
}

extension WeatherSettings {
    /// Short status for the Profil row, e.g. "An · Görlitz".
    var summary: String {
        guard isEnabled else { return "Aus" }
        switch location {
        case .approximate: return "An · Ungefährer Standort"
        case .manual(let place): return "An · \(place.name)"
        }
    }
}

private let previewPlace = ManualPlace(name: "Görlitz", coordinate: Coordinate(latitude: 51.15, longitude: 14.99))

#Preview("Light") {
    NavigationStack { WeatherSettingsView() }
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.preview())
}

#Preview("Dark · manueller Ort") {
    NavigationStack { WeatherSettingsView() }
        .environment(WeatherModel.preview(.loading, settings: WeatherSettings(location: .manual(previewPlace))))
        .environment(CalendarModel.preview())
        .preferredColorScheme(.dark)
}
