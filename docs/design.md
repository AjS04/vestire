# Design

**Figma:** [Vestire](https://www.figma.com/design/z1eEpZCqt8s9ExWdb9g64T/Vestire)

| Seite | Inhalt |
|---|---|
| **Vestire v2** | 56 Screens im Hellmodus, klickbarer Prototyp, Anmerkungen zu Bewegung und Haptik |
| **Vestire v2 · Dunkel** | dieselben 56 Screens im Dunkelmodus, klickbarer Prototyp |
| **Components v2** | 35 Komponenten (`Vestire/Button` … `Vestire/AppIcon`) in der neuen Palette, die meisten mit Varianten Hell/Dunkel |
| **G2 · Lo-Fi** | 8 Wireframes für den Usability-Test ([lofi-test.md](beleg/lofi-test.md)) |
| Archiv · Design System (v1), Archiv · Components (v1), Archiv · Light Mode (v1), Archiv · Dark Mode (v1), Archiv · Prototype Flows (v1) | ursprüngliche Fassung (nicht mehr bearbeiten) |

Von den 56 Screens sind 5 mit „(nicht in v1)“ markiert: 12.1 bis 12.3 und „Farbkarte teilen“ (06b und die Exportvorlage 06c, O4). Figma wurde am 25.12.2026 an die App angeglichen, das App-Icon kam am 27.12.2026 dazu, ein Nachtrag am 28.12.2026 (gespeicherte Version „Abgleich mit der App, Nachtrag (28.12.2026)“). Was noch abweicht, steht in [abweichungen.md](beleg/abweichungen.md).

In „Components v2“ kamen dabei `HarmonyCard`, `ItemTile · Accessoire` und `AppIcon` (Hell, Dunkel, Getönt) dazu, außerdem der Zustand „Pressed“ für `ClothingCard` und `OutfitCard`.

## Prototyp

Im Präsentationsmodus stehen je Seite 10 Flows zur Auswahl, jeder mit einem Startpunkt, passend zu den User Journeys des Testplans:
1 Einstieg → Farbprofil → Tagesoutfit · 1a Kamera nicht erlaubt · 1b Erststart (0 von 3 Teilen) · 1c Analyse unterbrochen · 1d Heute: Begründung & anderes Outfit · 2 Kleiderschrank erweitern (auch mehrere Teile) · 3 Farben & Garderobe entdecken · 3a Statistik leer · 3b Leerer Kleiderschrank · 4 Profil & Privatsphäre.
Alle Buttons, Listenzeilen, Tab-Leiste und Zurück/Schließen sind verlinkt; die Analyse springt nach 2 s weiter. „Teil bearbeiten“ und „Foto entfernen“ erreicht man über 16 → 14.2 → 14a, die Fotoserie über 13.1 → 14.3 → 15.1.

## Aufbau der Seite „Vestire v2“

Jeder Abschnitt hat zwei Reihen: **Hauptpfad** oben, **Sonderfälle & Fehlerzustände** darunter. In 01 folgt noch die Exportvorlage, in 02 die Reihe **Erweiterungen nach Interview P1**.
Sonderfälle tragen die Nummer ihres Haupt-Screens mit Buchstaben (z. B. `Flow-16a` gehört zu `Flow-16`).

| Abschnitt | Hauptpfad | Sonderfälle | Weitere Reihe |
|---|---|---|---|
| 01 · Einstieg & Heute | 01–09, 17, dazu 06.1 Andere Farben und 07.1 Warum dieses Outfit? | 03a Fragebogen · 04a Kamera nicht erlaubt · 05a Analyse unterbrochen · 06a Passt das zu dir? · 06b Farbkarte teilen · 07a Heute ohne Farbprofil · 07b Erststart 0 von 3 · 07c Erststart 2 von 3 · 09a Outfit teilen · 17.1 Outfitdetail ohne Accessoire | 06c Farbkarte (Exportvorlage) |
| 02 · Kleiderschrank | 10, 12–16, dazu 12.1–12.3 (nicht in v1) | 10a Leerer Schrank · 10b Keine Filtertreffer · 13a Freistellen fehlgeschlagen · 14a Foto entfernen · 16a Archivieren bestätigen · 16b Archiv | 10c Filter „Art“ · 13.1 Freistellen in der Fotoserie · 13b Foto lässt sich nicht laden · 13c Fotoserie beenden · 14.1 Details (Sheet) · 14.2 Teil bearbeiten · 14.3 Angaben in der Fotoserie · 15.1 Gespeichert in der Fotoserie · 16c Teil außerhalb der Palette |
| 03 · Entdecken & Statistik | 18–20 | 20a Statistik leer | – |
| 04 · Profil & Datenschutz | 21–24 | 24a Kalender nicht erlaubt | – |

## Farbpalette (Figma-Variablen „Vestire v2 · Theme“)

Grundidee: Die Farbe kommt aus der Kleidung und dem Farbprofil – die Oberfläche bleibt ruhig. Warme Off-White-Neutrals, ein zurückhaltender Tintenblau-Akzent.

| Token | Hell | Dunkel | Verwendung |
|---|---|---|---|
| `surface/background` | `#F4F3EF` | `#141518` | Hintergrund |
| `surface/card` | `#FCFBF8` | `#1E1F23` | Karten, Listen |
| `surface/brand-subtle` | `#E4EAF4` | `#263248` | Chips, Hinweise, aktiver Tab |
| `surface/warm` | `#EEE7DA` | `#2B2823` | Wetterkarte |
| `surface/button-secondary` | `#E4EAF4` | `#263248` | Sekundärbutton (nur im Code) |
| `surface/brand-pressed` | `#8FA6CC` | `#4A6391` | Sekundärbutton gedrückt (nur im Code) |
| `surface/track` | `#E3E1DA` | `#2D2F34` | leerer Teil von Fortschritt, Umschalter, deaktivierter Button (nur im Code) |
| `overlay/scrim` | `#1A1C20` 40 % | `#000000` 60 % | Abdunkelung hinter Dialogen (nur im Code) |
| `text/primary` | `#1A1C20` | `#F4F3EF` | Text |
| `text/secondary` | `#5E6168` | `#A7AAB0` | Sekundärtext |
| `text/on-primary` | `#FFFFFF` | `#141518` | Text auf Primärbutton |
| `border/default` | `#E3E1DA` | `#2D2F34` | Trennlinien, Umrandung von Karten und Farbflächen (nur Dekoration) |
| `border/control` | `#7F8188` | `#7C7F87` | Umrandung, an der man ein Bedienelement erkennt: Textfeld, Auswahlkreis, Grund-Chip, Icon-Button (nur im Code) |
| `action/primary` | `#2F4F86` | `#A9BCE0` | Primärbutton |
| `action/primary-pressed` | `#223B68` | `#8FA6CC` | gedrückt |
| `accent/line` | `#8FA6CC` | `#5B76A6` | Illustrationen, Diagramme (mit „Kontrast erhöhen“ in Hell `#6682B5`) |
| `status/positive` | `#3E7B5E` | `#7FB89A` | Erfolg |

Im Code stehen die Werte in `ColorToken.swift` (Package DesignSystem), Views nutzen `VColor`.

### Kontrast erhöhen

Ist in iOS „Kontrast erhöhen“ an, gelten für diese Tokens stärkere Werte. Alle anderen bleiben gleich.

| Token | Hell, erhöht | Dunkel, erhöht |
|---|---|---|
| `text/secondary` | `#3A3D43` | `#D3D5DA` |
| `border/default` | `#7C7E85` | `#8A8D95` |
| `border/control` | `#5E6168` | `#A7AAB0` |
| `surface/button-secondary` | `#C3D1EA` | `#3A4D72` |
| `surface/track` | `#D0CDC3` | `#3F4249` |

### Kontrastwerte (WCAG 2.1 AA, Q-01)

Mindestens 4,5 : 1 für Text, mindestens 3 : 1 für große Schrift (ab 24 pt oder ab 18,66 pt fett), Icons und Umrandungen von Bedienelementen. `ContrastTests` prüft alle Paare bei jedem Pull Request; ein neues Paar gehört dort in die Liste. Tabelle neu erzeugen: `CONTRAST_TABLE=1 swift test --package-path Packages/DesignSystem --filter printTable`.

| Paar | Mindestens | Hell | Dunkel | Hell, erhöht | Dunkel, erhöht |
|---|---|---|---|---|---|
| `text/primary` auf `surface/background` | 4.5 | 15.37 | 16.44 | 15.37 | 16.44 |
| `text/primary` auf `surface/card` | 4.5 | 16.49 | 14.83 | 16.49 | 14.83 |
| `text/primary` auf `surface/brand-subtle` | 4.5 | 14.12 | 11.59 | 14.12 | 11.59 |
| `text/primary` auf `surface/warm` | 4.5 | 13.87 | 13.22 | 13.87 | 13.22 |
| `text/primary` auf `surface/button-secondary` | 4.5 | 14.12 | 11.59 | 11.07 | 7.61 |
| `text/primary` auf `surface/brand-pressed` | 4.5 | 6.90 | 5.43 | 6.90 | 5.43 |
| `text/primary` auf `surface/track` | 4.5 | 13.04 | 12.06 | 10.73 | 9.06 |
| `text/secondary` auf `surface/background` | 4.5 | 5.59 | 7.84 | 9.81 | 12.43 |
| `text/secondary` auf `surface/card` | 4.5 | 5.99 | 7.07 | 10.52 | 11.21 |
| `text/secondary` auf `surface/brand-subtle` | 4.5 | 5.13 | 5.53 | 9.01 | 8.76 |
| `text/secondary` auf `surface/warm` | 4.5 | 5.04 | 6.31 | 8.86 | 10.00 |
| `text/secondary` auf `surface/track` | 4.5 | 4.74 | 5.75 | 6.85 | 6.85 |
| `action/primary` auf `surface/background` | 4.5 | 7.32 | 9.53 | 7.32 | 9.53 |
| `action/primary` auf `surface/card` | 4.5 | 7.85 | 8.59 | 7.85 | 8.59 |
| `action/primary` auf `surface/brand-subtle` | 4.5 | 6.73 | 6.71 | 6.73 | 6.71 |
| `action/primary` auf `surface/warm` | 4.5 | 6.61 | 7.66 | 6.61 | 7.66 |
| `text/on-primary` auf `action/primary` | 4.5 | 8.13 | 9.53 | 8.13 | 9.53 |
| `text/on-primary` auf `action/primary-pressed` | 4.5 | 11.09 | 7.39 | 11.09 | 7.39 |
| `status/positive` auf `surface/card` | 3 | 4.83 | 7.23 | 4.83 | 7.23 |
| `border/control` auf `surface/background` | 3 | 3.50 | 4.56 | 5.59 | 7.84 |
| `border/control` auf `surface/card` | 3 | 3.76 | 4.11 | 5.99 | 7.07 |
| `border/control` auf `surface/brand-subtle` | 3 | 3.22 | 3.21 | 5.13 | 5.53 |
| `border/control` auf `surface/warm` | 3 | 3.16 | 3.66 | 5.04 | 6.31 |
| `action/primary` auf `surface/track` | 3 | 6.21 | 6.99 | 5.11 | 5.25 |

`accent/line` erreicht in Hell nur etwa 2,2 : 1. In Diagrammen (#23) braucht es deshalb immer einen Wert als Text daneben.

## Designregeln

- 8-pt-Raster, 16 pt (bzw. 24 pt) Seitenränder
- Eckenradien: Eingaben 12–16, Karten 24, Sheets 32, Chips vollständig rund
- Touch-Ziele mindestens 44 × 44 pt
- Schrift: SF Pro (System); Dynamic Type wird unterstützt
- App-Texte auf Deutsch, Du-Form, kurz und warm
