import SwiftUI
import SwiftData
import DesignSystem
import VestireCore
import VestireServices

/// Heute tab (Figma Flow-07). Issue H-01: one rule-based outfit per day with an explanation.
struct HeuteView: View {
    var onOpenWardrobe: () -> Void = {}

    @Query(filter: #Predicate<ClothingItem> { !$0.isArchived })
    private var items: [ClothingItem]

    @Query(sort: \WearLog.date, order: .reverse)
    private var wearLogs: [WearLog]

    /// Index into the ranked suggestions; "Anderes Outfit" moves to the next one.
    @State private var alternativeIndex = 0

    /// Bright Sky weather (P-03). Shared with Profil, where it can be switched off.
    @Environment(WeatherModel.self) private var weather
    @Environment(\.scenePhase) private var scenePhase

    /// Items worn in the last 3 days are avoided.
    private static let recentDays = 3

    var body: some View {
        let suggestions = OutfitEngine.suggestions(
            from: items.map(\.engineItem),
            request: request,
            limit: 3
        )

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.m) {
                    Text(Self.dateLabel(.now))
                        .font(VFont.callout)
                        .foregroundStyle(VColor.textSecondary)

                    WeatherCard(status: weather.displayStatus)

                    content(suggestions)
                }
                .padding(VSpacing.m)
                .animation(.easeOut(duration: 0.25), value: suggestions.map(\.id))
            }
            .background(VColor.background)
            .navigationTitle("Heute")
            .toolbar { debugToolbar }
            .onChange(of: items.count) { alternativeIndex = 0 }
            // The outfit is computed right away; weather updates it when it arrives.
            .onAppear { weather.refreshIfNeeded() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { weather.refreshIfNeeded() }
            }
        }
    }

    @ViewBuilder
    private func content(_ suggestions: [OutfitSuggestion]) -> some View {
        if items.count < OutfitEngine.minimumWardrobeCount {
            VEmptyState(
                systemImage: "hanger",
                title: "Noch zu wenig im Schrank",
                message: "Ab \(OutfitEngine.minimumWardrobeCount) Teilen schlägt Vestire dir jeden Morgen ein Outfit vor. Du hast \(items.count)."
            ) {
                VButton("Zum Kleiderschrank", action: onOpenWardrobe)
            }
            .frame(maxWidth: .infinity)
        } else if suggestions.isEmpty {
            VEmptyState(
                systemImage: "tshirt",
                title: "Noch kein komplettes Outfit",
                message: "Füge ein Oberteil und eine Hose oder einen Rock hinzu – oder ein Kleid."
            ) {
                VButton("Zum Kleiderschrank", action: onOpenWardrobe)
            }
            .frame(maxWidth: .infinity)
        } else {
            let suggestion = suggestions[alternativeIndex % suggestions.count]
            OutfitCard(suggestion: suggestion, itemsByID: itemsByID)
                .id(suggestion.id)
                .transition(.opacity)

            if suggestions.count > 1 {
                VButton("Anderes Outfit", kind: .secondary) {
                    alternativeIndex += 1
                }
            }
        }
    }

    // MARK: - Inputs

    private var request: OutfitRequest {
        OutfitRequest(date: .now, weather: weather.displayStatus.context, recentlyWorn: recentlyWornIDs)
    }

    private var recentlyWornIDs: Set<UUID> {
        let cutoff = Calendar.current.date(byAdding: .day, value: -Self.recentDays, to: .now) ?? .now
        let recentItems = wearLogs
            .filter { $0.date >= cutoff }
            .flatMap { $0.outfit?.items ?? [] }
        return Set(recentItems.map(\.id))
    }

    private var itemsByID: [UUID: ClothingItem] {
        Dictionary(items.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    }

    static func dateLabel(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(Locale(identifier: "de_DE")))
    }

    // MARK: - Debug

    @ToolbarContentBuilder
    private var debugToolbar: some ToolbarContent {
        #if DEBUG
        ToolbarItem(placement: .topBarTrailing) {
            Menu("Wetter simulieren", systemImage: "cloud.sun") {
                Button("Echtes Wetter") { weather.debugOverride = nil }
                Button("Kein Wetter") { weather.debugOverride = .unavailable(.offline) }
                Button("5 °C, trocken") { weather.debugOverride = Self.simulated(5, rain: false) }
                Button("9 °C, Regen") { weather.debugOverride = Self.simulated(9, rain: true) }
                Button("18 °C, trocken") { weather.debugOverride = Self.simulated(18, rain: false) }
                Button("26 °C, trocken") { weather.debugOverride = Self.simulated(26, rain: false) }
                Button("Offline, letzter Stand") {
                    weather.debugOverride = .stale(Self.snapshot(9, rain: true, hoursAgo: 3), .offline)
                }
                Button("Wetter folgt") { weather.debugOverride = .loading }
            }
        }
        #else
        ToolbarItem(placement: .topBarTrailing) { EmptyView() }
        #endif
    }

    #if DEBUG
    private static func snapshot(_ temperature: Double, rain: Bool, hoursAgo: Double = 0) -> WeatherSnapshot {
        WeatherSnapshot(
            context: WeatherContext(temperatureC: temperature, isRaining: rain),
            observedAt: .now.addingTimeInterval(-hoursAgo * 3600),
            stationName: "Simuliert"
        )
    }

    private static func simulated(_ temperature: Double, rain: Bool) -> WeatherStatus {
        .current(snapshot(temperature, rain: rain))
    }
    #endif
}

private let previewRain = WeatherStatus.current(WeatherSnapshot(
    context: WeatherContext(temperatureC: 9, isRaining: true), observedAt: .now, stationName: "Goerlitz"
))

#Preview("Light · Outfit") {
    HeuteView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(previewRain))
}

#Preview("Dark · Outfit") {
    HeuteView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(previewRain))
        .preferredColorScheme(.dark)
}

#Preview("Light · zu wenig Teile") {
    HeuteView()
        .modelContainer(PreviewData.container(withSamples: false))
        .environment(WeatherModel.preview(.loading))
}

#Preview("Dark · zu wenig Teile") {
    HeuteView()
        .modelContainer(PreviewData.container(withSamples: false))
        .environment(WeatherModel.preview(.unavailable(.locationDenied)))
        .preferredColorScheme(.dark)
}
