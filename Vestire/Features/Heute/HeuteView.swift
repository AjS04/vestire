import SwiftUI
import SwiftData
import DesignSystem
import VestireCore
import VestireServices

/// Heute tab (Figma Flow-07). Issue H-01: one rule-based outfit per day with an explanation.
/// H-03 (Flow-09): "Anziehen" records the outfit as worn today; Heute then shows it as "Angezogen".
struct HeuteView: View {
    var onOpenWardrobe: () -> Void = {}

    @Query(filter: #Predicate<ClothingItem> { !$0.isArchived })
    private var items: [ClothingItem]

    @Query(sort: \WearLog.date, order: .reverse)
    private var wearLogs: [WearLog]

    /// Index into the ranked suggestions; "Anderes Outfit" moves to the next one.
    @State private var alternativeIndex = 0
    /// Shows "Gut angezogen." right after "Anziehen" (not after a relaunch).
    @State private var showsConfirmation = false

    @Environment(\.modelContext) private var modelContext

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
                        .vFont(VFont.callout)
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
            .onDisappear { showsConfirmation = false }
            .sheet(isPresented: $showsConfirmation) {
                WornConfirmationSheet(
                    onUndo: { if let log = todaysLog { undo(log) } },
                    onDone: { showsConfirmation = false }
                )
            }
            // The outfit is computed right away; weather updates it when it arrives.
            .onAppear { weather.refreshIfNeeded() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { weather.refreshIfNeeded() }
            }
        }
    }

    @ViewBuilder
    private func content(_ suggestions: [OutfitSuggestion]) -> some View {
        if let log = todaysLog, let worn = wornItems(log), !worn.isEmpty {
            wornContent(log: log, items: worn)
        } else if items.count < OutfitEngine.minimumWardrobeCount {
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

            VButton("Anziehen") { wear(suggestion) }
                .accessibilityHint("Speichert dieses Outfit als heute getragen.")

            if suggestions.count > 1 {
                VButton("Anderes Outfit", kind: .secondary) {
                    alternativeIndex += 1
                }
            }
        }
    }

    /// Today's outfit after "Anziehen": stays put for the rest of the day, undo stays reachable.
    @ViewBuilder
    private func wornContent(log: WearLog, items worn: [ClothingItem]) -> some View {
        let suggestion = OutfitEngine.explain(worn.map(\.engineItem), request: request)
        OutfitCard(
            suggestion: suggestion,
            title: "Heute angezogen",
            itemsByID: Dictionary(worn.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        )
        .id(suggestion.id)
        .transition(.opacity)

        VButton("Angezogen ✓", kind: .secondary) {
            showsConfirmation = true
        }
        .accessibilityLabel("Outfit heute angezogen")

        .accessibilityHint("Zeigt die Bestätigung mit der Option zum Rückgängigmachen.")

        VButton("Eintrag rückgängig machen", kind: .tertiary) { undo(log) }
            .accessibilityHint("Entfernt den heutigen Eintrag. Die Tragezähler werden zurückgesetzt.")
    }

    // MARK: - Wear tracking (H-03)

    private func wear(_ suggestion: OutfitSuggestion) {
        let chosen = suggestion.items.compactMap { itemsByID[$0.id] }
        guard !chosen.isEmpty else { return }
        do {
            try WearTracker.wear(chosen, reasons: suggestion.reasons, in: modelContext)
        } catch {
            assertionFailure("Wear log not saved: \(error)")
            return
        }
        showsConfirmation = true
        AccessibilityNotification.Announcement("Gut angezogen.").post()
    }

    private func undo(_ log: WearLog) {
        do {
            try WearTracker.undo(log, in: modelContext)
        } catch {
            assertionFailure("Wear log not deleted: \(error)")
            return
        }
        showsConfirmation = false
        AccessibilityNotification.Announcement("Eintrag entfernt.").post()
    }

    /// The latest log of today, if any.
    private var todaysLog: WearLog? {
        guard let record = WearTracker.latestRecord(on: .now, in: wearLogs.map(\.record), calendar: .current) else {
            return nil
        }
        return wearLogs.first { $0.id == record.id }
    }

    /// The worn outfit's items in a stable order (SwiftData doesn't keep relationship order).
    private func wornItems(_ log: WearLog) -> [ClothingItem]? {
        let order = Dictionary(uniqueKeysWithValues: ClothingCategory.allCases.enumerated().map { ($1, $0) })
        return log.outfit?.items.sorted {
            (order[$0.category] ?? 0, $0.name) < (order[$1.category] ?? 0, $1.name)
        }
    }

    // MARK: - Inputs

    private var request: OutfitRequest {
        OutfitRequest(date: .now, weather: weather.displayStatus.context, recentlyWorn: recentlyWornIDs)
    }

    /// Today's own log is left out, so wearing (or undoing) never changes today's suggestion.
    private var recentlyWornIDs: Set<UUID> {
        WearTracker.recentlyWorn(before: .now, days: Self.recentDays, in: wearLogs.map(\.record), calendar: .current)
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

#Preview("Light · Angezogen") {
    HeuteView()
        .modelContainer(PreviewData.container(wornToday: true))
        .environment(WeatherModel.preview(previewRain))
}

#Preview("Dark · Angezogen") {
    HeuteView()
        .modelContainer(PreviewData.container(wornToday: true))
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
