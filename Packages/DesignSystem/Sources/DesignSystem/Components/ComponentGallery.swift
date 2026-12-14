import SwiftUI

/// All DesignSystem components on one scrolling page, for comparing with Figma "Components v2".
/// Shown in DEBUG builds from Profil → Entwicklung → Komponenten.
public struct ComponentGallery: View {
    @State private var category: String? = "Hosen"
    @State private var color: String? = "Gelb"
    @State private var season: String?
    @State private var name = "Blaue Jeans"
    @State private var emptyName = ""
    @State private var segment = 0
    @State private var choice: Int? = 0

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.l) {
                section("Typografie") {
                    VStack(alignment: .leading, spacing: VSpacing.xs) {
                        Text("Screen 34").vFont(VFont.screenTitle)
                        Text("Detail 28").vFont(VFont.detailTitle)
                        Text("Wordmark 25").vFont(VFont.wordmark)
                        Text("Sheet 24").vFont(VFont.sheetTitle)
                        Text("Card 20").vFont(VFont.cardTitle)
                        Text("Section 18").vFont(VFont.sectionHeader)
                        Text("Body 16").vFont(VFont.body)
                        Text("Button 15").vFont(VFont.button)
                        Text("Chip 14").vFont(VFont.chip)
                        Text("Footnote 13").vFont(VFont.footnote)
                        Text("Caption 12").vFont(VFont.caption)
                    }
                    .foregroundStyle(VColor.textPrimary)
                }

                section("Header") {
                    VPageHeader("vestire", subtitle: "Montag, 2. November", style: .wordmark) {
                        VIconButton(.more) {}
                    }
                    VPageHeader("Kleiderschrank", subtitle: "48 Teile · viele Möglichkeiten") {
                        VIconButton(.add, accessibilityLabel: "Teil hinzufügen") {}
                    }
                }

                section("Buttons") {
                    VButton("Primary") {}
                    VButton("Secondary", kind: .secondary) {}
                    VButton("Tertiary", kind: .tertiary) {}
                    VButton("Deaktiviert") {}.disabled(true)
                    HStack(spacing: VSpacing.m) {
                        VIconButton(.add) {}
                        VIconButton(.more) {}
                        VIconButton(.favorite(isOn: false)) {}
                        VIconButton(.favorite(isOn: true)) {}
                    }
                }

                section("Auswahl und Hinweise") {
                    VSegmentedControl(selection: $segment, options: [(0, "Deine Farben"), (1, "Zum Vergleich")])
                    VChoiceList(selection: $choice, options: [(0, "Eher grünlich"), (1, "Eher bläulich")])
                    VPill("KI-generiert · illustrativ")
                    VHintCard("Hinweis auf einer Karte.")
                    VPrivacyLine("Hinweis zum Datenschutz.")
                }

                section("Chips") {
                    ScrollView(.horizontal) {
                        HStack(spacing: VSpacing.s) {
                            ForEach([("Oberteile", "tshirt"), ("Hosen", "figure.walk"), ("Schuhe", "shoe")], id: \.0) { title, icon in
                                CategoryChip(LocalizedStringKey(title), systemImage: icon, isSelected: category == title) {
                                    category = category == title ? nil : title
                                }
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                    HStack(spacing: VSpacing.s) {
                        FilterChip("Farbe", value: color, onClear: { color = nil }) {
                            Button("Gelb") { color = "Gelb" }
                            Button("Blau") { color = "Blau" }
                        }
                        FilterChip("Saison", value: season, onClear: { season = nil }) {
                            Button("Sommer") { season = "Sommer" }
                            Button("Winter") { season = "Winter" }
                        }
                    }
                    HStack(spacing: VSpacing.s) {
                        ReasonChip("Regen erwartet", systemImage: "cloud.rain")
                        ReasonChip("9 °C", systemImage: "thermometer.medium")
                    }
                }

                section("Begründung") {
                    VCard { ReasonChipGroup(OutfitReason.previewReasons) }
                }

                section("Toasts") {
                    VTextButton("Foto ändern") {}
                    VToast("Outfit gespeichert")
                    VToast("Dein Teil ist im Kleiderschrank", kind: .undo {})
                }

                section("Formular") {
                    VFormInput("Name des Kleidungsstücks", text: $name, helper: "So findest du dein Teil später wieder.")
                    VFormInput("Name des Kleidungsstücks", text: $emptyName, prompt: "z. B. Blaue Jeans", error: "Bitte gib einen Namen ein.")
                }

                section("Listen") {
                    VListGroup {
                        VListRow("Kategorie", value: "Hose") {}
                        VListRow("Hauptfarbe", value: "Blau") {}
                        VListRow("Marke", value: "Optional") {}
                    }
                    VCard(padding: VSpacing.sm) {
                        VStack(spacing: VSpacing.xs) {
                            VChecklistRow("Ein Oberteil", hint: "Pullover, Shirt oder Bluse", state: .done)
                            VChecklistRow("Eine Hose oder ein Rock", hint: "Was du am häufigsten trägst", state: .next)
                            VChecklistRow("Ein Paar Schuhe", hint: "Deine Alltagsschuhe reichen", state: .open)
                        }
                    }
                }

                section("Leerer Zustand") {
                    VEmptyState(systemImage: "magnifyingglass", title: "Keine Teile gefunden.", message: "Probier eine andere Farbe.") {
                        VButton("Filter zurücksetzen", kind: .secondary) {}
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.vertical, VSpacing.m)
        }
        .background(VColor.background)
        .vActionBar(.horizontal) {
            VButton("Anderes Outfit", kind: .secondary) {}
            VButton("Anziehen") {}
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            Text(title)
                .vFont(VFont.sectionHeader)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }
}

#Preview("Light") { ComponentGallery() }
#Preview("Dark") { ComponentGallery().preferredColorScheme(.dark) }
