import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// Entdecken tab (Flow-18, E-01): the user's palette, colour ideas and new outfits. Everything is made of
/// items the user already has; no shopping, no prices, no links. Also the way to Statistik (R11).
struct EntdeckenView: View {
    private enum Route: Hashable {
        case colorProfile, statistics
        case idea(ColorIdea)
    }

    /// Switches to the Heute tab.
    private let onOpenToday: () -> Void

    @State private var model: EntdeckenModel
    @State private var colorFlow: OnboardingStart?
    @State private var addStart: AddItemStart?

    init(dependencies: Dependencies, onOpenToday: @escaping () -> Void = {}) {
        _model = State(initialValue: EntdeckenModel(dependencies))
        self.onOpenToday = onOpenToday
    }

    var body: some View {
        let content = model.content

        NavigationStack(path: $model.path) {
            ScrollView {
                VStack(alignment: .leading, spacing: VSpacing.l) {
                    header
                    if let profile = model.profile {
                        PaletteCard(type: profile.type) { model.path.append(Route.colorProfile) }
                        if let ideas = content.ideas { colorIdeas(ideas) }
                    } else {
                        profilePrompt
                    }
                    if content.missingItems > 0 { tooFewItems(missing: content.missingItems) }
                    NavigationLink(value: Route.statistics) { StatistikCard() }
                        .buttonStyle(.vPressable)
                    if !content.newOutfits.isEmpty { newOutfits(content.newOutfits) }
                }
                .padding(.horizontal, VSpacing.page)
                .padding(.bottom, VSpacing.xl)
            }
            .background(VColor.background)
            .vHidesNavigationBar()
            .safeAreaInset(edge: .bottom, spacing: 0) { ArchivedToast(justArchived: model.justArchived, onUndo: model.undoArchive) }
            .vHaptic(model.haptic)
            .navigationDestination(for: Route.self) { route in
                switch route {
                case .colorProfile: ColorProfileScreen()
                case .statistics: StatistikView(dependencies: model.dependencies, onShowToday: showToday)
                case .idea(let idea): FarbkombinationView(idea: idea, dependencies: model.dependencies, onShowToday: showToday)
                }
            }
            .detailDestinations(model.dependencies, onArchive: model.archive, onShowToday: showToday)
            .fullScreenCover(item: $colorFlow) { start in
                OnboardingFlowView(start: start) { colorFlow = nil }
            }
            .sheet(item: $addStart) { start in AddItemFlowView(wardrobe: model.dependencies.wardrobe, start: start) }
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

    private func tooFewItems(missing: Int) -> some View {
        NextStepCard(
            systemImage: "tshirt",
            title: missing == 1 ? "Noch 1 Teil" : "Noch \(missing) Teile",
            message: "Ab \(OutfitEngine.minimumWardrobeCount) Teilen findest du hier neue Kombinationen. Fotografiere, was du schon hast.",
            button: "Teil hinzufügen"
        ) { addStart = .options }
    }

    private func colorIdeas(_ ideas: [ColorIdea]) -> some View {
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
                        ColorIdeaRow(idea: idea, items: model.clothing(idea.outfit))
                    }
                    .buttonStyle(.vPressable)
                }
            }
        }
    }

    private func newOutfits(_ outfits: [EntdeckenModel.Content.NewOutfit]) -> some View {
        section("Neu kombiniert, nicht neu gekauft") {
            ForEach(outfits) { new in
                NavigationLink(value: DetailRoute.outfit(new.outfit.items.map(\.id))) {
                    NewOutfitCard(title: new.title, items: model.clothing(new.outfit.items), isInPalette: new.isInPalette)
                }
                .buttonStyle(.vPressable)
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

    private func showToday() {
        model.showStart()
        onOpenToday()
    }
}

private struct EntdeckenPreview: View {
    var type: ColorType?
    var wardrobe = InMemoryWardrobeRepository(samples: true)

    var body: some View {
        DependenciesPreview(.preview(type, wardrobe: wardrobe)) { EntdeckenView(dependencies: $0) }
    }
}

#Preview("Light") { EntdeckenPreview(type: .winter) }
#Preview("Dark") { EntdeckenPreview(type: .winter).preferredColorScheme(.dark) }
#Preview("Light · ohne Profil") { EntdeckenPreview() }
#Preview("Dark · leerer Schrank") { EntdeckenPreview(type: .herbst, wardrobe: .init()).preferredColorScheme(.dark) }
#Preview("Light · große Schrift") { EntdeckenPreview(type: .winter).dynamicTypeSize(.accessibility5) }
