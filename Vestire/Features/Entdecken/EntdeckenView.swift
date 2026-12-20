import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

/// Entdecken tab (Flow-18, E-01): the user's palette, colour ideas and new outfits. Everything is made of
/// items the user already has; no shopping, no prices, no links. Also the way to Statistik (R11).
struct EntdeckenView: View {
    private enum Route: Hashable {
        case colorProfile, statistics
        case idea(ColorIdea)
    }

    /// Switches to the Heute tab.
    var onOpenToday: () -> Void = {}

    @Query(filter: ClothingItem.activeFilter, sort: \ClothingItem.createdAt, order: .reverse)
    private var wardrobe: [ClothingItem]
    @Query private var wearLogs: [WearLog]
    @Environment(\.modelContext) private var modelContext
    @Environment(WeatherModel.self) private var weather
    @Environment(ColorProfileModel.self) private var colorProfile
    @Environment(CalendarModel.self) private var calendar
    @Environment(TodayModel.self) private var today

    /// Holds `Route`s and `DetailRoute`s.
    @State private var path = NavigationPath()
    @State private var justArchived: ClothingItem?
    /// Haptic feedback for archiving (#116).
    @State private var haptic: VHapticEvent?
    @State private var colorFlow: OnboardingStart?
    @State private var addStart: AddItemStart?

    var body: some View {
        // Read here, so the ideas move on at midnight.
        let _ = today.now
        let request = OutfitRequest.today(weather: weather, colorProfile: colorProfile, calendar: calendar, wearLogs: wearLogs)
        let items = wardrobe.map(\.engineItem)
        let hasEnoughItems = wardrobe.count >= OutfitEngine.minimumWardrobeCount

        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.l) {
                    header
                    if let profile = colorProfile.profile {
                        PaletteCard(type: profile.type) { path.append(Route.colorProfile) }
                        if hasEnoughItems { ideas(type: profile.type, items: items, request: request) }
                    } else {
                        profilePrompt
                    }
                    if !hasEnoughItems { tooFewItems }
                    NavigationLink(value: Route.statistics) { StatistikCard() }
                        .buttonStyle(.vPressable)
                    if hasEnoughItems { newOutfits(items, request: request) }
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.bottom, VSpacing.xl)
            }
            .background(VColor.background)
            .vHidesNavigationBar()
            .safeAreaInset(edge: .bottom, spacing: 0) { ArchivedToast(item: $justArchived) }
            .vHaptic(haptic)
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .colorProfile: ColorProfileScreen()
                case .statistics: StatistikView(onShowToday: showToday)
                case .idea(let idea): FarbkombinationView(idea: idea, onShowToday: showToday)
                }
            }
            .detailDestinations(onArchive: archive, onShowToday: showToday)
            .fullScreenCover(item: $colorFlow) { start in
                OnboardingFlowView(start: start) { colorFlow = nil }
            }
            .sheet(item: $addStart) { start in AddItemFlowView(start: start) }
        }
    }

    // MARK: - Sections

    private var header: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            VPageHeader("vestire", style: .wordmark)
            Text("Mehr aus deinem Stil.")
                .vFont(VFont.screenTitle)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text("Inspiration beginnt in deinem Kleiderschrank.")
                .vFont(VFont.body)
                .foregroundStyle(VColor.textSecondary)
        }
    }

    private var profilePrompt: some View {
        NextStepCard(
            systemImage: "paintpalette",
            title: "Welche Farben passen zu dir?",
            message: "Mit deinem Farbprofil zeigt dir Vestire Farbideen aus deinen eigenen Teilen.",
            button: "Farbprofil erstellen"
        ) { colorFlow = .colors(opensAnalysis: false) }
    }

    private var tooFewItems: some View {
        let missing = OutfitEngine.minimumWardrobeCount - wardrobe.count
        return NextStepCard(
            systemImage: "tshirt",
            title: missing == 1 ? "Noch 1 Teil" : "Noch \(missing) Teile",
            message: "Ab \(OutfitEngine.minimumWardrobeCount) Teilen findest du hier neue Kombinationen. Fotografiere, was du schon hast.",
            button: "Teil hinzufügen"
        ) { addStart = .options }
    }

    @ViewBuilder
    private func ideas(type: ColorType, items: [EngineItem], request: OutfitRequest) -> some View {
        let ideas = ColorIdea.ideas(from: items, type: type, request: request)
        section("Zusammen noch schöner") {
            if ideas.isEmpty {
                NextStepCard(
                    systemImage: "circle.lefthalf.filled",
                    title: "Noch kein Farbpaar",
                    message: "Für eine Farbidee braucht es zwei Teile in verschiedenen Farben deiner Palette, die du zusammen tragen kannst. Fotografiere weitere Teile, die du schon hast.",
                    button: "Teil hinzufügen"
                ) { addStart = .options }
            } else {
                ForEach(ideas) { idea in
                    NavigationLink(value: Route.idea(idea)) {
                        ColorIdeaRow(idea: idea, items: clothing(idea.outfit))
                    }
                    .buttonStyle(.vPressable)
                }
            }
        }
    }

    @ViewBuilder
    private func newOutfits(_ items: [EngineItem], request: OutfitRequest) -> some View {
        let outfits = OutfitEngine.newOutfits(from: items, worn: Set(wearLogs.map(\.record.itemIDs)), request: request)
        if !outfits.isEmpty {
            let titles = OutfitEngine.alternativeTitles(for: outfits.map(\.items), comparedTo: [])
            section("Neu kombiniert, nicht neu gekauft") {
                ForEach(Array(zip(outfits, titles)), id: \.0.id) { outfit, title in
                    NavigationLink(value: DetailRoute.outfit(outfit.items.map(\.id))) {
                        NewOutfitCard(
                            title: title, items: clothing(outfit.items),
                            isInPalette: OutfitEngine.isInPalette(outfit.items, request: request)
                        )
                    }
                    .buttonStyle(.vPressable)
                }
            }
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.m) {
            Text(title)
                .vFont(VFont.cardTitle)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Actions

    private func clothing(_ items: [EngineItem]) -> [ClothingItem] {
        items.compactMap { item in wardrobe.first { $0.id == item.id } }
    }

    private func showToday() {
        path = NavigationPath()
        onOpenToday()
    }

    private func archive(_ item: ClothingItem) {
        guard modelContext.archive(item) else { return }
        haptic = VHapticEvent(.archived)
        path = NavigationPath()
        withVAnimation { justArchived = item }
    }
}

private struct EntdeckenPreview: View {
    var type: ColorType?
    var container = PreviewData.container()

    var body: some View {
        EntdeckenView()
            .modelContainer(container)
            .environment(WeatherModel.preview(.loading))
            .environment(CalendarModel.preview())
            .environment(ColorProfileModel.preview(type))
            .environment(TodayModel.preview())
    }
}

#Preview("Light") { EntdeckenPreview(type: .winter) }
#Preview("Dark") { EntdeckenPreview(type: .winter).preferredColorScheme(.dark) }
#Preview("Light · ohne Profil") { EntdeckenPreview() }
#Preview("Dark · leerer Schrank") { EntdeckenPreview(type: .herbst, container: PreviewData.container(withSamples: false)).preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { EntdeckenPreview(type: .winter).dynamicTypeSize(.accessibility5) }
