#if DEBUG
import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

/// Every component in every state, with the exact names of docs/beleg/komponenten.md and Figma
/// "Components v2" (Beleg G3, P9). Profil → Komponenten; not part of Release builds.
struct KomponentenView: View {
    @State private var category: String? = "Hosen"
    @State private var color: String? = "Blau"
    @State private var season: String?
    @State private var name = "Blaue Jeans"
    @State private var emptyName = ""
    @State private var segment = 0
    @State private var choice: Int? = 0
    @State private var showsDialog = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: VSpacing.l) {
                Text("Komponenten")
                    .vFont(VFont.screenTitle)
                    .foregroundStyle(VColor.textPrimary)
                    .accessibilityAddTraits(.isHeader)
                withFourStates
                actions
                selection
                containers
                messages
            }
            .padding(.horizontal, VSpacing.page)
            .padding(.vertical, VSpacing.l)
        }
        .background(VColor.background)
        .vDialog(isPresented: $showsDialog) {
            VDialog(
                title: "Teil archivieren?", message: "Es erscheint nicht mehr in Vorschlägen.", confirmLabel: "Archivieren",
                onConfirm: { showsDialog = false }, onCancel: { showsDialog = false }
            )
        }
    }

    // MARK: - Standard, Laden, Fehler, Deaktiviert

    @ViewBuilder
    private var withFourStates: some View {
        component("VButton") {
            state("Standard") {
                VButton("Anziehen") {}
                VButton("Anderes Outfit", kind: .secondary) {}
                VButton("Zum Kleiderschrank", kind: .tertiary) {}
            }
            state("Laden") {
                VButton("Wird verbunden …", isLoading: true) {}
                VButton("Wird verbunden …", kind: .secondary, isLoading: true) {}
            }
            state("Deaktiviert") { VButton("Teil speichern") {}.disabled(true) }
        }
        component("VFormInput") {
            state("Standard") { VFormInput("Name des Kleidungsstücks", text: $name, helper: "So findest du dein Teil später wieder.") }
            state("Laden") { VFormInput("Name des Kleidungsstücks", text: $emptyName, prompt: "z. B. Blaues T-Shirt", isLoading: true) }
            state("Fehler") {
                VFormInput("Name des Kleidungsstücks", text: $emptyName, prompt: "z. B. Blaues T-Shirt", error: "Bitte gib einen Namen ein.")
            }
            state("Deaktiviert") { VFormInput("Name des Kleidungsstücks", text: $name).disabled(true) }
        }
        component("VListRow") {
            state("Standard") { VListGroup { VListRow("Wetter", value: "Görlitz", systemImage: "cloud.sun") {} } }
            state("Laden") { VListGroup { VListRow("Wetter", value: "Automatisch", systemImage: "cloud.sun", isLoading: true) {} } }
            state("Fehler") { VListGroup { VListRow("Wetter", value: "Nicht erlaubt", systemImage: "cloud.sun", hasError: true) {} } }
            state("Deaktiviert") { VListGroup { VListRow("Wetter", value: "Görlitz", systemImage: "cloud.sun") {} }.disabled(true) }
        }
        component("ClothingTile") {
            state("Standard · Laden · Fehler · Deaktiviert") { ClothingTileStates() }
        }
        component("WeatherCard") {
            state("Standard") { WeatherCard(status: .current(Self.weather()), placeName: "Görlitz") }
            state("Laden") { WeatherCard(status: .loading) }
            state("Veraltet") { WeatherCard(status: .stale(Self.weather(hoursAgo: 4), .offline), isOutdated: true, onRetry: {}) }
            state("Fehler") { WeatherCard(status: .unavailable(.offline), onRetry: {}) }
            state("Deaktiviert") { WeatherCard(status: .off) }
        }
    }

    // MARK: - Other components

    @ViewBuilder
    private var actions: some View {
        component("VIconButton") {
            state("Standard · hervorgehoben · Deaktiviert") {
                HStack(spacing: VSpacing.m) {
                    VIconButton(.more) {}
                    VIconButton(.add, isProminent: true) {}
                    VIconButton(.add) {}.disabled(true)
                }
            }
        }
        component("VIconMenu") { state("Standard") { VIconMenu { Button("Eintrag") {} } } }
        component("VTextButton") {
            state("Standard") { VTextButton("Foto ändern") {} }
            state("Deaktiviert") { VTextButton("Foto ändern") {}.disabled(true) }
        }
    }

    @ViewBuilder
    private var selection: some View {
        component("CategoryChip") {
            state("Standard · Ausgewählt") {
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
            }
        }
        component("FilterChip") {
            state("Ausgewählt · Standard") {
                HStack(spacing: VSpacing.s) {
                    FilterChip("Farbe", value: color, onClear: { color = nil }) { Button("Blau") { color = "Blau" } }
                    FilterChip("Saison", value: season, onClear: { season = nil }) { Button("Winter") { season = "Winter" } }
                }
            }
        }
        component("ReasonChip") {
            state("Standard · Ausgewählt") {
                HStack(spacing: VSpacing.s) {
                    ReasonChip("Regen erwartet", systemImage: "cloud.rain")
                    ReasonChip("In deinen Farben", isSelected: true)
                }
            }
        }
        component("ReasonChipGroup") { state("Standard · Ausgewählt") { VCard { ReasonChipGroup(Self.reasons) } } }
        component("VSegmentedControl") {
            state("Standard") { VSegmentedControl(selection: $segment, options: [(0, "Deine Farben"), (1, "Zum Vergleich")]) }
        }
        component("VChoiceList") {
            state("Ausgewählt · Standard") { VChoiceList(selection: $choice, options: [(0, "Eher grünlich"), (1, "Eher bläulich")]) }
        }
    }

    @ViewBuilder
    private var containers: some View {
        component("VPageHeader") {
            state("Wortmarke") { VPageHeader("vestire", subtitle: "Montag, 2. November", style: .wordmark) { VIconButton(.more) {} } }
            state("Titel") { VPageHeader("Kleiderschrank", subtitle: "48 Teile · viele Möglichkeiten") { VIconButton(.add) {} } }
        }
        component("VCard") { state("Standard") { VCard { Text("Outfit des Tages").vFont(VFont.cardTitle).foregroundStyle(VColor.textPrimary) } } }
        component("VListGroup") {
            state("Standard · mit Rand") {
                VListGroup {
                    VListRow("Kategorie", value: "Hose") {}
                    VListRow("Hauptfarbe", value: "Blau") {}
                }
                VListGroup(bordered: true) { VListRow("Bei Tageslicht fotografieren", systemImage: "sun.max") }
            }
        }
        component("VChecklistRow") {
            state("Erledigt · Als Nächstes · Offen") {
                VCard(padding: VSpacing.sm) {
                    VStack(spacing: VSpacing.xs) {
                        VChecklistRow("Ein Oberteil", hint: "Pullover, Shirt oder Bluse", state: .done)
                        VChecklistRow("Eine Hose oder ein Rock", hint: "Was du am häufigsten trägst", state: .next)
                        VChecklistRow("Ein Paar Schuhe", hint: "Deine Alltagsschuhe reichen", state: .open)
                    }
                }
            }
        }
        component("VActionBar") {
            state("Horizontal") {
                VActionBar(.horizontal) {
                    VButton("Anderes Outfit", kind: .secondary) {}
                    VButton("Anziehen") {}
                }
            }
        }
    }

    @ViewBuilder
    private var messages: some View {
        component("VHintCard") { state("Standard") { VHintCard("Wenn du später ein Selfie machst, wird es nur auf deinem iPhone verarbeitet.") } }
        component("VPrivacyLine") { state("Standard") { VPrivacyLine("Deine Selfies bleiben auf deinem iPhone.") } }
        component("VPill") { state("Standard") { VPill("KI-generiert · illustrativ") } }
        component("VToast") {
            state("Standard · mit Rückgängig") {
                VToast("Outfit gespeichert")
                VToast("Dein Teil ist im Kleiderschrank", kind: .undo {})
            }
        }
        component("VDialog") { state("Über der Seite") { VButton("Dialog zeigen", kind: .secondary) { showsDialog = true } } }
        component("VEmptyState") {
            state("Leer") {
                VEmptyState(systemImage: "magnifyingglass", title: "Keine Teile gefunden.", message: "Probier eine andere Farbe.") {
                    VButton("Filter zurücksetzen", kind: .secondary) {}
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    // MARK: - Layout

    private func component(_ name: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.sm) {
            Text(name)
                .vFont(VFont.sectionHeader)
                .foregroundStyle(VColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func state(_ name: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            Text(name)
                .vFont(VFont.footnote)
                .foregroundStyle(VColor.textSecondary)
            content()
        }
    }

    // MARK: - Examples

    private static func weather(hoursAgo: Double = 0) -> WeatherSnapshot {
        WeatherSnapshot(
            context: WeatherContext(temperatureC: 9, isRaining: true),
            observedAt: .now.addingTimeInterval(-hoursAgo * 3600), stationName: "Görlitz"
        )
    }

    private static let reasons = [
        OutfitReason(id: "wetter", title: "Regen ab 15 Uhr", systemImage: "cloud.rain",
                     explanation: "Ab dem Nachmittag regnet es. Die Jacke hält dich trocken."),
        OutfitReason(id: "farben", title: "Farben passen", systemImage: "paintpalette",
                     explanation: "Blau und Beige ergänzen sich ruhig."),
    ]
}

#Preview("Light") { KomponentenView() }
#Preview("Dark") { KomponentenView().preferredColorScheme(.dark) }
#endif
