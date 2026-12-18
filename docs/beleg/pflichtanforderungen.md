# Pflichtanforderungen P1–P9

Stand: 18.12.2026, Commit `45afe62` (Tag `v1.0.0-rc1`). „Erfüllt durch“ nennt Code und Nachweise, „geprüft durch“ Tests oder CI-Läufe. Testnamen in [testmatrix.md](testmatrix.md).

| Nr. | Anforderung | Erfüllt durch | Geprüft durch |
|---|---|---|---|
| P1 | Navigation | Vier Tabs (`Vestire/App/RootTabView.swift`), je Tab ein `NavigationStack`, gemeinsame Ziele in `Vestire/Features/Shared/DetailRoute.swift`; Karte unten | `JourneyUITests.testCriticalJourney` (Onboarding mit Fragebogen → drei Teile hinzufügen → Heute → Anziehen → Alle App-Daten löschen → Onboarding); die zehn Tests in `AccessibilityUITests` öffnen 39 Screens und Zustände der Karte (nicht dabei: Kamera, 05 Analyse, 05a, Freistellen und sein Fehlerscreen, Komponenten); Bildschirmfotos aller Screens in `docs/screenshots/beleg/screens/` |
| P2 | Anlegen, Anzeigen, Bearbeiten, Löschen | `AddItemModel.save`, `ItemDetailView`, `EditItemView`, `WardrobeStore` (Archivieren, Wiederherstellen, Löschen mit Foto); [crud.md](crud.md) | `WardrobeUITests.testFullItemCycle` und 7 weitere in `WardrobeUITests`; `WardrobeStoreTests` |
| P3 | Zustandsverwaltung (Riverpod → `@Observable`) | `@Observable`-Modelle über `.environment` (`Vestire/App/VestireApp.swift:14–17`), Ablaufmodelle wie `AddItemModel`, `OnboardingModel`, `OtherOutfitsModel`; [stack-abweichung.md](stack-abweichung.md) | Regeln in VestireCore mit Unit-Tests (233), z. B. `OutfitEngineTests`, `OtherOutfitsTests`, `TodayTests`; Prüfung der Views auf Logik in PR #72 und #83 |
| P4 | Datenzugriff über Repositories | Stores und Dienste in VestireServices: `WardrobeStore`, `ImageStore`, `WeatherService`/`BrightSkyClient`, `CalendarService`, `ColorProfileStore`, `TodayStore`; [stack-abweichung.md](stack-abweichung.md) | `WardrobeStoreTests`, `ImageStoreTests`, `WeatherTests`, `CalendarTests`, `ColorProfileStoreTests`, `TodayStoreTests` (119 Unit-Tests in VestireServices) |
| P5 | Laden, Fehler, leer, veraltet je Screen | [zustaende-und-validierung.md](zustaende-und-validierung.md), [datenaktualisierung.md](datenaktualisierung.md); Bilder `docs/screenshots/beleg/wetter-*.jpg`, `daten-nicht-lesbar-*.jpg` | `HeuteUITests.testStaleAndMissingWeather`, `PrivacyUITests.testDamagedStoreCanBeRecovered`, `StatistikUITests.testEmptyStateThenStatistics`, `WeatherFreshnessTests` in `WeatherTests.swift` |
| P6 | Eingabevalidierung mit Meldung am Feld | `ItemValidation` (VestireCore) für Name, Kategorie, Saisons, Marke, Größe; Ortssuche in `PlaceQuery`; [zustaende-und-validierung.md](zustaende-und-validierung.md) | `ItemValidationTests` (5), `PlaceQueryTests`, `WardrobeUITests.testAddItemManually` (Speichern bleibt ohne Pflichtangaben deaktiviert) |
| P7 | Tests | 365 Unit-Tests (Swift Testing), 60 UI-Tests (XCUITest); [testmatrix.md](testmatrix.md) | CI-Lauf [50169861277](https://github.com/AjS04/vestire/actions/runs/50169861277) und voller UI-Lauf [50169890119](https://github.com/AjS04/vestire/actions/runs/50169890119) auf `45afe62`, beide grün; Details in [release-kandidat.md](release-kandidat.md) |
| P8 | Git-Workflow mit Branches und Pull Requests | Ein Branch je Issue, PR nach `main`, „Closes #…“ im PR; Zahlen unten | `git log`, `gh pr list` (unten) |
| P9 | Komponenten mit Zuständen Standard, Laden, Fehler, Deaktiviert | DesignSystem (`VButton`, `VFormInput`, `VListRow`, `VState` u. a.); DEBUG-Seite Profil → Komponenten; [komponenten.md](komponenten.md), Bilder in `docs/screenshots/beleg/komponenten/` | `KomponentenUITests.testStatesAreSpokenAndBlockTaps`; Bedienungshilfen-Prüfung der Komponentenseite |

## P1: Navigationskarte

Aus dem Code abgeleitet (`NavigationLink`, `navigationDestination`, `.sheet`, `.fullScreenCover`, Ablaufphasen). Durchgezogene Pfeile: Push im `NavigationStack`; gestrichelte: Sheet oder Vollbild.

```mermaid
flowchart LR
    Start([App-Start]) --> DB{Datenbank<br/>lesbar?}
    DB -- nein --> SF[Daten nicht lesbar]
    DB -- ja --> OB{Onboarding<br/>erledigt?}
    OB -- nein --> O1

    subgraph Onboarding
        O1[01 Willkommen] --> O2[02 Dein Alltag] --> O3[03 Deine Farben]
        O3 --> Q[03a Fragebogen, 3 Fragen] --> R[06 Ergebnis]
        O3 -.-> C[03b Einwilligung] --> S[04 Selfie] --> A[05 Analyse] --> R
        S --> CD[04a Kamera aus]
        A --> I[05a Analyse unterbrochen]
        R --> CF[06a Bestätigen]
    end
    OB -- ja --> Tabs
    CF --> Tabs
    O1 -. ✕ .-> Tabs

    subgraph Tabs
        H[Heute]
        K[Kleiderschrank]
        E[Entdecken]
        P[Profil]
    end

    H --> OD[Outfitdetail]
    H --> AO[Andere Outfits]
    H -.-> W[Warum dieses Outfit?]
    H -.-> GA[Gut angezogen.]
    H -.-> ADD
    H -.-> FA[Farbanalyse = Onboarding ab 03]
    OD --> KD[Kleidungsdetail]
    OD --> AO
    OD -.-> GA
    OD -.-> SH[Outfit teilen]
    GA -.-> SH
    AO --> OD

    K --> KD
    K --> AR[Archiv]
    K -.-> ADD
    KD -.-> ED[Teil bearbeiten]
    KD --> OD

    subgraph ADD[Teil hinzufügen]
        SRC[Quelle wählen] -.-> CAM[Kamera]
        SRC --> PROC[Wird freigestellt] --> RES[Ergebnis] --> FORM[Fast im Schrank.]
        PROC --> FAIL[Das hat nicht geklappt.] --> FORM
        SRC --> FORM
        FORM --> SAVED[Ein Liebling mehr.]
    end

    E --> FP[Farbprofil]
    E --> ST[Statistik]
    E --> FK[Farbkombination]
    E --> OD
    E -.-> FA
    E -.-> ADD
    FK -.-> GA
    ST --> AO

    P --> FP
    P --> ST
    P --> WE[Wetter]
    P --> KA[Kalender]
    P --> DS[Datenschutz]
    P --> EB[Erscheinungsbild]
    P -. nur DEBUG .-> KO[Komponenten]
    DS --> WE
    DS --> KA
    FP -.-> FA
```

Belege: Tabs `RootTabView.swift:17–27`; Heute `HeuteView.swift:101–121`, `:178`, `:233`; Outfitdetail `OutfitDetailView.swift:73–75`, `:109`, `:186`; Kleiderschrank `KleiderschrankView.swift:73–76`, `:104`, `:207`; Kleidungsdetail `ItemDetailView.swift:86`, `:151`; Teil hinzufügen `AddItemFlowView.swift:37–52`, `:81`, `:99`; Entdecken `EntdeckenView.swift:44–71`, `:122`, `:138`; Statistik `StatistikView.swift:62`; Farbkombination `FarbkombinationView.swift:70`; Profil `ProfilView.swift:40–81`, `:113`; Datenschutz `DatenschutzView.swift:61–62`; Farbprofil `ColorProfileScreen.swift:40`; Gut angezogen `WornView.swift:36`; Onboarding `OnboardingModel.swift:27–33`, `OnboardingFlowView.swift:31–34`, `:91–138`; Start `RootView.swift:16–25`, `VestireApp.swift:26–28`.

## P8: Git-Workflow in Zahlen

Gezählt am 18.12.2026 auf `origin/main` (`45afe62`):

| Größe | Wert | Befehl |
|---|---|---|
| Zusammengeführte Pull Requests | 47 (keiner geschlossen ohne Merge, keiner offen) | `gh pr list --state merged` |
| Merge-Commits auf `main` | 47 | `git log --first-parent --merges origin/main` |
| Branches in diesen Merges | 47: 31 `feature/`, 7 `fix/`, 6 `docs/`, 1 `ci/`, 1 `refactor/`, 1 `setup/` | Branchnamen aus den Merge-Commits |
| Commits auf `main` insgesamt | 141 | `git rev-list --count origin/main` |
| Commits direkt auf `main` | 3, alle am 23.11.2026 vor dem ersten PR (Projektgrundlage, Issue-Skript, Design-Doku) | `git log --first-parent --no-merges origin/main` |
| Issues | 49, alle geschlossen; #31 als „nicht geplant“ | `gh issue list --state all` |

Beispiele für Commit-Nachrichten (Englisch, Imperativ, Begründung im Text, Issue-Verweis):

- `f641766` „Audit every screen at the largest text and with increased contrast, fix the findings“ – Text nennt die gefundenen Fehler, „Closes #90“.
- `5d05c15` „Run the file protection tests only where the system stores the level“
- `1e6aad7` „Share an outfit as a picture, without names unless switched on“ – „Closes #30“.

Regeln: [CONTRIBUTING.md](../../CONTRIBUTING.md), Abschnitt „Workflow“ in `docs/status.md`. Wer was beigetragen hat: [beitraege.md](beitraege.md).
