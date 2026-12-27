# Vestire

**Mehr du. Weniger Grübeln.**

Vestire ist eine iOS-App, die aus dem eigenen Kleiderschrank täglich passende Outfits empfiehlt – abgestimmt auf persönliche Farbtypanalyse, Wetter und Termine.

Hochschulprojekt „Kleiderempfehler“ · Hochschule Zittau/Görlitz · Wintersemester 2026/27

---

## Inhalt

- [Funktionsumfang v1](#funktionsumfang-v1)
- [Technik](#technik)
- [App starten](#app-starten)
- [Projektstruktur](#projektstruktur)
- [Aufgaben & Anforderungen](#aufgaben--anforderungen)
- [Design](#design)
- [Zeitplan](#zeitplan)
- [Arbeitsweise](#arbeitsweise)
- [Datenschutz & Recht](#datenschutz--recht)
- [Team](#team)

## Funktionsumfang v1

| Bereich | Enthalten in v1 | Später |
|---|---|---|
| Farbtyp | Selfie-Analyse auf dem Gerät (4 Farbtypen), Fragebogen als Alternative, „Passt das zu dir?“ | 12 Farbtypen, eigenes Create-ML-Modell |
| Heute | Regelbasiertes Tagesoutfit mit Begründung, Andere Outfits, „Getragen“ mit Rückgängig | Apple Foundation Models, Widget |
| Kleiderschrank | Foto mit Freistellung (Vision), Angaben, Suche/Filter, Bearbeiten, Archiv | iCloud-Sync |
| Entdecken | Kombinationen aus eigenen Teilen, Statistik der letzten 30 Tage | Social, Shopping |
| Kontext | Wetter (Bright Sky/DWD) und Kalender (EventKit), beide optional | – |
| Profil | Datenschutz, Daten löschen, Erscheinungsbild | Pro-Abo (StoreKit 2) |

**Bewusst nicht in v1:** Preise, Shopping, Login/Backend, Vergleich mit anderen Personen.

## Technik

- **Swift / SwiftUI**, Mindestversion **iOS 26**
- **SwiftData** – Daten bleiben lokal auf dem iPhone
- **Vision** – `VNGenerateForegroundInstanceMaskRequest` zum Freistellen
- **EventKit** – Kalender (nur Lesen, optional)
- **Bright Sky API** – Wetter des DWD (kostenlos, kein API-Key)
- **Keine Analyse- oder Tracking-SDKs** (Entscheidung R10 in `docs/design-specs.md`)
- **Swift Testing** – Tests für Outfitlogik und Dienste; XCUITest für den Hauptpfad
- **XcodeGen** – erzeugt das Xcode-Projekt aus `project.yml`

## App starten

**Voraussetzungen**

- Mac mit **Xcode 26** (getestet mit Xcode 26.6 in der CI; Xcode 27 baut das Projekt ebenfalls) und dem iOS-Simulator für **iOS 26** oder neuer
- [Homebrew](https://brew.sh) – das Startskript installiert damit **XcodeGen**
- Kein API-Key und kein Konto nötig: Bright Sky ist frei zugänglich, alle Daten bleiben auf dem Gerät

**Projekt erzeugen und öffnen**

```bash
git clone https://github.com/AjS04/vestire.git
cd vestire
./scripts/bootstrap.sh
```

Das Skript installiert XcodeGen, falls es fehlt, fragt einmal nach deiner Apple-Team-ID (Enter überspringt; für den Simulator ist keine nötig), erzeugt `Vestire.xcodeproj` aus `project.yml` und öffnet Xcode. `Vestire.xcodeproj` wird nicht eingecheckt – nach jedem `git pull` mit neuen Dateien einmal `xcodegen generate` ausführen.

**Im Simulator starten**

In Xcode das Schema **Vestire** und einen Simulator wählen (die Tests laufen auf dem **iPhone 17**), dann **⌘R**. Auf einem echten iPhone braucht es ein Team in *Signing & Capabilities*; Kamera und Freistellen (Vision) funktionieren nur dort.

**Tests**

```bash
swift test --package-path Packages/VestireCore       # Outfit-Logik, Modelle
swift test --package-path Packages/VestireServices   # Wetter, Kalender, Bilder, Datenschutz
swift test --package-path Packages/DesignSystem
```

In Xcode führt **⌘U** im Schema **Vestire** dieselben Unit-Tests aus. Die UI-Tests (XCUITest) laufen mit **⌘U** im Schema **VestireUITests** (alle, auf GitHub rund 80 Minuten) oder **VestireSmokeTests** (die wichtigsten Abläufe). Auf der Kommandozeile:

```bash
xcodebuild test -project Vestire.xcodeproj -scheme VestireUITests -destination 'platform=iOS Simulator,name=iPhone 17'
```

Welche Anforderung welcher Test abdeckt: [docs/beleg/testmatrix.md](docs/beleg/testmatrix.md).

## Projektstruktur

```
vestire/
├── project.yml              # XcodeGen-Spezifikation (Quelle des Xcode-Projekts)
├── Vestire/                 # App-Target: Features (Heute, Kleiderschrank, …)
├── Packages/
│   ├── DesignSystem/        # Farb-Tokens, Typografie, VButton, ReasonChip
│   ├── VestireCore/         # SwiftData-Modelle, OutfitEngine (+ Tests)
│   └── VestireServices/     # Kamera/Vision, Wetter, Kalender, Bildspeicher (+ Tests)
├── Config/                  # Build-Einstellungen (Local.xcconfig = persönliches Team, nicht eingecheckt)
├── docs/                    # Anforderungen, Design, Zeitplan
├── scripts/                 # bootstrap.sh, create_issues.py
├── CLAUDE.md                # Regeln für KI-Coding-Agenten
└── .github/                 # CI, Issue- und PR-Vorlagen
```

## Aufgaben & Anforderungen

Alle Anforderungen sind als **GitHub Issues** angelegt – je Anforderung ein Issue mit User Story, Akzeptanzkriterien und Priorität.

| Label | Bedeutung |
|---|---|
| `Muss` | Pflicht für v1 |
| `Soll` | Soll in v1, wird bei Zeitdruck verschoben |
| `Kann` | Nur, wenn Zeit bleibt |

Zusätzlich hat jedes Issue ein Modul-Label: `Einstieg & Farbanalyse`, `Heute`, `Kleiderschrank`, `Entdecken & Statistik`, `Profil & Datenschutz`, `Querschnitt`.

Übersicht aller Anforderungen: [docs/anforderungen.md](docs/anforderungen.md)

## Design

- Figma: [Vestire – Seite „Vestire v2“](https://www.figma.com/design/z1eEpZCqt8s9ExWdb9g64T/Vestire)
- 54 Screens je Darstellung (Hell und Dunkel), 3 davon nicht in v1: Hauptpfad und Sonderfälle/Fehlerzustände je Modul
- Farbpalette und Regeln: [docs/design.md](docs/design.md)

## Zeitplan

14 Wochen, **26. Oktober 2026 → 1. Februar 2027**, in fünf Phasen (GitHub-Meilensteine):
Sketch → Pattern → Stitch → Fitting → Runway. Details: [docs/zeitplan.md](docs/zeitplan.md)

## Arbeitsweise

- **Branches:** `main` ist immer lauffähig. Neue Arbeit in `feature/<issue-nr>-kurzname`, z. B. `feature/12-tagesoutfit`.
- **Commits:** kurz, im Imperativ, mit Issue-Nummer – z. B. `Tagesoutfit-Regeln für Regen ergänzen (#12)`.
- **Pull Requests:** mindestens ein Review durch ein anderes Teammitglied; `Closes #12` im Text schließt das Issue automatisch.
- **Definition of Done:** Akzeptanzkriterien erfüllt, Tests grün, Hell- und Dunkelmodus geprüft, VoiceOver-Labels gesetzt.

## Datenschutz & Recht

- Verarbeitung auf dem Gerät; ein Selfie liegt nur im Arbeitsspeicher und wird weder gespeichert noch hochgeladen. Gespeichert wird nur der Farbtyp.
- Einwilligung vor dem ersten Selfie (DSGVO), Löschfunktionen für das Farbprofil und für alle App-Daten, Aufbewahrung bis zum Löschen (auf dem Datenschutz-Screen genannt).
- Welche Gerätefunktion welche Daten erhebt: [docs/beleg/datenerhebung.md](docs/beleg/datenerhebung.md).
- Bekannte Fehler und Einschränkungen des Release Candidate: [docs/beleg/bekannte-fehler.md](docs/beleg/bekannte-fehler.md).
- EU AI Act: Farbanalyse ist als KI-generiert und illustrativ gekennzeichnet (Art. 50); keine Ableitung von Ethnie (Art. 5).

## Team

| Name | Rolle |
|---|---|
| Sandeep (@AjS04) | Lead: Heute, Outfit-Engine, Design-System, Integration |
| @Phxn-tom | Kleiderschrank, Entdecken & Statistik |
| @Jitvan25 | Profil & Datenschutz, Barrierefreiheit |

Wie wir zusammenarbeiten: [CONTRIBUTING.md](CONTRIBUTING.md)
