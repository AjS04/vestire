# Architektur (D1)

Stand: Komponenten und Entscheidungen 24.12.2026, Commit `10a6e5f`; Risiken und Rückverfolgung 18.12.2026, Commit `45afe62` (Tag `v1.0.0-rc1`). Jeder Pfeil im Diagramm entspricht einem `import` oder einem Aufruf im Code; geprüft mit `Package.swift`, `project.yml` und `grep "^import"` je Modul.

## Komponenten

```mermaid
flowchart TB
    subgraph App["App-Target Vestire/ (Features)"]
        A["App/<br/>Start: öffnet die Datenbank, erzeugt Dependencies"]
        V["Views<br/>Onboarding · Heute · Kleiderschrank · Entdecken · Profil"]
        M["View-Models (@Observable)"]
    end
    DS["DesignSystem<br/>Farb- und Schrift-Tokens, Komponenten, Share-Karte"]
    Core["VestireCore<br/>SwiftData-Modelle, OutfitEngine, Regeln, Validierung"]
    subgraph Svc["VestireServices"]
        R["WardrobeRepository<br/>LiveWardrobeRepository · InMemoryWardrobeRepository"]
        S["Stores, Wetter, Kalender, Bilder, Vision, Löschen"]
    end

    A --> V
    V -->|"liest Zustand, ruft Methoden auf"| M
    V --> DS
    V --> Core
    V -->|"Fotos anzeigen, Kamera, Typen"| S
    M --> Core
    M -->|"Kleidung, Trageeinträge"| R
    M --> S
    A --> R
    R --> S
    Svc --> Core

    A -->|"nur öffnen und löschen"| SD[(SwiftData)]
    Core --> SD
    R --> SD
    S --> SD
    V --> PH[PhotosUI · AVFoundation-Vorschau · Charts]
    S --> VI[Vision · CoreImage]
    S --> EK[EventKit]
    S --> CL[CoreLocation · MapKit-Ortssuche]
    S --> AV[AVFoundation-Kamera]
    S --> FS[(Dateisystem<br/>Application Support)]
    S --> BS{{Bright Sky API<br/>api.brightsky.dev}}
```

| Pfeil | Beleg im Code |
|---|---|
| App → DesignSystem, VestireCore, VestireServices | `project.yml` (`dependencies` des Targets Vestire); `import` in 70, 66 und 41 Dateien |
| VestireServices → VestireCore | `Packages/VestireServices/Package.swift` (`.package(path: "../VestireCore")`) |
| DesignSystem, VestireCore → keine anderen Pakete | Beide `Package.swift` ohne `dependencies`; DesignSystem importiert nur SwiftUI, UIKit, Foundation |
| Views → View-Models | z. B. `HeuteView` → `HeuteModel`; `Dependencies` mit dem Repository und den geteilten Modellen kommt aus `App/VestireApp.swift:13` |
| Views → Dienste | keine Kleidungs- oder Tragedaten: z. B. `Features/Kleiderschrank/ItemImage.swift` (Foto über `ImageStore`), `SelfieView.swift` (`SelfieCamera`), `WeatherCard.swift` (`WeatherStatus`) |
| View-Models → WardrobeRepository | `Features/Shared/Dependencies.swift` (`wardrobe: any WardrobeRepository`); einziger Weg der Oberfläche zu Kleidungsstücken und Trageeinträgen (geprüft in `ArchitectureTests`) |
| App/ → SwiftData | nur Start und „Alle App-Daten löschen“: `ModelContainer` in `App/AppSession.swift:24–33`; `App/UITestEnvironment.swift` legt Testdaten an (DEBUG). Unter `Features/` importiert keine Datei SwiftData |
| VestireCore → SwiftData | `@Model` in `Models/ClothingItem.swift`, `Models/Outfit.swift`; Zählungen in `Wear/WearTracker.swift`, `Wear/ItemStats.swift` |
| VestireServices → SwiftData | `LiveWardrobeRepository.swift` (lesen, nach jeder Änderung neu), `WardrobeStore.swift` (Anlegen, Ändern, Archivieren, Löschen mit Foto) |
| App → PhotosUI, AVFoundation, Charts | `AddItemFlowView.swift`, `SelfieView.swift` (Kameravorschau), `WeeklyChart.swift` |
| VestireServices → Vision | `Cutout/CutoutService.swift`, `Selfie/ColorAnalysisService.swift`, `Analysis/ItemAnalysisService.swift` |
| VestireServices → EventKit | nur `Calendar/CalendarService.swift` (geprüft in `PrivacyAuditTests`) |
| VestireServices → CoreLocation, MapKit | nur `Weather/LocationProvider.swift` |
| VestireServices → AVFoundation | `Selfie/SelfieCamera.swift`, `Camera/CameraAccess.swift` |
| VestireServices → Dateisystem | `ImageStore.swift`, `Privacy/StorageLocations.swift`, `Privacy/DataEraser.swift` |
| VestireServices → Bright Sky | `Weather/BrightSkyClient.swift` (`URLSession`, ephemere Konfiguration); einziger Netzaufruf (`PrivacyAuditTests` „Only Bright Sky is called over the network“) |

Die Abhängigkeitsregel (Features → DesignSystem / Core / Services, Services → Core, Core ohne andere Pakete) steht in `CLAUDE.md` und folgt aus den `Package.swift`-Dateien: Ein Verstoß würde nicht bauen.

## Entscheidungen

| Thema | Entscheidung | Grund | Nachweis |
|---|---|---|---|
| Stack | Swift 6, SwiftUI, iOS 26 statt Flutter + Riverpod | Genehmigte Abweichung vom 15.12.2026; Vision, EventKit und SwiftData sind ohne Brücke nutzbar | [stack-abweichung.md](stack-abweichung.md) |
| Zustand | Je Bildschirm mit Daten ein `@Observable`-View-Model; geteilte Modelle (`WeatherModel`, `ColorProfileModel`, `TodayModel`, `CalendarModel`) und das Repository stehen in `Dependencies` | Ersatz für Riverpod-Provider; Views zeigen nur an, Regeln liegen testbar in VestireCore | `Vestire/Features/Shared/Dependencies.swift`, `Vestire/App/VestireApp.swift:13`, [stack-abweichung.md](stack-abweichung.md) |
| Datenzugriff (seit rc5) | Protokoll `WardrobeRepository` zwischen Oberfläche und Datenbank statt `@Query` in den Views | P4 verlangt es; ein Ort für alle Änderungen, bei einem Fehler bleibt nichts halb gespeichert, Vorschauen und Tests laufen im Speicher (#141) | `WardrobeRepository.swift`, `WardrobeRepositoryTests`, `ArchitectureTests` |
| Datenquellen | SwiftData lokal (Kleidung, Outfits, Tragen), Fotos als Dateien, Einstellungen in `UserDefaults`; Wetter von Bright Sky; Termine nur lesend über EventKit | Alles bleibt auf dem Gerät; SwiftData speichert nur den Dateinamen des Fotos | `ImageStore.swift`, `AppDefaults.swift`, [datenerhebung.md](datenerhebung.md) |
| Kein Backend | Kein Server, kein Konto, kein Abgleich | Datenschutz (O2); keine Kosten und keine Ausfälle eines Servers | `PrivacyAuditTests` (nur Bright Sky im Netz) |
| Keine Analyse | Keine Analyse- oder Tracking-SDKs (R10) | Keine Daten an Dritte | `PrivacyAuditTests` „No third-party packages (R10)“, `PrivacyInfo.xcprivacy` ohne Tracking |
| Outfit-Logik | `OutfitEngine` als reine Funktion ohne Ein- und Ausgabe | Ohne Simulator testbar; gleiche Eingabe gibt gleiches Ergebnis | `Packages/VestireCore/Sources/VestireCore/Engine/OutfitEngine.swift`, `OutfitEngineTests` |
| Outfit-Bewertung (seit rc5) | Temperatur bestimmt, welche Teile möglich sind; die Jahreszeit ist nur eine Vorliebe. Punkte für Jahreszeit, Farbprofil (gedeckelt), ruhige Farben und wetterfeste Schuhe, Abzug für kürzlich Getragenes und für Teile, die laut ihren Details zu luftig oder zu warm sind (#151). Fast gleich gute Outfits wechseln sich pro Tag ab; zuerst kommen die mit einem Teil, das 28 Tage nicht getragen wurde, damit jedes Teil drankommt (#150). Ganz am Ende kommt höchstens ein passendes Accessoire dazu, ohne die Auswahl zu ändern (#152). Der erste Vorschlag des Tages bleibt, bei neuem Wetter ändert sich nur die Jacke | Weniger Wiederholung; gemessen über 14 und 28 Tage vor und nach der Änderung (#129, #150, #151, #152) | [engine-analyse.md](engine-analyse.md), `ScoringRulesTests`, `KeptOutfitTests`, `AccessoryTests`, `EngineAnalysisTests` |

## Risiken

Wahrscheinlichkeit und Auswirkung: niedrig / mittel / hoch.

| Risiko | Wahrscheinlichkeit | Auswirkung | Maßnahme | Stand |
|---|---|---|---|---|
| Kategorie-Erkennung schwach: Visions Klassifikator kennt keine Röcke, Hemden/T-Shirts, schlichten Kleider, Shorts, Tanktops | hoch | mittel | Ohne sichere Erkennung keine Vorauswahl; „Speichern“ wartet auf die eigene Wahl; Tabelle per Test mit den Labels abgeglichen, die Vision liefern kann (`ItemAnalysisServiceTests`) | bekannt, [bekannte-fehler.md](bekannte-fehler.md) |
| Vision (Freistellen, Gesicht) läuft nur auf dem Gerät, im Simulator nicht | sicher (Simulator) | mittel | Fehlerscreen K-02 mit „Ohne Freistellen speichern“; Test auf dem Mac mit `VESTIRE_VISION_TESTS=1`; Gerätetests | auf dem iPhone mit rc2 geprüft (T3, T7, 20.12.2026); für die aktuelle Version offen (`docs/status.md`) |
| Selfie-Schwellenwerte nicht mit echten Selfies abgestimmt | mittel | mittel | Fragebogen als Alternative, „Passt das zu dir?“, Kennzeichnung „KI-generiert · illustrativ“ | offen, Gerätetest |
| UI-Test `testEmptyWardrobeAndAddItem` einmal fehlgeschlagen, Ursache unbekannt | niedrig | niedrig | Wiederholungen und Lasttests ohne Fehler, siehe [bekannte-fehler.md](bekannte-fehler.md) | beobachten |
| GitHub hat zeitweise keinen macOS-Runner; Läufe enden ohne Schritt | mittel | niedrig | Lauf neu starten (`gh run rerun`); Smoke-Tests lokal | wiederkehrend |
| Bedienungshilfen-Prüfung von iOS überschreitet ihre Zeitgrenze | niedrig | niedrig | Kontrast bei größter Schrift ausgelassen (normal in allen Modi geprüft), Prüfungen nicht parallel zu Builds | umgangen; im rc1-Lauf alle Prüfungen grün |
| Kleiderschrank, Fotos und Farbprofil liegen im iCloud-Backup von iOS | sicher, wenn Backup an | mittel | In der App genannt (R9a, `PrivacyCopy.swift`); Dateischutz `completeFileProtection` | bewusst so, [sicherheit-datenschutz.md](sicherheit-datenschutz.md) |
| Bright Sky nicht erreichbar | mittel | niedrig | Zustände „veraltet“ und „Wetter nicht verfügbar“ mit erneutem Versuch; Outfit kommt auch ohne Wetter | [datenaktualisierung.md](datenaktualisierung.md) |

## Rückverfolgung Backlog → Code → Test

Erzeugt aus GitHub (`gh issue list`, `gh pr list` mit „Closes #…“) und `testmatrix.md`. Unit-Tests: Anzahl; die Namen stehen in [testmatrix.md](testmatrix.md).

| Issue | Anforderung | Prio | PR | Unit-Tests | UI-Tests |
|---|---|---|---|---|---|
| #1 | A-01 | Muss | #49 | 7 | `JourneyUITests.testCriticalJourney`, `OnboardingUITests.testCloseEarlyKeepsTheLocationUnasked` und 2 weitere |
| #2 | A-02 | Muss | #50 | 27 | `SelfieUITests.testSelfiePath` |
| #3 | A-03 | Muss | #49 | 4 | `JourneyUITests.testCriticalJourney`, `OnboardingUITests.testQuestionnairePath` |
| #4 | A-04 | Muss | #50 | 3 | `SelfieUITests.testCameraDenied` |
| #5 | A-05 | Soll | #50 | 1 | `SelfieUITests.testInterruptedAnalysis` |
| #6 | A-06 | Muss | #49 | 15 | `JourneyUITests.testCriticalJourney`, `OnboardingUITests.testQuestionnairePath` |
| #7 | A-07 | Soll | #49 | 5 | `OnboardingUITests.testQuestionnairePath` |
| #8 | H-01 | Muss | #37 | 34 | `HeuteUITests.testWearOutfitAndUndo`, `JourneyUITests.testCriticalJourney` |
| #9 | H-02 | Muss | #57 | 31 | `OutfitUITests.testChooseOtherOutfit`, `OutfitUITests.testOutfitDetailFromHeute` und 1 weitere |
| #10 | H-03 | Muss | #40 | 13 | `HeuteUITests.testWearOutfitAndUndo`, `JourneyUITests.testCriticalJourney` und 1 weitere |
| #11 | H-04 | Muss | #54 | 1 | `HeuteUITests.testColorProfilePrompt` |
| #12 | H-05 | Soll | #57 | 15 | `OutfitUITests.testOutfitDetailFromHeute`, `OutfitUITests.testWearFromItemDetail` |
| #13 | K-01 | Muss | #41 | 22 | `WardrobeUITests.testAddItemWithPhoto` |
| #14 | K-02 | Muss | #41 | 21 | `WardrobeUITests.testReplacePhotoAndDeleteFromArchive` |
| #15 | K-03 | Muss | #42 | 32 | `JourneyUITests.testCriticalJourney`, `WardrobeUITests.testAddItemManually` und 1 weitere |
| #16 | K-04 | Soll | #42 | 1 | `WardrobeUITests.testAddItemManually`, `WardrobeUITests.testAddItemWithPhoto` |
| #17 | K-05 | Muss | #36 | 14 | `WardrobeUITests.testSearchAndFilter` |
| #18 | K-06 | Muss | #36 | 4 | `WardrobeUITests.testAddItemManually` |
| #19 | K-07 | Muss | #56 | 20 | `OutfitUITests.testWearFromItemDetail`, `WardrobeUITests.testDeleteItemThatIsOpenOnHeute` und 2 weitere |
| #20 | K-08 | Muss | #56 | 11 | `WardrobeUITests.testFullItemCycle`, `WardrobeUITests.testReplacePhotoAndDeleteFromArchive` und 1 weitere |
| #21 | K-09 | Muss | #56 | 13 | `WardrobeUITests.testArchiveAndUndo`, `WardrobeUITests.testDeleteItemThatIsOpenOnHeute` und 4 weitere |
| #22 | E-01 | Soll | #63 | 15 | `EntdeckenUITests.testTooFewItemsAndNewOutfit`, `EntdeckenUITests.testWearColorIdea` und 1 weitere |
| #23 | E-02 | Soll | #62 | 16 | `StatistikUITests.testCombineAgainAfterWearing`, `StatistikUITests.testEmptyStateThenStatistics` und 3 weitere |
| #24 | E-03 | Soll | #62 | 16 | `StatistikUITests.testEmptyStateThenStatistics` |
| #25 | P-01 | Muss | #59 | 17 | `JourneyUITests.testCriticalJourney`, `PrivacyUITests.testDamagedStoreCanBeRecovered` und 2 weitere |
| #26 | P-02 | Muss | #59 | 15 | `PrivacyUITests.testSameStatusEverywhere` |
| #27 | P-03 | Soll | #39 | 48 | `HeuteUITests.testStaleAndMissingWeather`, `OnboardingUITests.testCloseEarlyKeepsTheLocationUnasked` und 1 weitere |
| #28 | P-04 | Soll | #65 | 21 | `KalenderUITests.testConnectShowsEventsOnHeute`, `KalenderUITests.testRefusedLeadsToNoAccessAndHeuteWorks` und 1 weitere |
| #29 | P-05 | Soll | #61 | 13 | `AppearanceUITests.testChoiceAppliesAndPersists`, `AppearanceUITests.testSystemFollowsIPhone` |
| #30 | P-06 | Kann | #94 | 4 | `OutfitUITests.testShareOutfit` |
| #31 | P-07 | Kann | – (nicht umgesetzt, „Won’t“) | 0 | – |
| #32 | Q-01 | Muss | #61 | 10 | `AccessibilityLargeTextUITests.testEmptyWardrobeAndAddItem`, `AccessibilityLargeTextUITests.testEntdecken` und 19 weitere |
| #33 | Q-02 | Muss | #54 | 7 | `PrivacyUITests.testDamagedStoreCanBeRecovered`, `WardrobeUITests.testAddItemManually` |
| #34 | Q-03 | Soll | #56 | 21 | `HeuteUITests.testWearOutfitAndUndo`, `JourneyUITests.testCriticalJourney` und 1 weitere |

**Issues ohne eigene Anforderungs-ID** (Beleg-Aufgaben und Fehlerbehebungen). Seit dem 18.12.2026 nennt jedes dieser Issues am Ende seiner Beschreibung die Anforderung, zu der es gehört, oder trägt das Label `technische-grundlage`:

| Issue | Titel | PR | Anforderung |
|---|---|---|---|
| #66 | [Beleg] Stack-Abweichung dokumentieren und Views auf Logik prüfen | #72 | Q-03 |
| #67 | [Beleg D3] Wetter: Zustand „veraltet“ und Aktualisierungsstrategie | #73 | P-03 |
| #68 | [Beleg P5/P6] Zustände und Eingabevalidierung prüfen | #74 | K-03, K-08, P-03 |
| #69 | [Beleg D4] Datenerhebung je Gerätefunktion dokumentieren | #75 | P-02 |
| #70 | [Beleg V2] Testmatrix aus den Anforderungen | #76 | Q-03 |
| #71 | [Beleg] Abgabe vorbereiten: README, Repo-Hygiene, Quellen und KI, Beiträge | #77 | `technische-grundlage`: Abgabe vorbereiten (README, Quellen, Beiträge) – Prozess, keine Produktanforderung |
| #78 | Onboarding: ✕ on step 01 leads to an unexplained location prompt | #79 | A-01, P-03 |
| #80 | App quits when the stored data can't be opened | #81 | Q-02 |
| #82 | Andere Outfits: move the options assembly out of the view | #83 | H-02 |
| #84 | Component states Standard, Laden, Fehler, Deaktiviert (G3, P9) | #85 | `technische-grundlage`: Komponenten-Zustände im DesignSystem (Beleg G3/P9) – Querschnitt für alle Screens |
| #86 | CRUD audit: full item cycle test, crash when an open item is deleted (P2) | #87 | K-07, K-08, K-09 |
| #88 | Security and privacy check: file protection, logs, privacy manifest (V2) | #89 | P-01, P-02, Q-02 |
| #90 | Accessibility: audits in all display modes, findings fixed (V2) | #91 | Q-01, P-05 |
| #92 | Compare every screen with Figma: fix small deviations, justify the rest | #93 | `technische-grundlage`: Vergleich mit Figma (Beleg P9) – betrifft alle Screens |
| #95 | Release candidate v1.0.0-rc1 (Beleg V1) | #96 | `technische-grundlage`: Release Candidate v1.0.0-rc1 (Beleg V1) – Prozess, keine Produktanforderung |

**Kategorie „technische-grundlage“:** Arbeit, die keine Funktion für Nutzerinnen ist, sondern das Projekt trägt: Beleg-Nachweise und Abgabe (#71, #95), das DesignSystem mit seinen Zuständen (#84) und der Vergleich mit Figma (#92). Sie gilt für alle Screens zugleich, deshalb passt keine einzelne Anforderungs-ID.

**PRs ohne Issue:** #35, #38, #43, #44, #45, #46, #47, #48, #51, #52, #53, #55, #58, #60, #64. Die meisten entstanden, bevor der Ablauf „ein Issue je Änderung“ galt: Projekt und CI aufsetzen (#35), Status- und Teamdateien (#38, #53), Spezifikationen aus Figma (#43, #47, #55) und der Designdurchgang über viele Screens zugleich (#44, #45, #46). Die übrigen sind kleine Korrekturen oder Nachträge, die sich aus einer laufenden Arbeit ergaben: Entscheidungen zum Onboarding (#51), Farbklassifikation (#52), Regenvorhersage (#48), Aufteilung der UI-Tests (#58), Wortlaut von P-02 (#60), Befunde des nächtlichen Laufs (#64). Zusätzlich drei Commits direkt auf `main` vom 23.11.2026, vor dem ersten PR (Projektgrundlage, Issue-Skript, Design-Doku).

**Lücken geschlossen (18.12.2026):** K-01 und K-05 haben jetzt UI-Tests (`WardrobeUITests.testAddItemWithPhoto`, `testSearchAndFilter`), A-04 und K-04 Unit-Tests (`SelfieEntryTests`, „Undo right after saving …“ in `WardrobeStoreTests`). Kamera und Freistellung bleiben Gerätetest. P-07 ist nicht umgesetzt (siehe „Nicht-Ziele in v1“ in `docs/anforderungen.md`).
