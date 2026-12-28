# Pflichtanforderungen P1–P9

Stand: 18.12.2026, Commit `45afe62` (Tag `v1.0.0-rc1`); P3 und P4 am 24.12.2026 neu geprüft (Commit `10a6e5f`), P7 am 28.12.2026 (Commit `4a03bf0`). „Erfüllt durch“ nennt Code und Nachweise, „geprüft durch“ Tests oder CI-Läufe. Testnamen in [testmatrix.md](testmatrix.md).

Die Überschriften geben den Wortlaut der Aufgabenstellung wieder. Übersicht aller Punkte des Belegs: [aufgabenstellung-uebersicht.md](aufgabenstellung-uebersicht.md).

### P1 Alle Bildschirme der Kernfunktion sind mit Navigation verbunden.

- **Erfüllt durch:** vier Tabs (`Vestire/App/RootTabView.swift`), je Tab ein `NavigationStack`, gemeinsame Ziele in `Vestire/Features/Shared/DetailRoute.swift`; Navigationskarte unten.
- **Geprüft durch:** `JourneyUITests.testCriticalJourney` (Onboarding mit Fragebogen → drei Teile hinzufügen → Heute → Anziehen → Alle App-Daten löschen → Onboarding); die zehn Tests in `AccessibilityUITests` öffnen 39 Screens und Zustände der Karte (nicht dabei: Kamera, 05 Analyse, 05a, Freistellen und sein Fehlerscreen, Komponenten); Bildschirmfotos aller Screens in `docs/screenshots/beleg/screens/`.

### P2 Die Kernfunktion ist vollständig nutzbar: Daten können angelegt, angezeigt, geändert und gelöscht werden.

- **Erfüllt durch:** `AddItemModel.save`, `ItemDetailView`, `EditItemView`, `WardrobeStore` (Ändern, Archivieren, Wiederherstellen, Löschen mit Foto); [crud.md](crud.md), Durchstich in [grundgeruest.md](grundgeruest.md).
- **Geprüft durch:** `WardrobeUITests.testFullItemCycle` (anlegen → anzeigen → jedes Feld ändern → archivieren → wiederherstellen → löschen) und die übrigen Tests in `WardrobeUITests`; `WardrobeStoreTests`.

### P3 Der Zustand wird mit Riverpod verwaltet. Die Logik liegt in Notifiern bzw. AsyncNotifiern. Widgets lesen den Zustand über ref.watch.

- **Genehmigte Abweichung:** Swift/SwiftUI statt Flutter (15.12.2026). Zuordnung Riverpod → Vestire in [stack-abweichung.md](stack-abweichung.md): Notifier → `@Observable`-Modelle, `ref.watch` → Lesen eines Modells im `body` der View.
- **Erfüllt durch:** ein View-Model je Bildschirm mit Daten (`HeuteModel`, `KleiderschrankModel`, `ItemDetailModel`, `OutfitDetailModel`, `OtherOutfitsModel`, `ArchiveModel`, `EntdeckenModel`, `StatistikModel`, `FarbkombinationModel`), Ablaufmodelle `AddItemModel` und `OnboardingModel`, geteilte Modelle in `Dependencies` (`Vestire/App/VestireApp.swift:13`); Regeln in VestireCore. Die Views lesen Zustand und rufen Methoden auf (#141).
- **Geprüft durch:** Unit-Tests der Regeln in VestireCore, z. B. `OutfitEngineTests`, `OtherOutfitsTests`, `TodayTests`, `SelfieEntryTests`; Prüfung der Views auf Logik in PR #72 und #83.

### P4 Die Oberfläche greift über ein Repository auf die Daten zu.

- **Erfüllt durch:** das Protokoll `WardrobeRepository` (VestireServices) für Kleidungsstücke und Trageeinträge: lesen, anlegen, ändern, archivieren, wiederherstellen, löschen, tragen, rückgängig. In der App arbeitet `LiveWardrobeRepository` mit SwiftData, in Vorschauen und Tests `InMemoryWardrobeRepository`. Kein Bildschirm greift direkt auf die Datenbank zu (#141). Wetter, Kalender, Fotos und Einstellungen laufen über eigene Dienste und Stores: `WeatherService`/`BrightSkyClient`, `CalendarService`, `ImageStore`, `ColorProfileStore`, `TodayStore` ([stack-abweichung.md](stack-abweichung.md)).
- **Geprüft durch:** `ArchitectureTests` (liest den Quelltext; schlägt fehl, wenn eine Datei unter `Vestire/Features` `@Query`, `modelContext` oder `ModelContext` benutzt), `WardrobeRepositoryTests` (jede Operation in beiden Versionen, fehlgeschlagenes Speichern, Löschen eines geöffneten Teils), `WardrobeStoreTests`, `ImageStoreTests`, `WeatherTests`, `CalendarTests`, `ColorProfileStoreTests`, `TodayStoreTests`.

### P5 Lade-, Fehler- und Leerzustände sind sichtbar. Fehler werden verständlich angezeigt.

- **Erfüllt durch:** Zustände je Screen in [zustaende-und-validierung.md](zustaende-und-validierung.md) und [datenaktualisierung.md](datenaktualisierung.md); Bilder `docs/screenshots/beleg/wetter-*.jpg`, `daten-nicht-lesbar-*.jpg`, Komponenten-Zustände in [komponenten.md](komponenten.md).
- **Geprüft durch:** `HeuteUITests.testStaleAndMissingWeather`, `PrivacyUITests.testDamagedStoreCanBeRecovered`, `StatistikUITests.testEmptyStateThenStatistics`, `WardrobeUITests.testSearchAndFilter` (keine Treffer), `KomponentenUITests.testStatesAreSpokenAndBlockTaps`, `WeatherFreshnessTests` in `WeatherTests.swift`.

### P6 Eingaben werden geprüft. Ungültige Eingaben erhalten eine klare Meldung.

- **Erfüllt durch:** `ItemValidation` (VestireCore) für Name, Kategorie, Saisons, Marke, Größe; Ortssuche in `PlaceQuery`; Meldungen direkt am Feld ([zustaende-und-validierung.md](zustaende-und-validierung.md)).
- **Geprüft durch:** `ItemValidationTests` (5), `PlaceQueryTests`, `WardrobeUITests.testAddItemManually` (Speichern bleibt ohne Pflichtangaben deaktiviert).

### P7 Tests: mindestens drei Unit-Tests für die Logik und ein Widget-Test für einen Bildschirm.

- **Erfüllt durch:** 532 Unit-Tests (Swift Testing: VestireCore 368, VestireServices 150, DesignSystem 14) und 76 UI-Tests über Bildschirme (XCUITest, Entsprechung des Widget-Tests, siehe [stack-abweichung.md](stack-abweichung.md)); Zuordnung zu den Anforderungen in [testmatrix.md](testmatrix.md).
- **Geprüft durch:** CI-Lauf [52154947485](https://github.com/AjS04/vestire/actions/runs/52154947485) auf `4a03bf0` (`main` nach rc6) mit allen 532 Unit-Tests, grün. Voller UI-Lauf [52079031984](https://github.com/AjS04/vestire/actions/runs/52079031984) auf `2594948` (rc6), grün: 74 der 76 UI-Tests bestanden, 2 übersprungen, 11 davon liefen noch einmal mit erhöhtem Kontrast ([release-kandidat.md](release-kandidat.md)). CI läuft bei jedem PR.

### P8 Git: ein Repository mit Feature-Branches, aussagekräftigen Commits und mindestens einem Merge.

- **Erfüllt durch:** ein Branch je Issue, PR nach `main`, „Closes #…“ im PR; Zahlen und Beispiele unten.
- **Geprüft durch:** `git log`, `gh pr list` (unten).

### P9 Die App entspricht dem Figma-Design.

- **Erfüllt durch:** Tokens und Komponenten aus „Components v2“ im DesignSystem ([komponenten.md](komponenten.md)); jeder Screen in Hell und Dunkel mit Figma verglichen, Abweichungen mit Grund in [abweichungen.md](abweichungen.md), frühere Durchgänge in `docs/design-qa.md`; Gegenüberstellungen in `docs/screenshots/beleg/screens/` und `docs/figma-reference/`.
- **Geprüft durch:** Sichtvergleich (Issue #92, PR #93); `ContrastTests` und `TypographyTests` prüfen die Token-Werte.

## P1: Navigationskarte

Aus dem Code abgeleitet (`NavigationLink`, `navigationDestination`, `.sheet`, `.fullScreenCover`, Ablaufphasen). Durchgezogene Pfeile: Push im `NavigationStack`; gestrichelte: Sheet oder Vollbild.

```mermaid
flowchart TB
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
        K[Kleiderschrank]
        H[Heute]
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
        PROC --> UNR[Foto lässt sich nicht laden]
        UNR -- nächstes Foto --> PROC
        SRC --> FORM
        FORM --> SAVED[Ein Liebling mehr.]
        SAVED -- nächstes Foto --> PROC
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

Gezählt am 27.12.2026 auf `origin/main` (`49253ba`):

| Größe | Wert | Befehl |
|---|---|---|
| Zusammengeführte Pull Requests | 88 (keiner geschlossen ohne Merge, keiner offen) | `gh pr list --state merged` |
| Merge-Commits auf `main` | 88 | `git log --first-parent --merges origin/main` |
| Branches in diesen Merges | 88: 36 `feature/`, 18 `docs/`, 18 `fix/`, 6 `test/`, 4 `feat/`, 3 `ci/`, 1 `chore/`, 1 `refactor/`, 1 `setup/` | Branchnamen aus den Merge-Commits |
| Commits auf `main` insgesamt | 263 | `git rev-list --count origin/main` |
| Commits direkt auf `main` | 3, alle am 23.11.2026 vor dem ersten PR (Projektgrundlage, Issue-Skript, Design-Doku) | `git log --first-parent --no-merges origin/main` |
| Issues | 79, alle geschlossen; #31 als „nicht geplant“ | `gh issue list --state all` |

Beispiele für Commit-Nachrichten (Englisch, Imperativ, Begründung im Text, Issue-Verweis):

- `f641766` „Audit every screen at the largest text and with increased contrast, fix the findings“ – Text nennt die gefundenen Fehler, „Closes #90“.
- `5d05c15` „Run the file protection tests only where the system stores the level“
- `1e6aad7` „Share an outfit as a picture, without names unless switched on“ – „Closes #30“.

Regeln: [CONTRIBUTING.md](../../CONTRIBUTING.md), Abschnitt „Workflow“ in `docs/status.md`. Wer was beigetragen hat: [beitraege.md](beitraege.md).
