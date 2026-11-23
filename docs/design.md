# Design

**Figma:** [Vestire](https://www.figma.com/design/z1eEpZCqt8s9ExWdb9g64T/Vestire) – aktuelle Arbeitsseite **„Vestire v2“**

## Aufbau der Seite „Vestire v2“

Jeder Abschnitt hat zwei Reihen: **Hauptpfad** oben, **Sonderfälle & Fehlerzustände** unten.
Sonderfälle tragen die Nummer ihres Haupt-Screens mit Buchstaben (z. B. `Flow-16a` gehört zu `Flow-16`).

| Abschnitt | Hauptpfad | Sonderfälle |
|---|---|---|
| 01 · Einstieg & Heute | 01–09, 17 | 03a Fragebogen · 04a Kamera nicht erlaubt · 05a Analyse unterbrochen · 06a Passt das zu dir? · 07a Heute ohne Farbprofil · 09a Outfit teilen |
| 02 · Kleiderschrank | 10, 12–16 | 10a Leerer Schrank · 10b Keine Filtertreffer · 13a Freistellen fehlgeschlagen · 16a Archivieren bestätigen · 16b Archiv |
| 03 · Entdecken & Statistik | 18–20 | 20a Statistik leer |
| 04 · Profil & Datenschutz | 21–24 | 24a Kalender nicht erlaubt |

## Farbpalette (Figma-Variablen „Vestire v2 · Theme“)

Grundidee: Die Farbe kommt aus der Kleidung und dem Farbprofil – die Oberfläche bleibt ruhig. Warme Off-White-Neutrals, ein zurückhaltender Tintenblau-Akzent.

| Token | Hell | Dunkel | Verwendung |
|---|---|---|---|
| `surface/background` | `#F4F3EF` | `#141518` | Hintergrund |
| `surface/card` | `#FCFBF8` | `#1E1F23` | Karten, Listen |
| `surface/brand-subtle` | `#E4EAF4` | `#263248` | Chips, Hinweise, aktiver Tab |
| `surface/warm` | `#EEE7DA` | `#2B2823` | Wetterkarte |
| `text/primary` | `#1A1C20` | `#F4F3EF` | Text |
| `text/secondary` | `#5E6168` | `#A7AAB0` | Sekundärtext |
| `text/on-primary` | `#FFFFFF` | `#141518` | Text auf Primärbutton |
| `border/default` | `#E3E1DA` | `#2D2F34` | Linien |
| `action/primary` | `#2F4F86` | `#A9BCE0` | Primärbutton |
| `action/primary-pressed` | `#223B68` | `#8FA6CC` | gedrückt |
| `accent/line` | `#8FA6CC` | `#5B76A6` | Fortschritt, Diagramme |
| `status/positive` | `#3E7B5E` | `#7FB89A` | Erfolg |

Kontrast: Primärbutton Weiß auf `#2F4F86` ≈ 8 : 1 (WCAG AA erfüllt).

## Designregeln

- 8-pt-Raster, 16 pt (bzw. 24 pt) Seitenränder
- Eckenradien: Eingaben 12–16, Karten 24, Sheets 32, Chips vollständig rund
- Touch-Ziele mindestens 44 × 44 pt
- Schrift: SF Pro (System); Dynamic Type wird unterstützt
- App-Texte auf Deutsch, Du-Form, kurz und warm
