import SwiftUI
import SwiftData
import DesignSystem
import VestireCore
import VestireServices

/// Heute tab (Figma Flow-07, 07b/07c, 09). Issue H-01: one rule-based outfit per day with an explanation.
/// H-03 (Flow-09): "Anziehen" records the outfit as worn today and shows "Gut angezogen." full screen;
/// Heute then keeps the "Angezogen ✓" state for the rest of the day.
struct HeuteView: View {
    var onOpenWardrobe: () -> Void = {}

    @Query(filter: #Predicate<ClothingItem> { !$0.isArchived })
    private var items: [ClothingItem]

    @Query(sort: \WearLog.date, order: .reverse)
    private var wearLogs: [WearLog]

    /// Index into the ranked suggestions; "Anderes Outfit" moves to the next one.
    @State private var alternativeIndex = 0
    /// Shows "Gut angezogen." right after "Anziehen" (or via "Angezogen ✓").
    @State private var showsWorn = false
    @State private var showsAllReasons = false
    @State private var addStart: AddItemStart?

    @Environment(\.modelContext) private var modelContext

    /// Bright Sky weather (P-03). Shared with Profil, where it can be switched off.
    @Environment(WeatherModel.self) private var weather
    @Environment(\.scenePhase) private var scenePhase
    @Environment(ColorProfileModel.self) private var colorProfile
    /// "Farbprofil erstellen" (Flow-07a).
    @State private var colorFlow: OnboardingStart?

    /// Items worn in the last 3 days are avoided.
    private static let recentDays = 3

    /// What Heute shows; decides the content and the sticky action bar.
    fileprivate enum Mode {
        case worn(WearLog, [ClothingItem], OutfitSuggestion)
        case starter
        case incomplete
        case suggestion(OutfitSuggestion, hasAlternatives: Bool)
    }

    var body: some View {
        let mode = currentMode

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.m) {
                    VPageHeader("vestire", subtitle: Self.dateLabel(.now).uppercased(), style: .wordmark) {
                        moreMenu(mode)
                    }

                    // Erststart (Flow-07b) has neither: the checklist should fit without scrolling.
                    if !mode.isStarter {
                        Text(Greeting.text(for: .now))
                            .vFont(VFont.screenTitle)
                            .foregroundStyle(VColor.textPrimary)
                            .accessibilityAddTraits(.isHeader)

                        if colorProfile.profile == nil { colorProfilePrompt }

                        WeatherCard(status: weather.displayStatus, placeName: weather.placeName)
                    }

                    content(mode)
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.bottom, VSpacing.xl)
                .animation(.easeOut(duration: 0.25), value: modeID(mode))
            }
            .background(VColor.background)
            .toolbar(.hidden, for: .navigationBar)
            .safeAreaInset(edge: .bottom, spacing: 0) { actionBar(mode) }
            .onChange(of: items.count) { alternativeIndex = 0 }
            .fullScreenCover(isPresented: $showsWorn) {
                if case .worn(let log, let worn, let suggestion) = mode {
                    WornView(
                        title: suggestion.title,
                        items: worn,
                        onDone: { showsWorn = false },
                        onUndo: { undo(log) }
                    )
                }
            }
            .sheet(isPresented: $showsAllReasons) {
                if let suggestion = mode.suggestion {
                    AllReasonsSheet(
                        title: suggestion.title,
                        sentence: suggestion.sentence,
                        reasons: OutfitReasons.make(for: suggestion, request: request)
                    )
                }
            }
            .sheet(item: $addStart) { start in
                AddItemFlowView(start: start)
            }
            .fullScreenCover(item: $colorFlow) { start in
                OnboardingFlowView(start: start) { colorFlow = nil }
            }
            // The outfit is computed right away; weather updates it when it arrives.
            .onAppear { weather.refreshIfNeeded() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { weather.refreshIfNeeded() }
            }
        }
    }

    // MARK: - Mode

    private var currentMode: Mode {
        if let log = todaysLog, let worn = wornItems(log), !worn.isEmpty {
            return .worn(log, worn, OutfitEngine.explain(worn.map(\.engineItem), request: request))
        }
        if items.count < OutfitEngine.minimumWardrobeCount {
            return .starter
        }
        let suggestions = OutfitEngine.suggestions(from: items.map(\.engineItem), request: request, limit: 3)
        guard !suggestions.isEmpty else { return .incomplete }
        return .suggestion(suggestions[alternativeIndex % suggestions.count], hasAlternatives: suggestions.count > 1)
    }

    private func modeID(_ mode: Mode) -> String {
        switch mode {
        case .worn(let log, _, _): "worn-\(log.id)"
        case .starter: "starter"
        case .incomplete: "incomplete"
        case .suggestion(let suggestion, _): suggestion.id
        }
    }

    // MARK: - Content

    @ViewBuilder
    private func content(_ mode: Mode) -> some View {
        switch mode {
        case .worn(_, let worn, let suggestion):
            OutfitCard(
                suggestion: suggestion,
                items: worn,
                reasons: OutfitReasons.make(for: suggestion, request: request),
                onShowAllReasons: { showsAllReasons = true }
            )
            .id(suggestion.id)
            .transition(.opacity)
        case .starter:
            StarterView(
                checklist: StarterChecklist(categories: items.map(\.category)),
                done: [
                    colorProfile.profile.map { "Farbprofil: \($0.type.displayName)" },
                    weather.placeName.map { "Wetter: \($0)" },
                ].compactMap { $0 }
            )
            // Below the checklist, so the first three items stay visible without scrolling.
            if colorProfile.profile == nil { colorProfilePrompt }
        case .incomplete:
            VEmptyState(
                systemImage: "tshirt",
                title: "Noch kein komplettes Outfit",
                message: "Füge ein Oberteil und eine Hose oder einen Rock hinzu – oder ein Kleid."
            )
            .frame(maxWidth: .infinity)
        case .suggestion(let suggestion, _):
            OutfitCard(
                suggestion: suggestion,
                items: suggestion.items.compactMap { itemsByID[$0.id] },
                reasons: OutfitReasons.make(for: suggestion, request: request),
                onShowAllReasons: { showsAllReasons = true }
            )
            .id(suggestion.id)
            .transition(.opacity)
        }
    }

    @ViewBuilder
    private func actionBar(_ mode: Mode) -> some View {
        switch mode {
        case .worn(let log, _, _):
            VActionBar {
                VButton("Angezogen ✓", kind: .secondary) { showsWorn = true }
                    .accessibilityLabel("Outfit heute angezogen")
                    .accessibilityHint("Zeigt die Bestätigung mit der Option zum Rückgängigmachen.")
                VButton("Eintrag rückgängig machen", kind: .tertiary) { undo(log) }
                    .accessibilityHint("Entfernt den heutigen Eintrag. Die Tragezähler werden zurückgesetzt.")
            }
        case .starter:
            VActionBar {
                VButton(items.isEmpty ? "Erstes Teil hinzufügen" : "Nächstes Teil hinzufügen") { addStart = .camera }
                VButton("Aus Fotos wählen", kind: .tertiary) { addStart = .library }
            }
        case .incomplete:
            VActionBar {
                VButton("Zum Kleiderschrank", action: onOpenWardrobe)
            }
        case .suggestion(let suggestion, let hasAlternatives):
            VActionBar(.horizontal) {
                if hasAlternatives {
                    VButton("Anderes Outfit", kind: .secondary) { alternativeIndex += 1 }
                }
                VButton("Anziehen") { wear(suggestion) }
                    .accessibilityHint("Speichert dieses Outfit als heute getragen.")
            }
        }
    }

    private func moreMenu(_ mode: Mode) -> some View {
        VIconMenu(.more, accessibilityLabel: "Mehr") {
            if mode.suggestion != nil {
                Button("Warum dieses Outfit?", systemImage: "questionmark.circle") { showsAllReasons = true }
            }
            Button("Zum Kleiderschrank", systemImage: "tshirt", action: onOpenWardrobe)
            #if DEBUG
            Menu("Wetter simulieren", systemImage: "cloud.sun") {
                Button("Echtes Wetter") { weather.debugOverride = nil }
                Button("Kein Wetter") { weather.debugOverride = .unavailable(.offline) }
                Button("5 °C, trocken") { weather.debugOverride = Self.simulated(5, rain: false) }
                Button("9 °C, Regen") { weather.debugOverride = Self.simulated(9, rain: true) }
                Button("17 °C, Regen in 2 Stunden") { weather.debugOverride = Self.simulated(17, rain: false, rainInHours: 2) }
                Button("18 °C, trocken") { weather.debugOverride = Self.simulated(18, rain: false) }
                Button("26 °C, trocken") { weather.debugOverride = Self.simulated(26, rain: false) }
                Button("Offline, letzter Stand") {
                    weather.debugOverride = .stale(Self.snapshot(9, rain: true, hoursAgo: 3), .offline)
                }
                Button("Wetter folgt") { weather.debugOverride = .loading }
            }
            #endif
        }
    }

    private var colorProfilePrompt: some View {
        ColorProfilePrompt { colorFlow = .colors(opensAnalysis: false) }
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
        showsWorn = true
    }

    private func undo(_ log: WearLog) {
        do {
            try WearTracker.undo(log, in: modelContext)
        } catch {
            assertionFailure("Wear log not deleted: \(error)")
            return
        }
        showsWorn = false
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
        OutfitRequest(
            date: .now,
            weather: weather.displayStatus.context,
            palette: colorProfile.profile?.palette ?? [],
            paletteWeight: colorProfile.profile?.paletteWeight ?? OutfitRequest.defaultPaletteWeight,
            recentlyWorn: recentlyWornIDs
        )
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

    #if DEBUG
    private static func snapshot(
        _ temperature: Double, rain: Bool, rainInHours: Double? = nil, hoursAgo: Double = 0
    ) -> WeatherSnapshot {
        WeatherSnapshot(
            context: WeatherContext(
                temperatureC: temperature,
                isRaining: rain,
                rainStartsAt: rainInHours.map { .now.addingTimeInterval($0 * 3600) }
            ),
            observedAt: .now.addingTimeInterval(-hoursAgo * 3600),
            stationName: "Simuliert"
        )
    }

    private static func simulated(_ temperature: Double, rain: Bool, rainInHours: Double? = nil) -> WeatherStatus {
        .current(snapshot(temperature, rain: rain, rainInHours: rainInHours))
    }
    #endif
}

private extension HeuteView.Mode {
    var isStarter: Bool {
        if case .starter = self { return true }
        return false
    }

    var suggestion: OutfitSuggestion? {
        switch self {
        case .worn(_, _, let suggestion), .suggestion(let suggestion, _): suggestion
        case .starter, .incomplete: nil
        }
    }
}

private let previewRain = WeatherStatus.current(WeatherSnapshot(
    context: WeatherContext(temperatureC: 9, isRaining: true), observedAt: .now, stationName: "Goerlitz"
))

#Preview("Light · Outfit") {
    HeuteView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(previewRain))
        .environment(ColorProfileModel.preview())
}

#Preview("Dark · Outfit") {
    HeuteView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(previewRain))
        .environment(ColorProfileModel.preview(.fruehling))
        .preferredColorScheme(.dark)
}

#Preview("Light · Angezogen") {
    HeuteView()
        .modelContainer(PreviewData.container(wornToday: true))
        .environment(WeatherModel.preview(previewRain))
        .environment(ColorProfileModel.preview(.fruehling))
}

#Preview("Dark · Angezogen") {
    HeuteView()
        .modelContainer(PreviewData.container(wornToday: true))
        .environment(WeatherModel.preview(previewRain))
        .environment(ColorProfileModel.preview(.fruehling))
        .preferredColorScheme(.dark)
}

#Preview("Light · Erststart") {
    HeuteView()
        .modelContainer(PreviewData.container(withSamples: false))
        .environment(WeatherModel.preview(previewRain))
        .environment(ColorProfileModel.preview())
}

#Preview("Dark · Erststart") {
    HeuteView()
        .modelContainer(PreviewData.container(withSamples: false))
        .environment(WeatherModel.preview(.unavailable(.locationDenied)))
        .environment(ColorProfileModel.preview())
        .preferredColorScheme(.dark)
}
