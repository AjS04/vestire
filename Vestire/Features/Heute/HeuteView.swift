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

    @Query(filter: ClothingItem.activeFilter)
    private var items: [ClothingItem]

    @Query(sort: \WearLog.date, order: .reverse)
    private var wearLogs: [WearLog]

    @State private var path: [DetailRoute] = []
    /// Offers "Rückgängig" after archiving an item from its detail page.
    @State private var justArchived: ClothingItem?
    /// Shows "Gut angezogen." right after "Anziehen" (or via "Angezogen ✓").
    @State private var showsWorn = false
    /// Haptic feedback for wearing, archiving and "Rückgängig" (#116).
    @State private var haptic: VHapticEvent?
    @State private var wearFailure: WearFailure?
    @State private var showsWhy = false
    @State private var addStart: AddItemStart?

    @Environment(\.modelContext) private var modelContext

    /// Bright Sky weather (P-03). Shared with Profil, where it can be switched off.
    @Environment(WeatherModel.self) private var weather
    @Environment(\.scenePhase) private var scenePhase
    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(CalendarModel.self) private var calendar
    /// The outfit chosen under "Andere Outfits" (H-02).
    @Environment(TodayModel.self) private var today
    /// "Farbprofil erstellen" (Flow-07a).
    @State private var colorFlow: OnboardingStart?

    /// What Heute shows; decides the content and the sticky action bar.
    fileprivate enum Mode {
        case worn(WearLog, [ClothingItem], OutfitSuggestion)
        case starter
        case incomplete
        case suggestion(OutfitSuggestion)
    }

    var body: some View {
        // Read here, so Heute updates when the day changes, whatever it shows.
        let _ = today.now
        let mode = currentMode

        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.m) {
                    VPageHeader("vestire", subtitle: Self.dateLabel(.now).uppercased(), style: .wordmark) {
                        moreMenu(mode)
                    }

                    // Erststart (Flow-07b) has neither greeting nor weather, so the checklist stays near the top.
                    if !mode.isStarter {
                        Text(Greeting.text(for: .now))
                            .vFont(VFont.screenTitle)
                            .foregroundStyle(VColor.textPrimary)
                            .accessibilityAddTraits(.isHeader)
                    }

                    // First card in every state (H-04), also with fewer than three items.
                    if colorProfile.profile == nil {
                        ColorProfilePrompt(
                            namesAppointments: calendar.permission.readsEvents,
                            knowsWeather: weather.displayStatus.context != nil
                        ) {
                            colorFlow = .colors(opensAnalysis: false)
                        }
                    }

                    if !mode.isStarter {
                        WeatherCard(
                            status: weather.displayStatus, placeName: weather.placeName, events: calendar.upcoming(),
                            isOutdated: weather.isOutdated,
                            onRetry: { Task { await weather.refresh() } }
                        )
                    }

                    content(mode)
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.bottom, VSpacing.xl)
                .vAnimation(.easeOut(duration: 0.25), value: modeID(mode))
            }
            // Pull-to-refresh: weather and today's events (Beleg D3, docs/beleg/datenaktualisierung.md).
            .refreshable {
                calendar.refresh()
                await weather.refresh()
            }
            .background(VColor.background)
            .vHidesNavigationBar()
            .safeAreaInset(edge: .bottom, spacing: 0) { actionBar(mode) }
            .safeAreaInset(edge: .bottom, spacing: 0) { ArchivedToast(item: $justArchived) }
            .vHaptic(haptic)
            .detailDestinations(onArchive: archive, onShowToday: { path = [] })
            .wearFailureAlert($wearFailure)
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
            .sheet(isPresented: $showsWhy) {
                if let suggestion = mode.suggestion { whySheet(suggestion) }
            }
            .sheet(item: $addStart) { start in
                AddItemFlowView(start: start)
            }
            .fullScreenCover(item: $colorFlow) { start in
                OnboardingFlowView(start: start) { colorFlow = nil }
            }
            // The outfit is computed right away; weather updates it when it arrives.
            .onAppear {
                weather.refreshIfNeeded()
                calendar.refresh()
            }
            .onChange(of: scenePhase) { _, phase in
                guard phase == .active else { return }
                today.refreshDay()
                calendar.refresh()
            }
            // The first suggestion with today's weather stays for the day (#129).
            .onChange(of: suggestionToKeep, initial: true) { _, itemIDs in
                if let itemIDs { today.keep(itemIDs) }
            }
            // Yesterday's outfit, worn, chosen or suggested, ends at midnight, also while the app is open.
            .onReceive(
                NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)
            ) { _ in today.refreshDay() }
        }
    }

    // MARK: - Mode

    private var currentMode: Mode {
        if let log = wearLogs.todaysOutfit {
            let worn = log.sortedItems
            if !worn.isEmpty {
                return .worn(log, worn, OutfitEngine.explain(worn.map(\.engineItem), request: request))
            }
        }
        if items.count < OutfitEngine.minimumWardrobeCount {
            return .starter
        }
        let wardrobe = items.map(\.engineItem)
        if let chosen = today.chosenItems(in: wardrobe) {
            return .suggestion(OutfitEngine.explain(chosen, request: request))
        }
        let suggestion = today.keptSuggestion(in: wardrobe, request: request)
            ?? OutfitEngine.suggest(from: wardrobe, request: request)
        return suggestion.map(Mode.suggestion) ?? .incomplete
    }

    /// The suggestion to keep from now on: only while none is kept, and not before the weather has answered.
    private var suggestionToKeep: [UUID]? {
        guard weather.isAnswered else { return nil }
        let wardrobe = items.map(\.engineItem)
        guard today.keptSuggestion(in: wardrobe, request: request) == nil else { return nil }
        return OutfitEngine.suggest(from: wardrobe, request: request)?.items.map(\.id)
    }

    private func modeID(_ mode: Mode) -> String {
        switch mode {
        case .worn(let log, _, _): "worn-\(log.id)"
        case .starter: "starter"
        case .incomplete: "incomplete"
        case .suggestion(let suggestion): suggestion.id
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
                onShowAllReasons: { showsWhy = true },
                onOpen: { path = [.outfit(suggestion.items.map(\.id))] }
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
        case .incomplete:
            VEmptyState(
                systemImage: "tshirt",
                title: "Noch kein komplettes Outfit",
                message: "Füge ein Oberteil und eine Hose oder einen Rock hinzu – oder ein Kleid."
            )
            .frame(maxWidth: .infinity)
        case .suggestion(let suggestion):
            OutfitCard(
                suggestion: suggestion,
                items: suggestion.items.compactMap { itemsByID[$0.id] },
                reasons: OutfitReasons.make(for: suggestion, request: request),
                onShowAllReasons: { showsWhy = true },
                onOpen: { path = [.outfit(suggestion.items.map(\.id))] }
            )
            // One card for every suggestion: it crossfades its content instead of being replaced (#116).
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
        case .suggestion(let suggestion):
            VActionBar(.horizontal) {
                VButton("Anderes Outfit", kind: .secondary) {
                    path = [.otherOutfits(suggestion.items.map(\.id))]
                }
                VButton("Anziehen") { wear(suggestion) }
                    .accessibilityHint("Speichert dieses Outfit als heute getragen.")
            }
        }
    }

    private func moreMenu(_ mode: Mode) -> some View {
        VIconMenu(.more, accessibilityLabel: "Mehr") {
            if mode.suggestion != nil {
                Button("Warum dieses Outfit?", systemImage: "questionmark.circle") { showsWhy = true }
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

    private func whySheet(_ suggestion: OutfitSuggestion) -> some View {
        let itemIDs = Set(suggestion.items.map(\.id))
        let unworn = WearTracker.longestUnworn(
            of: suggestion.items, in: wearLogs.map(\.record), before: request.date, calendar: request.calendar
        )
        return WhyOutfitSheet(
            title: suggestion.title,
            itemCount: suggestion.items.count,
            reasons: OutfitReasons.why(
                for: suggestion.items, request: request, colorType: colorProfile.profile?.type, unworn: unworn
            ),
            answer: today.answer(for: itemIDs),
            onAnswer: { today.save($0, for: itemIDs) }
        )
    }

    // MARK: - Actions

    private func wear(_ suggestion: OutfitSuggestion) {
        showsWorn = modelContext.wearToday(
            suggestion.items.compactMap { itemsByID[$0.id] }, reasons: suggestion.reasons
        )
        if showsWorn { haptic = VHapticEvent(.worn) } else { wearFailure = .wear }
    }

    private func undo(_ log: WearLog) {
        if modelContext.undoWear(log) {
            showsWorn = false
            haptic = VHapticEvent(.undone)
        } else { wearFailure = .undo }
    }

    private func archive(_ item: ClothingItem) {
        guard modelContext.archive(item) else { return }
        haptic = VHapticEvent(.archived)
        path = []
        withVAnimation { justArchived = item }
    }

    // MARK: - Inputs

    private var request: OutfitRequest {
        .today(weather: weather, colorProfile: colorProfile, calendar: calendar, wearLogs: wearLogs)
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
        case .worn(_, _, let suggestion), .suggestion(let suggestion): suggestion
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
        .environment(CalendarModel.previewConnected())
        .environment(ColorProfileModel.preview())
        .environment(TodayModel.preview())
}

#Preview("Dark · Outfit") {
    HeuteView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(previewRain))
        .environment(CalendarModel.previewConnected())
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
        .preferredColorScheme(.dark)
}

#Preview("Light · Angezogen") {
    HeuteView()
        .modelContainer(PreviewData.container(wornToday: true))
        .environment(WeatherModel.preview(previewRain))
        .environment(CalendarModel.previewConnected())
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
}

#Preview("Dark · Angezogen") {
    HeuteView()
        .modelContainer(PreviewData.container(wornToday: true))
        .environment(WeatherModel.preview(previewRain))
        .environment(CalendarModel.previewConnected())
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
        .preferredColorScheme(.dark)
}

#Preview("Light · Erststart") {
    HeuteView()
        .modelContainer(PreviewData.container(withSamples: false))
        .environment(WeatherModel.preview(previewRain))
        .environment(CalendarModel.previewConnected())
        .environment(ColorProfileModel.preview())
        .environment(TodayModel.preview())
}

#Preview("Dark · Erststart") {
    HeuteView()
        .modelContainer(PreviewData.container(withSamples: false))
        .environment(WeatherModel.preview(.unavailable(.locationDenied)))
        .environment(CalendarModel.previewConnected())
        .environment(ColorProfileModel.preview())
        .environment(TodayModel.preview())
        .preferredColorScheme(.dark)
}
