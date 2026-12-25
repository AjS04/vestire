import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// Heute tab (Figma Flow-07, 07b/07c, 09). Issue H-01: one rule-based outfit per day with an explanation.
/// H-03 (Flow-09): "Anziehen" records the outfit as worn today and shows "Gut angezogen." full screen;
/// Heute then keeps the "Angezogen ✓" state for the rest of the day.
struct HeuteView: View {
    private let onOpenWardrobe: () -> Void

    @State private var model: HeuteModel
    @State private var showsWhy = false
    @State private var addStart: AddItemStart?
    /// "Farbprofil erstellen" (Flow-07a).
    @State private var colorFlow: OnboardingStart?
    @Environment(\.scenePhase) private var scenePhase

    init(dependencies: Dependencies, onOpenWardrobe: @escaping () -> Void = {}) {
        _model = State(initialValue: HeuteModel(dependencies))
        self.onOpenWardrobe = onOpenWardrobe
    }

    var body: some View {
        let mode = model.mode
        let weather = model.weather

        NavigationStack(path: $model.path) {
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
                    if model.profile == nil {
                        ColorProfilePrompt(
                            namesAppointments: model.calendar.permission.readsEvents,
                            knowsWeather: weather.displayStatus.context != nil
                        ) {
                            colorFlow = .colors(opensAnalysis: false)
                        }
                    }

                    if !mode.isStarter {
                        WeatherCard(
                            status: weather.displayStatus, placeName: weather.placeName, events: model.calendar.upcoming(),
                            isOutdated: weather.isOutdated,
                            onRetry: { Task { await weather.refresh() } }
                        )
                    }

                    content(mode)
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.bottom, VSpacing.xl)
                .vAnimation(.easeOut(duration: 0.25), value: mode.id)
            }
            .refreshable { await model.refresh() }
            .background(VColor.background)
            .vHidesNavigationBar()
            .safeAreaInset(edge: .bottom, spacing: 0) { actionBar(mode) }
            .safeAreaInset(edge: .bottom, spacing: 0) { ArchivedToast(justArchived: model.justArchived, onUndo: model.undoArchive) }
            .vHaptic(model.haptic)
            .detailDestinations(model.dependencies, onArchive: model.archive, onShowToday: model.showToday)
            .wearFailureAlert($model.wearFailure)
            .fullScreenCover(isPresented: $model.showsWorn) {
                if case .worn(let log, let worn, let suggestion) = mode {
                    WornView(
                        title: suggestion.title,
                        items: worn,
                        onDone: { model.showsWorn = false },
                        onUndo: { model.undo(log) }
                    )
                }
            }
            .sheet(isPresented: $showsWhy) {
                if let suggestion = mode.suggestion { whySheet(suggestion) }
            }
            .sheet(item: $addStart) { start in
                AddItemFlowView(wardrobe: model.dependencies.wardrobe, start: start)
            }
            .fullScreenCover(item: $colorFlow) { start in
                OnboardingFlowView(start: start) { colorFlow = nil }
            }
            // The outfit is computed right away; weather updates it when it arrives.
            .onAppear { model.appeared() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { model.becameActive() }
            }
            .onChange(of: model.suggestionToKeep, initial: true) { _, itemIDs in
                if let itemIDs { model.keep(itemIDs) }
            }
            .onChange(of: model.accessoryToKeep(in: mode), initial: true) { _, id in
                if let id { model.keepAccessory(id) }
            }
            .onReceive(
                NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)
            ) { _ in model.dayChanged() }
        }
    }

    // MARK: - Content

    @ViewBuilder
    private func content(_ mode: HeuteModel.Mode) -> some View {
        switch mode {
        case .worn(_, let worn, let suggestion):
            OutfitCard(
                suggestion: suggestion,
                items: worn,
                reasons: model.reasons(for: suggestion),
                onShowAllReasons: { showsWhy = true },
                onOpen: { model.openOutfit(suggestion) }
            )
            .id(suggestion.id)
            .transition(.opacity)
        case .starter:
            StarterView(
                checklist: model.checklist,
                done: [
                    model.profile.map { "Farbprofil: \($0.type.displayName)" },
                    model.weather.placeName.map { "Wetter: \($0)" },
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
                items: model.clothing(of: suggestion),
                reasons: model.reasons(for: suggestion),
                onShowAllReasons: { showsWhy = true },
                onOpen: { model.openOutfit(suggestion) }
            )
            // One card for every suggestion: it crossfades its content instead of being replaced (#116).
            .transition(.opacity)
        }
    }

    @ViewBuilder
    private func actionBar(_ mode: HeuteModel.Mode) -> some View {
        switch mode {
        case .worn(let log, _, _):
            VActionBar {
                VButton("Angezogen ✓", kind: .secondary) { model.showsWorn = true }
                    .accessibilityLabel("Outfit heute angezogen")
                    .accessibilityHint("Zeigt die Bestätigung mit der Option zum Rückgängigmachen.")
                VButton("Eintrag rückgängig machen", kind: .tertiary) { model.undo(log) }
                    .accessibilityHint("Entfernt den heutigen Eintrag. Die Tragezähler werden zurückgesetzt.")
            }
        case .starter:
            VActionBar {
                VButton(model.isWardrobeEmpty ? "Erstes Teil hinzufügen" : "Nächstes Teil hinzufügen") { addStart = .camera }
                VButton("Aus Fotos wählen", kind: .tertiary) { addStart = .library }
            }
        case .incomplete:
            VActionBar {
                VButton("Zum Kleiderschrank", action: onOpenWardrobe)
            }
        case .suggestion(let suggestion):
            VActionBar(.horizontal) {
                VButton("Anderes Outfit", kind: .secondary) { model.openOtherOutfits(than: suggestion) }
                VButton("Anziehen") { model.wear(suggestion) }
                    .accessibilityHint("Speichert dieses Outfit als heute getragen.")
            }
        }
    }

    private func moreMenu(_ mode: HeuteModel.Mode) -> some View {
        VIconMenu(.more, accessibilityLabel: "Mehr") {
            if mode.suggestion != nil {
                Button("Warum dieses Outfit?", systemImage: "questionmark.circle") { showsWhy = true }
            }
            Button("Zum Kleiderschrank", systemImage: "tshirt", action: onOpenWardrobe)
            #if DEBUG
            Menu("Wetter simulieren", systemImage: "cloud.sun") {
                Button("Echtes Wetter") { model.weather.debugOverride = nil }
                Button("Kein Wetter") { model.weather.debugOverride = .unavailable(.offline) }
                Button("5 °C, trocken") { model.weather.debugOverride = Self.simulated(5, rain: false) }
                Button("9 °C, Regen") { model.weather.debugOverride = Self.simulated(9, rain: true) }
                Button("17 °C, Regen in 2 Stunden") { model.weather.debugOverride = Self.simulated(17, rain: false, rainInHours: 2) }
                Button("18 °C, trocken") { model.weather.debugOverride = Self.simulated(18, rain: false) }
                Button("26 °C, trocken") { model.weather.debugOverride = Self.simulated(26, rain: false) }
                Button("Offline, letzter Stand") {
                    model.weather.debugOverride = .stale(Self.snapshot(9, rain: true, hoursAgo: 3), .offline)
                }
                Button("Wetter folgt") { model.weather.debugOverride = .loading }
            }
            #endif
        }
    }

    private func whySheet(_ suggestion: OutfitSuggestion) -> some View {
        WhyOutfitSheet(
            title: suggestion.title,
            itemCount: suggestion.items.count,
            reasons: model.whyReasons(for: suggestion),
            answer: model.answer(for: suggestion),
            onAnswer: { model.save($0, for: suggestion) }
        )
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

private let previewRain = WeatherStatus.current(WeatherSnapshot(
    context: WeatherContext(temperatureC: 9, isRaining: true), observedAt: .now, stationName: "Goerlitz"
))

#Preview("Light · Outfit") {
    DependenciesPreview(.preview(weather: previewRain, calendar: .previewConnected())) { HeuteView(dependencies: $0) }
}

#Preview("Dark · Outfit") {
    DependenciesPreview(.preview(.fruehling, weather: previewRain, calendar: .previewConnected())) {
        HeuteView(dependencies: $0)
    }
    .preferredColorScheme(.dark)
}

#Preview("Light · Angezogen") {
    DependenciesPreview(.preview(
        .fruehling, wardrobe: .init(samples: true, wornToday: true), weather: previewRain, calendar: .previewConnected()
    )) { HeuteView(dependencies: $0) }
}

#Preview("Dark · Angezogen") {
    DependenciesPreview(.preview(
        .fruehling, wardrobe: .init(samples: true, wornToday: true), weather: previewRain, calendar: .previewConnected()
    )) { HeuteView(dependencies: $0) }
        .preferredColorScheme(.dark)
}

#Preview("Light · Erststart") {
    DependenciesPreview(.preview(wardrobe: .init(), weather: previewRain, calendar: .previewConnected())) {
        HeuteView(dependencies: $0)
    }
}

#Preview("Dark · Erststart") {
    DependenciesPreview(.preview(
        wardrobe: .init(), weather: .unavailable(.locationDenied), calendar: .previewConnected()
    )) { HeuteView(dependencies: $0) }
        .preferredColorScheme(.dark)
}
