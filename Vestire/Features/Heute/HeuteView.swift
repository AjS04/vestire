import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Heute tab (Figma Flow-07). Issue H-01: one rule-based outfit per day with an explanation.
struct HeuteView: View {
    var onOpenWardrobe: () -> Void = {}

    @Query(filter: #Predicate<ClothingItem> { !$0.isArchived })
    private var items: [ClothingItem]

    @Query(sort: \WearLog.date, order: .reverse)
    private var wearLogs: [WearLog]

    /// Index into the ranked suggestions; "Anderes Outfit" moves to the next one.
    @State private var alternativeIndex = 0

    /// Until the weather service (P-03) exists, weather is unknown — or simulated in DEBUG builds.
    @State private var weather: WeatherContext?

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

                    WeatherCard(weather: weather)

                    content(suggestions)
                }
                .padding(VSpacing.m)
                .animation(.easeOut(duration: 0.25), value: suggestions.map(\.id))
            }
            .background(VColor.background)
            .navigationTitle("Heute")
            .toolbar { debugToolbar }
            .onChange(of: items.count) { alternativeIndex = 0 }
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
        OutfitRequest(date: .now, weather: weather, recentlyWorn: recentlyWornIDs)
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
                Button("Kein Wetter") { weather = nil }
                Button("5 °C, trocken") { weather = WeatherContext(temperatureC: 5, isRaining: false) }
                Button("9 °C, Regen") { weather = WeatherContext(temperatureC: 9, isRaining: true) }
                Button("18 °C, trocken") { weather = WeatherContext(temperatureC: 18, isRaining: false) }
                Button("26 °C, trocken") { weather = WeatherContext(temperatureC: 26, isRaining: false) }
            }
        }
        #else
        ToolbarItem(placement: .topBarTrailing) { EmptyView() }
        #endif
    }
}

#Preview("Light · Outfit") {
    HeuteView()
        .modelContainer(PreviewData.container())
}

#Preview("Dark · Outfit") {
    HeuteView()
        .modelContainer(PreviewData.container())
        .preferredColorScheme(.dark)
}

#Preview("Light · zu wenig Teile") {
    HeuteView()
        .modelContainer(PreviewData.container(withSamples: false))
}

#Preview("Dark · zu wenig Teile") {
    HeuteView()
        .modelContainer(PreviewData.container(withSamples: false))
        .preferredColorScheme(.dark)
}
