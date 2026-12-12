# Design QA — app vs. Figma

_Checked on 11 Dec 2026, branch `fix/design-qa`, iPhone 17 Pro Simulator (iOS 27.2), Light, Dark and the largest accessibility text size._

- **Reference:** the 11 frame exports in `docs/figma-reference/` and the values in `docs/design-specs.md`.
- **Evidence:** `docs/screenshots/design-qa/` — one image per screen (Figma | App Light | App Dark) and four overviews at the largest text size (`xxxl-…`).
- **Severity:** High = wrong or broken, Medium = clearly visible, Low = minor.
- There are no dark reference exports, so Dark was checked for contrast and tokens, not compared frame by frame.

| Severity | Found | Fixed | Left |
|---|---|---|---|
| High | 4 | 4 | 0 |
| Medium | 29 | 29 | 0 |
| Low | 15 | 8 | 7 |
| **Total** | **48** | **41** | **7** |

## Differences

| # | Screen | What | Figma | App (before) | Severity | Fixed? |
|---|---|---|---|---|---|---|
| 1 | All | Headings at the largest text size | Whole words | Broken mid-word ("Kleidersc/hrank", "Lieblingsstüc/k.", "Automatisc/h erkannt") | High | Yes — headings stop growing at 40–48 pt |
| 2 | All | Button labels at the largest text size | Full label | Cut off ("Erstes Teil hinzufü…", "Ohne Freistellen sp…", "Sieht gut aus · Weit…") | High | Yes — cap 24 pt, side-by-side buttons stack |
| 3 | 10, 10a, 10b | Filter chips at the largest text size | Full label | Cut off ("Farb…", "Sais…") | High | Yes — cap 24 pt, row scrolls |
| 4 | 12 | Sheet at the largest text size | All options readable | Rows overlapped and were cut off | High | Yes — full-height sheet that scrolls |
| 5 | 07, 07b | Header | Wordmark, centred date and "…" in one row | Date on its own line below the wordmark, "…" in a bordered circle | Medium | Yes |
| 6 | 10, 10a, 10b, 12 | Header | Wordmark row above the page title | Missing | Medium | Yes |
| 7 | All | Line heights of titles and body text | Fixed values, e.g. 34/38, 16/22 | System default, blocks drifted apart | Medium | Yes — in `VFont`, off at accessibility sizes |
| 8 | 07, 09 | Flat-lay arrangement | Jacket left, top above shoes, bottoms right | Equal columns | Medium | Yes |
| 9 | 07, 09, 10 | Light garments on the light card | Edge visible | White swatches disappeared | Medium | Yes — 1 pt `border/default` |
| 10 | 07 | Unselected reason chips | Text only, check when selected | Icon in every chip | Medium | Yes |
| 11 | 07b | Top of the screen | Starts with the illustration card | Greeting and weather card first | Medium | Yes |
| 12 | 07b | Status pills | No label | Extra label "Schon erledigt" | Medium | Yes |
| 13 | 07b | First row at 0 of 3 | Three equal open rows | First row highlighted "Als Nächstes" | Medium | Yes — highlight only from 1 of 3 |
| 14 | 07b | Illustration | Dashed shirt, trousers, shoe | Three SF Symbols | Medium | Yes — drawn as shapes |
| 15 | 09 | Navigation bar | Back chevron and "Angezogen" | Missing | Medium | Yes |
| 16 | 09 | Check badge | Centred | Left-aligned | Medium | Yes |
| 17 | 10, 10a, 10b | "+" button | `surface/brand-subtle` fill | Plain card fill | Medium | Yes |
| 18 | 10, 10b, 14 | Placeholder in search and name field | `text/secondary` | System grey, too light | Medium | Yes |
| 19 | 10, 10b | Order of the category chips | Oberteile, Hosen, Schuhe, … | Oberteile, Hosen, Röcke, … | Medium | Yes |
| 20 | 10 | Gap between item name and meta line on a tile | 8 pt | 2 pt | Medium | Yes |
| 21 | 10a | Illustration | Clothes rail with dashed "+" item | Three thin hangers on a blue line | Medium | Yes — `EmptyRailIllustration` |
| 22 | 10a | Body text and privacy line | Centred | Left-aligned | Medium | Yes |
| 23 | 10b | No-results block | Left-aligned | Centred | Medium | Yes |
| 24 | 10b | No-results text | "… Probier einen anderen Filter oder setz alle zurück." | "… Probier eine andere Farbe." | Medium | Yes |
| 25 | 12 | Sheet height | Hugs the options | Fixed height, empty space below | Medium | Yes |
| 26 | 12 | Privacy line | Centred | Left-aligned | Medium | Yes |
| 27 | 13 | Image captions | Centred below each image | Left-aligned | Medium | Yes |
| 28 | 13, 13a | Navigation bar | Back chevron left, x right | No chevron, blue x | Medium | Yes |
| 29 | 13a | Intro text | One sentence | Second sentence added | Medium | Yes |
| 30 | 14 | Close button | x on the right | Missing | Medium | Yes |
| 31 | 15 | Navigation bar | Back chevron and "Gespeichert" | Missing | Medium | Yes |
| 32 | 15 | Item image | Centred | Left-aligned | Medium | Yes |
| 33 | 15 | Undo toast | One line, no icon | Icon, text wrapped | Medium | Yes |
| 34 | 07, 09, 12, 13, 13a, 15 | Icon colours (weather, history, checks, tips, options) | `text/primary` or `text/secondary` | Blue | Low | Yes |
| 35 | 07 | Temperature in reasons | "17°" | "17 °C" | Low | Yes |
| 36 | 07 | "Alle Gründe" chevron | 6 pt gap | 2 pt gap | Low | Yes |
| 37 | 13, 14 | Category name | Plural ("Oberteile") | Singular ("Oberteil") | Low | Yes |
| 38 | 14, 15 | Season separator | "Herbst / Frühling" | "Herbst, Frühling" | Low | Yes |
| 39 | 14 | Row chevrons | `text/primary` | Grey | Low | Yes |
| 40 | 13a, 14 | List group | No outer border | 1 pt border | Low | Yes |
| 41 | 13 | Last line of the info box | `text/primary` | `text/secondary` | Low | Yes |
| 42 | 07, 10 | Shadow on cards and photos | Soft shadow | None | Low | No — there is no shadow token |
| 43 | 07, 07b, 10, 10a, 10b | Tab bar icons | Outline | Filled | Low | No — the native tab bar always fills them (D2) |
| 44 | 09, 12–15 | Nav buttons and sheet shape | Plain icons, edge-to-edge sheet | iOS 26 glass buttons, floating sheet, grabber | Low | No — system style, in line with D2 |
| 45 | 13–15 | Presentation | Full screen | Large sheet with a strip of the wardrobe on top; content sits about 25 pt lower | Low | No — would change how the flow is presented |
| 46 | 10, 10b, 12 | Category chips row | Cut at the 24 pt margin | Scrolls to the screen edge | Low | No — makes it clearer that the row scrolls |
| 47 | 10, 10b | Icons for Hosen and Röcke | Garment icons (the export shows a shirt on every chip) | Walking figure, triangle | Low | No — SF Symbols has no trousers or skirt |
| 48 | 14 | Name field at the largest text size | — | Long names show one line ("Blaues Obert…") | Low | No — single-line text field; the full name is shown above it |

### Dark Mode contrast

Calculated from the token values. WCAG AA asks for 4.5 : 1 for normal text.

| Text on surface | Light | Dark |
|---|---|---|
| `text/secondary` on `surface/background` | 5.6 | 7.8 |
| `text/secondary` on `surface/card` | 6.0 | 7.1 |
| `text/secondary` on `surface/brand-subtle` | 5.1 | 5.5 |
| `text/secondary` on the warm weather card | 5.0 | 6.3 |
| `action/primary` on `surface/card` | 7.9 | 8.6 |
| `text/on-primary` on `action/primary` | 8.1 | 9.5 |

## Not bugs

**Content** (sample data or features that are not built yet):

- Names, dates, greeting, item counts and photos; no "Lea" until onboarding stores the name (D7).
- Calendar column in the weather card and calendar reasons (#28), "Farbprofil" pill (#1–#7), favourite heart on a tile.
- "Mehrere Fotos auf einmal" in Flow-12 is left out on purpose (D5), so the sheet is shorter.

**Spec wins over the frame:**

- 10b: selected chips use the selected style from the component spec; the frame shows them unselected.
- 14: rows are one group (spec §1); the frame shows separate bars.
- 14: the headline is the suggested name, not a sentence like "Dein cremefarbener Strick".

**Font:** the exports use Inter and the app uses SF Pro, so some lines wrap differently (for example "Hier beginnt dein Kleiderschrank" fits on one line).

## Needs a decision

1. **Forecast in the weather card.** Figma shows "Teils bewölkt · Regen ab 15 Uhr". The app only loads the current weather. Showing this needs forecast data from Bright Sky, which is a feature.
2. **"…" on Kleiderschrank, 09 and 15.** Figma shows the button but not what is in it. The app leaves it out in Release. Which actions belong there?
3. **Text on 15.** Figma: "Dein Creme-Strick ist jetzt dabei." "Dein" is wrong for many names ("Dein Blaue Hose"). The app says "„Blaue Hose“ ist jetzt dabei." Keep it?
4. **Tab bar on 09 and 15.** Figma shows it; the app covers it, because 09 is a full-screen cover and 15 is part of the add sheet. Showing it means presenting both screens differently.
5. **Shadow token.** Figma has soft shadows on cards and photos. Add a token to the design system, or stay flat?

## How it was tested

- The screens were opened directly in a temporary copy of the app with sample data. That copy is not part of the repo.
- Vision does not run in the Simulator, so the cut-out on 13, 14 and 15 is a prepared image. The real cut-out is still on the device test list in `docs/status.md` (due 18 Dec).
- Tapped through in the real Debug build (iPhone 17 Simulator, Dark): add manually → save → undo → back; sample photo → 13a → Angaben → x; Anziehen → back → undo.
- VoiceOver was not tested.
