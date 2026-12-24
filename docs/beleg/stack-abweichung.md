# Abweichung vom Technologie-Stack

**Abweichung von Abschnitt 1 und P3: Swift/SwiftUI statt Flutter/Riverpod, genehmigt von Hr. Omer am 15.12.2026.**

Vestire ist eine reine iOS-App (iOS 26). Sie nutzt Vision (Freistellen, Gesichtsanalyse), EventKit und SwiftData direkt. Die Architektur folgt denselben Ideen wie Riverpod: Zustand in eigenen Objekten statt in den Widgets/Views, Views beobachten diesen Zustand, Datenzugriff über Repositories, Abhängigkeiten werden injiziert und in Tests ersetzt.

## Zuordnung Riverpod → Vestire

Jede Zeile ist am Code geprüft (Stand 24.12.2026).

| Riverpod / Flutter | Vestire (Swift) | Wo im Code |
|---|---|---|
| `Notifier` (synchroner Zustand + Methoden) | `@Observable @MainActor final class …Model` mit `private(set)`-Zustand und Methoden | `Vestire/Features/Shared/TodayModel.swift`, `Vestire/Features/Shared/ColorProfileModel.swift`, `Vestire/Features/Onboarding/OnboardingModel.swift`; je Bildschirm ein View-Model, z. B. `Vestire/Features/Heute/HeuteModel.swift`, `Vestire/Features/Kleiderschrank/ItemDetailModel.swift`, `Vestire/Features/Entdecken/StatistikModel.swift` |
| `AsyncNotifier` / `AsyncValue` (laden, Daten, Fehler) | `@Observable`-Model mit `async`-Methoden; der Zustand ist ein Enum mit Laden/Daten/Fehler | `Vestire/Features/Heute/WeatherModel.swift` (`refreshIfNeeded()`, `connect()`) mit `WeatherStatus` (`.loading`, `.current`, `.stale`, `.unavailable`, `.off`) in `Packages/VestireServices/Sources/VestireServices/Weather/WeatherTypes.swift`; `Vestire/Features/Shared/CalendarModel.swift` (`connect() async`) |
| `ProviderScope` / Provider-Deklaration | `Dependencies` hält das Repository und die geteilten Models, wird einmal pro Datenbestand erzeugt und in den View-Baum gegeben; View-Models bekommen es im Initialisierer | `Vestire/Features/Shared/Dependencies.swift`, `Vestire/App/AppSession.swift` (`AppData`), `Vestire/App/VestireApp.swift` (`.dependencies(data.dependencies)`) |
| `ref.watch(provider)` | SwiftUI-Observation: Eine View, die im `body` eine Eigenschaft eines `@Observable`-Models liest, wird bei dessen Änderung neu gezeichnet | z. B. `Vestire/Features/Heute/HeuteView.swift` (`model.mode`, `weather.displayStatus`) |
| `ref.read(provider.notifier).methode()` | Methodenaufruf aus einer Aktion, ohne Beobachtung | z. B. `model.wear(suggestion)` in `Vestire/Features/Heute/HeuteView.swift`, `calendar.connect()` in `Vestire/Features/Profil/KalenderView.swift` |
| `StreamProvider` auf eine Datenbank | Listen des beobachtbaren `WardrobeRepository` (`activeItems`, `archivedItems`, `wearLogs`); nach jeder Änderung werden alle Bildschirme neu gezeichnet, die eine Liste zeigen | `Packages/VestireServices/Sources/VestireServices/LiveWardrobeRepository.swift`; Test „Screens that show a list are told about every change to it“ |
| Repository (P4) | Protokoll `WardrobeRepository` für Kleidungsstücke und Trageeinträge; `LiveWardrobeRepository` (SwiftData) in der App, `InMemoryWardrobeRepository` in Vorschauen und Tests. Für Wetter, Kalender, Fotos und Einstellungen eigene Dienste und Stores in `VestireServices` | `WardrobeRepository.swift`, dahinter `WardrobeStore.swift` (SwiftData + Fotos) und `WearTracker` (Core); `ImageStore.swift` (Fotodateien), `Weather/WeatherService.swift` + `BrightSkyClient.swift` + `WeatherStore` (Netz + Cache), `Calendar/CalendarService.swift` (EventKit), `ColorProfile/ColorProfileStore.swift`, `Today/TodayStore.swift`, `Calendar/CalendarSettings.swift` (`CalendarStore`), `Privacy/DataEraser.swift` |
| Geschäftslogik ohne Flutter-Abhängigkeit | Reines Swift-Paket `VestireCore` ohne UI und ohne I/O | `Packages/VestireCore` (`OutfitEngine`, `WearTracker`, `DayEvents`, `WardrobeFilter`, Farbprofil) |
| Provider-Overrides in Tests | Protokolle und Initialisierer-Injektion | `WeatherFetching`, `LocationProviding` (Wetter), `CalendarSource` (Kalender), `WardrobeRepository` (Kleiderschrank, im Speicher), eigene `UserDefaults`-Suites; für UI-Tests `Vestire/App/UITestEnvironment.swift` (festes Wetter, kein Netz, eigener Speicherordner) |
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
| „Passt zu deinen Farben“ oder „So kombinierst du …“ | `ItemDetailView.colors` ordnete die Farbe selbst zu | `ColorExplanation.item(hex:type:)` | `ColorProfileTests` · „Kleidungsdetail (K-07): …“ |
| Wiederherstellen aus dem Archiv mit Rücknahme bei Fehler | `ArchiveView.restore` speicherte selbst und setzte zurück | `WardrobeStore.restore(_:in:)` | `WardrobeStoreTests` · „Restoring brings an archived item back and is saved“ |

### Bleibt in der View (nur Anzeige)

| Datei | Was dort passiert | Warum es bleibt |
|---|---|---|
| `Heute/HeuteView.swift` (`dateLabel`), `Kleiderschrank/ItemDetailView.swift` (`datesLabel`), `Entdecken/StatistikView.swift` (`periodLabel`) | Datumsformate | Anzeigeformat |
| alle Views | welches Sheet oder welcher Dialog gerade offen ist, Fokus im Suchfeld | flüchtiger Zustand der Oberfläche ohne Daten |
| `Heute/FlatLay.swift` | Größen und Anordnung der Bilder | Layout |
| `Heute/WeatherCard.swift` | Text und Symbol je `WeatherStatus` | Anzeige; die Regel „veraltet“ liegt in `WeatherFreshness` (Services) |

### Größere Funde

1. **Andere Outfits – verschoben (#82)**: `Heute/OtherOutfitsView.swift` setzte die Liste aus `OutfitEngine`-Aufrufen selbst zusammen und entschied, welche Teile für den Hinweis „lange nicht getragen“ zählen. Jetzt liegen diese Regeln in `VestireCore` (`OutfitEngine.options(alternativesTo:from:records:request:)` und `options(with:from:records:request:limit:)`, Test: `OtherOutfitsTests` · „Andere Outfits: options (H-02)“). Auswahl und „Anziehen“ liegen im View-Model `Heute/OtherOutfitsModel.swift`; die View zeigt nur noch an und reicht Aktionen weiter.
2. **Views ohne eigenes View-Model – umgebaut (#141)**: Bis rc3 (und im übersprungenen rc4) lasen neun Views die Datenbank direkt über `@Query` und änderten sie über den `ModelContext`. Das erfüllte P4 nicht. Jetzt hat jeder dieser Bildschirme ein View-Model, das über `WardrobeRepository` liest und ändert: `HeuteModel`, `OutfitDetailModel`, `OtherOutfitsModel`, `KleiderschrankModel`, `ItemDetailModel`, `ArchiveModel`, `EntdeckenModel`, `StatistikModel` und `FarbkombinationModel`; `AddItemModel` nutzt es ebenfalls. Die Views zeigen nur Zustand an und rufen Methoden auf. `ArchitectureTests` liest den Quelltext und schlägt fehl, sobald eine Datei unter `Vestire/Features` wieder `@Query`, `modelContext` oder `ModelContext` benutzt.
