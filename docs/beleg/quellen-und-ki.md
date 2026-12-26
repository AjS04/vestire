# Quellen und KI-Werkzeuge

Stand: 15.12.2026. Alles hier ist am Repository geprüft; Stellen, die sich dort nicht belegen lassen, sind als **offen** markiert.

## Kurzbeschreibung

> _Vom Team zu ergänzen: wie und wofür KI im Projekt eingesetzt wurde, wo ihre Ergebnisse geprüft und geändert wurden und was bewusst ohne KI entstand._

## Daten und Dienste

| Quelle | Wofür | Beleg im Code |
|---|---|---|
| Deutscher Wetterdienst (DWD) über die **Bright Sky API** (`https://api.brightsky.dev`, frei, ohne API-Key) | Aktuelles Wetter (`/current_weather`) und Vorhersage für Regen später am Tag (`/weather`) | `Weather/BrightSkyClient.swift`; in der App genannt unter Profil → Wetter („beim Deutschen Wetterdienst (über Bright Sky)“) |
| Apple **MapKit** (`MKGeocodingRequest`) | Ortssuche, wenn man den Ort selbst wählt | `Weather/LocationProvider.swift` |

## Apple-Frameworks (keine Pakete von Drittanbietern)

Die drei Swift-Pakete hängen nur voneinander ab (`Package.swift`). Genutzt werden: SwiftUI, SwiftData, Observation, Charts, Vision (`VNGenerateForegroundInstanceMaskRequest` zum Freistellen, `VNClassifyImageRequest` für Kategorie-Vorschläge, `VNDetectFaceRectanglesRequest` und `VNDetectFaceLandmarksRequest` für die Farbanalyse), AVFoundation, PhotosUI, CoreLocation, MapKit, EventKit, CoreImage, ImageIO.

## Fachliche Grundlagen

- **Farbumrechnung:** sRGB → lineares RGB → XYZ (D65) → CIELAB nach den Standardformeln, ohne Bibliothek (`ColorProfile/Selfie/LabColor.swift`).
- **Farbtypen:** vier Typen (Warmer Frühling, Kühler Sommer, Warmer Herbst, Klarer Winter), in der App als illustrative KI-Einschätzung gekennzeichnet, nicht als wissenschaftliche Aussage (`ColorType.swift`, Einwilligungstext).
- **Offen:** Die Literatur zur Farbtypberatung und die Herkunft der Schwellenwerte (`SelfieThresholds`) sind im Repository nicht belegt. Vom Team zu ergänzen.

## Icons, Schrift und Fremdcode

- **Icons in der App:** ausschließlich SF Symbols von Apple (`Image(systemName:)`, `systemImage:`, rund 120 Stellen), außer dem App-Icon keine eigenen oder fremden Icon-Dateien. Apples Lizenz erlaubt SF Symbols in Apps für Apple-Plattformen.
- **Schrift:** Systemschrift von iOS (`Font.system`), keine Schriftdateien im Projekt.
- **App-Icon:** eigener Entwurf, mit Claude entworfen, keine externe Quelle. Die SVGs und das Skript für die PNGs liegen in `design/app-icon/`.
- **Fremdcode:** keine Pakete von Drittanbietern, und im Code ist keine übernommene Quelle vermerkt.

## Bilder

- **Testporträts** (`sample-portrait-*.jpg`, `portrait-deep.jpg`): mit `scripts/generate_test_portraits.swift` aus einfachen Formen gezeichnet, keine echten Personen.
- **Offen:** `sample-garment.jpg` (Beispielfoto, nur in Debug-Builds und Tests): Die Herkunft ist im Repository nicht dokumentiert. Vom Team zu ergänzen (eigenes Foto oder Quelle und Lizenz).
- **Design:** eigene Figma-Datei (Seiten „Vestire v2“, „Vestire v2 · Dunkel“, „Components v2“).

## Werkzeuge

Xcode, XcodeGen (`project.yml`), Homebrew, GitHub (Issues, Pull Requests) und GitHub Actions (`.github/workflows/ci.yml`, `ui-tests.yml`, Runner `macos-26`), Swift Testing und XCUITest.

## KI-Werkzeuge

| Werkzeug | Wofür | Beleg |
|---|---|---|
| **Claude Code** (Anthropic), Modell Claude Opus 5.5 | Code, Tests, Dokumentation, Issues und Pull Requests nach den Regeln in `CLAUDE.md`; Abgleich mit dem Figma-Design über die Figma-Schnittstelle (MCP) | 58 von 97 Commits auf `main` tragen die Zeile `Co-Authored-By: Claude Opus 5.5` (Stand 15.12.2026); `CLAUDE.md` |
| **Claude (Chat)** | Planung, Spezifikation und Figma-Entwurf | Angabe des Teams; im Repository nicht nachweisbar |
| Codex, Gemini CLI | `AGENTS.md` und `GEMINI.md` verweisen auf `CLAUDE.md`, damit andere Agenten dieselben Regeln lesen | Kein Commit weist auf ihre Nutzung hin |

**KI in der App selbst:** keine generative KI und kein Sprachmodell. Die App nutzt die Bildanalyse von Apple Vision auf dem Gerät (siehe oben); die Outfit-Vorschläge sind feste Regeln (`OutfitEngine`, ohne Zufall und ohne Netz). Das Ergebnis der Farbanalyse ist als „KI-generiert · illustrativ“ gekennzeichnet.
