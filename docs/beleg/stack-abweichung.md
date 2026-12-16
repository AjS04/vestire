# Abweichung vom Technologie-Stack

**Abweichung von Abschnitt 1 und P3: Swift/SwiftUI statt Flutter/Riverpod, genehmigt von Hr. Omer am 15.12.2026.**

Vestire ist eine reine iOS-App (iOS 26). Sie nutzt Vision (Freistellen, Gesichtsanalyse), EventKit und SwiftData direkt. Die Architektur folgt denselben Ideen wie Riverpod: Zustand in eigenen Objekten statt in den Widgets/Views, Views beobachten diesen Zustand, Datenzugriff über Repositories, Abhängigkeiten werden injiziert und in Tests ersetzt.

## Zuordnung Riverpod → Vestire

Jede Zeile ist am Code geprüft (Stand 15.12.2026).

| Riverpod / Flutter | Vestire (Swift) | Wo im Code |
|---|---|---|
| `Notifier` (synchroner Zustand + Methoden) | `@Observable @MainActor final class …Model` mit `private(set)`-Zustand und Methoden | `Vestire/Features/Shared/TodayModel.swift`, `Vestire/Features/Shared/ColorProfileModel.swift`, `Vestire/Features/Onboarding/OnboardingModel.swift`, `Vestire/Features/Kleiderschrank/AddItem/AddItemModel.swift` |
| `AsyncNotifier` / `AsyncValue` (laden, Daten, Fehler) | `@Observable`-Model mit `async`-Methoden; der Zustand ist ein Enum mit Laden/Daten/Fehler | `Vestire/Features/Heute/WeatherModel.swift` (`refreshIfNeeded()`, `connect()`) mit `WeatherStatus` (`.loading`, `.current`, `.stale`, `.unavailable`, `.off`) in `Packages/VestireServices/Sources/VestireServices/Weather/WeatherTypes.swift`; `Vestire/Features/Shared/CalendarModel.swift` (`connect() async`) |
| `ProviderScope` / Provider-Deklaration | Die Models werden einmal pro Datenbestand erzeugt und mit `.environment(...)` in den View-Baum gegeben | `Vestire/App/AppSession.swift` (`AppData`), `Vestire/App/VestireApp.swift` (`.environment(data.weather)` usw.) |
| `ref.watch(provider)` | SwiftUI-Observation: Eine View, die im `body` eine Eigenschaft eines `@Observable`-Models liest, wird bei dessen Änderung neu gezeichnet. Zugriff mit `@Environment(WeatherModel.self)` | z. B. `Vestire/Features/Heute/HeuteView.swift` (`weather.displayStatus`, `calendar.upcoming()`) |
| `ref.read(provider.notifier).methode()` | Methodenaufruf aus einer Aktion, ohne Beobachtung | z. B. `weather.refreshIfNeeded()` in `Vestire/App/RootTabView.swift`, `calendar.connect()` in `Vestire/Features/Profil/KalenderView.swift` |
| `StreamProvider` auf eine Datenbank | SwiftData `@Query` in der View; aktualisiert sich bei jeder Änderung | 9 Views, z. B. `Vestire/Features/Kleiderschrank/KleiderschrankView.swift`, `Vestire/Features/Heute/HeuteView.swift` |
| Repository (P4) | Dienste und Stores in `VestireServices`; Views und Models greifen nur über sie auf Speicher, Netz und Systemdienste zu | `WardrobeStore.swift` (SwiftData + Fotos), `ImageStore.swift` (Fotodateien), `Weather/WeatherService.swift` + `BrightSkyClient.swift` + `WeatherStore` (Netz + Cache), `Calendar/CalendarService.swift` (EventKit), `ColorProfile/ColorProfileStore.swift`, `Today/TodayStore.swift`, `Calendar/CalendarSettings.swift` (`CalendarStore`), `Privacy/DataEraser.swift` |
| Geschäftslogik ohne Flutter-Abhängigkeit | Reines Swift-Paket `VestireCore` ohne UI und ohne I/O | `Packages/VestireCore` (`OutfitEngine`, `WearTracker`, `DayEvents`, `WardrobeFilter`, Farbprofil) |
| Provider-Overrides in Tests | Protokolle und Initialisierer-Injektion | `WeatherFetching`, `LocationProviding` (Wetter), `CalendarSource` (Kalender), eigene `UserDefaults`-Suites, In-Memory-`ModelContainer`; für UI-Tests `Vestire/App/UITestEnvironment.swift` (festes Wetter, kein Netz, eigener Speicherordner) |
| `flutter_test` Unit-Tests (P7) | Swift Testing (`@Test`, `#expect`) in den drei Paketen | `Packages/VestireCore/Tests`, `Packages/VestireServices/Tests`, `Packages/DesignSystem/Tests` |
| `flutter_test` Widget-Tests (P7) | XCUITest über die laufende App, dazu Accessibility-Audits jeder Seite; `#Preview` in Hell und Dunkel für jede View | `VestireUITests/` (z. B. `KalenderUITests.swift`, `AccessibilityUITests.swift`) |
| `integration_test` | XCUITest-Abläufe über mehrere Screens | `VestireUITests/` (siehe `docs/beleg/testmatrix.md`) |

## Prüfung der Views auf Geschäftslogik

Geprüft wurden alle 68 Dateien unter `Vestire/Features` auf Entscheidungen, Filtern/Sortieren, Speicherzugriffe und Regeln, die über die reine Anzeige hinausgehen.

### Verschoben (in diesem PR, mit Tests)

Kleine Regeln sind nach `VestireCore` bzw. `VestireServices` gewandert, also in die Schicht, die Riverpod-Notifier und Repositories entspricht, und dort getestet.

| Fund | Vorher | Jetzt | Test |
|---|---|---|---|
| „Bewährte“ oder „frische“ Kombination | `OutfitDetailView.subtitle` durchsuchte die Trage-Einträge selbst | `WearTracker.wasWorn(_:before:in:calendar:)` | `ViewRulesTests` · „Outfitdetail: worn before“ |
| Das heute gewählte Outfit steht in Kleidungsdetail zuerst | `ItemDetailView.matchingOutfits` sortierte und filterte | `OutfitEngine.suggestions(containing:from:request:chosenToday:)` | `ViewRulesTests` · „Kleidungsdetail: outfits with this item“ |
| „Passt zu deinen Farben“ | `ItemDetailView.colors` ordnete die Farbe selbst zu | `ColorProfile.includes(hex:)` | `ViewRulesTests` · „Kleidungsdetail: colour in the palette“ |
| Wiederherstellen aus dem Archiv mit Rücknahme bei Fehler | `ArchiveView.restore` speicherte selbst und setzte zurück | `WardrobeStore.restore(_:in:)` | `WardrobeStoreTests` · „Restoring brings an archived item back and is saved“ |

### Bleibt in der View (nur Anzeige oder Zusammensetzen getesteter Aufrufe)

| Datei | Was dort passiert | Warum es bleibt |
|---|---|---|
| `Heute/HeuteView.swift` (`whySheet`, `wear`, `archive`) | ruft `OutfitEngine`, `WearTracker` und `modelContext.archive` auf | reines Weiterreichen an getestete Funktionen, wie `ref.read(...).methode()` |
| `Kleiderschrank/KleiderschrankView.swift` (`visibleItems`, `subtitle`, `noResultsHint`) | Filter über `WardrobeFilter.matches` (Core, getestet), Texte für die Anzeige | Regel liegt in Core; nur Text |
| `Kleiderschrank/ItemDetailView.swift` (`datesLabel`) | Datumsformat, Jahr nur für frühere Jahre | Anzeigeformat |
| `Heute/FlatLay.swift` | Größen und Anordnung der Bilder | Layout |
| `Heute/WeatherCard.swift` | Text und Symbol je `WeatherStatus` | Anzeige; die Regel „veraltet“ kommt mit #67 in den Service |
| `Kleiderschrank/KleiderschrankView.swift` (`insertSamples`, `deleteAll`) | Beispieldaten einfügen und alle Teile löschen | nur in DEBUG-Builds (`#if DEBUG`), nicht in der App |
| `Kleiderschrank/AddItem/AddItemDetailsView.swift` (Zeile 35) | Pflichtfeld Name wird in der View geprüft | wird mit der Eingabevalidierung (#68) ins `AddItemModel` verschoben |

### Größere Funde

1. **Andere Outfits – verschoben (#82)**: `Heute/OtherOutfitsView.swift` setzte die Liste aus `OutfitEngine`-Aufrufen selbst zusammen und entschied, welche Teile für den Hinweis „lange nicht getragen“ zählen. Jetzt liegen diese Regeln in `VestireCore` (`OutfitEngine.options(alternativesTo:from:records:request:)` und `options(with:from:records:request:limit:)`, Test: `OtherOutfitsTests` · „Andere Outfits: options (H-02)“). Auswahl und „Anziehen“ liegen im View-Model `Heute/OtherOutfitsModel.swift`; die View zeigt nur noch an und reicht Aktionen weiter.
2. **Views ohne eigenes View-Model – bleibt so**: `ItemDetailView`, `OutfitDetailView`, `EntdeckenView`, `StatistikView` und `FarbkombinationView` lesen `@Query` direkt und rufen Core-Funktionen auf. Das entspricht Widgets, die mehrere Provider beobachten. Eigene View-Models je Screen wären näher an „ein Notifier pro Screen“, wären aber ein größerer Umbau ohne Verhaltensänderung.
