# Vestire

**Mehr du. Weniger Grübeln.**

Vestire ist eine iOS-App, die aus dem eigenen Kleiderschrank täglich passende Outfits empfiehlt – abgestimmt auf persönliche Farbtypanalyse, Wetter und Termine.

Hochschulprojekt „Kleiderempfehler“ · Hochschule Zittau/Görlitz · Wintersemester 2026/27

---

## Inhalt

- [Funktionsumfang v1](#funktionsumfang-v1)
- [Technik](#technik)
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
- **TelemetryDeck** – datensparsame Nutzungsstatistik
- **XCTest** – Tests für Outfitlogik und Hauptpfad

## Projektstruktur

```
vestire/
├── Vestire/                 # Xcode-Projekt (folgt in Phase „Pattern“)
├── docs/
│   ├── anforderungen.md     # alle Anforderungen als User Stories
│   ├── design.md            # Figma, Farbpalette, Designregeln
│   └── zeitplan.md          # Phasen und Meilensteine
├── scripts/
│   └── create_issues.py     # legt Labels und Issues aus docs/anforderungen an
└── .github/                 # Issue- und Pull-Request-Vorlagen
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
- 36 Screens: Hauptpfad und Sonderfälle/Fehlerzustände je Modul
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

- Verarbeitung auf dem Gerät; Selfies werden nicht hochgeladen und vom iCloud-Backup ausgeschlossen.
- Einwilligung vor dem ersten Selfie (DSGVO), Datenschutz-Folgenabschätzung, Löschfunktion, festgelegte Aufbewahrungsfrist.
- EU AI Act: Farbanalyse ist als KI-generiert und illustrativ gekennzeichnet (Art. 50); keine Ableitung von Ethnie (Art. 5).

## Team

| Name | Rolle |
|---|---|
| Sandeep | Produkt, iOS |
| _Teammitglied 2_ | _eintragen_ |
| _Teammitglied 3_ | _eintragen_ |
