# Design specs from Figma — Vestire v2

_Extracted read-only from Figma file `z1eEpZCqt8s9ExWdb9g64T`, page "Vestire v2" (`50:2`) and "Components v2" (`68:622`), on 11 Dec 2026._
_Open a frame in Figma: `https://www.figma.com/design/z1eEpZCqt8s9ExWdb9g64T/Vestire?node-id=<id with - instead of :>` (e.g. `86-461`)._

All sizes are in points. Figma frames are 402 × 874 (iPhone 17 Pro). Colour names are the tokens from `docs/design.md` / `VColor` (`surface/card` = `VColor.card`, etc.). **SB** = Semibold, **M** = Medium, **R** = Regular.

## 0. Decisions (defaults chosen — change them if you disagree)

| # | Question | Figma | Default for the code |
|---|---|---|---|
| D1 | Number of tabs | **4** tabs: Heute · Kleiderschrank · Entdecken · Profil. Statistik lives inside Entdecken (section "03 · Entdecken & Statistik") | **Follow Figma: 4 tabs.** Move the Statistik placeholder into Entdecken |
| D2 | Tab bar style | Custom floating card (r24, `surface/card`, border, active item on `surface/brand-subtle` pill) | **Keep the native iOS 26 `TabView`** (Liquid Glass, accessibility, less code). Use Figma's labels and icons: `sun.max`, `tshirt`, `safari`, `person` |
| D3 | Page header | Custom: wordmark "vestire" (25 SB) + context line (13 R secondary, e.g. "MONTAG, 2. NOVEMBER") + `…` button; the real page title is a large text inside the content (32–34 SB) | **Build a reusable `VPageHeader`** in DesignSystem (title, subtitle, optional trailing button) inside the scroll content; hide the system large title (`.navigationBarTitleDisplayMode(.inline)` with an empty or wordmark principal item) |
| D4 | Details form (Flow-14) | List rows (Kategorie, Hauptfarbe, Marke, Größe, Saison) with value + chevron that open pickers | **Follow Figma.** Rows push or sheet-present pickers; the pickers can reuse the existing chip and swatch grids |
| D5 | Add sheet (Flow-12) | "Mehrere Fotos auf einmal" (batch, Flow-12.1/12.2), "Foto aufnehmen", "Manuell hinzufügen" | **Foto aufnehmen · Aus Fotos wählen · Manuell hinzufügen.** Batch import is not in the Muss/Soll issues → leave it out of v1 |
| D6 | Primary button, pressed state | Label switches to `text/primary` on `action/primary-pressed` (#223B68) — contrast ≈ 1.6 : 1 | **Design bug — keep `text/on-primary` when pressed** |
| D7 | Greeting with name ("Guten Morgen, Lea") | Name comes from onboarding | Until onboarding stores a name: "Guten Morgen" / "Guten Tag" / "Guten Abend" by time of day, no name |

## 1. Global layout rules

| Rule | Value | Current code → change |
|---|---|---|
| Content padding | **24** left/right, 16 top, 32 bottom | Currently 16 → **24** |
| Vertical gap between blocks | **16** (07b: 12, 10a: 14) | OK |
| Bottom action area | Sticky above the tab bar / home indicator. Padding 12 top, 24 sides, 8 bottom; buttons stacked with gap 8; background `surface/background` | Currently buttons scroll with the content → use `.safeAreaInset(edge: .bottom)` with a `VActionBar` |
| Two buttons side by side | Heute: equal width, gap 8 (Secondary left, Primary right) | New |
| Cards | `surface/card`, radius 24, padding 16, **no border** (Heute outfit card); bordered variant: `border/default` 1 pt | Outfit card currently has a border → remove |
| List rows | Height 48, padding 12 / 16, `surface/card`, separated by 1 pt `border/default`; group radius 16–20 | New (Flow-13a tips, Flow-14) |

### Typography (SF Pro)

| Use | Size / weight | Colour |
|---|---|---|
| Screen title (Heute, Freistellen, Angaben, Gespeichert, Gut angezogen.) | 34 SB | text/primary |
| Kleiderschrank page title | 32 SB | text/primary |
| Wordmark "vestire" | 25 SB | text/primary |
| Sheet title, empty-state title | 24 SB | text/primary |
| Card title, section title ("So klappt es meistens") | 20 SB | text/primary |
| Section header ("Zuletzt hinzugefügt") | 18 SB | text/primary |
| Body / intro text | 16 R | text/secondary |
| Item name on tile, list-row label, card headline | 16 SB / 16 R | text/primary |
| Button label | 15 SB | see buttons |
| List title in sheet rows | 15 SB | text/primary |
| Chip label | 14 M | text/primary |
| Secondary info, context line | 13 R | text/secondary |
| Tile meta, form label | 12 R / 12 SB | text/secondary |

Implement as `VFont` tokens with exact sizes that still scale with Dynamic Type (e.g. `UIFontMetrics(forTextStyle:)` relative to the nearest text style: 34/32 → largeTitle, 24 → title2, 20 → title3, 18/16 → body, 15 → callout, 14 → subheadline, 13 → footnote, 12 → caption).

## 2. Components (page "Components v2")

### Button `Vestire/Button` (`68:623`)
- Height **48**, radius **12**, padding 0/16, label **15 SB**, full width in action areas.

| Kind | Default fill / label | Pressed fill | Disabled |
|---|---|---|---|
| Primary | `action/primary` / `text/on-primary` | `action/primary-pressed` (label stays on-primary, D6) | fill `border/default`, label `text/secondary`, opacity 0.55 |
| Secondary | `surface/brand-subtle` / `text/primary`, no border | `accent/line` | same as above |
| Tertiary | `surface/card` / `text/primary`, no border | `border/default` | same as above |

Current `VButton`: height 52 → 48, radius 14 → 12, Secondary is card + border → brand-subtle without border, Tertiary is clear + blue label → card fill + `text/primary` label, disabled uses opacity 0.4 → spec above.

### IconButton `Vestire/IconButton` (`68:660`)
- 48 × 48 circle (radius 24), `surface/card` + 1 pt `border/default`, icon 24 (`plus`, `heart`, `ellipsis`). Pressed: `surface/brand-subtle`.
- Used as "Teil hinzufügen" in the Kleiderschrank header (replaces the toolbar "+").

### CategoryChip `Vestire/CategoryChip` (`68:1041`)
- Height **48**, padding 16, gap 8, radius full, label **14 M** `text/primary`, leading 16 pt icon (category symbol).
- Default: `surface/card`, no border. **Selected: `surface/brand-subtle` and the icon becomes a `check`** (label stays `text/primary`).
- No "Alle" chip in Figma: tapping the selected chip deselects it.
- Current `FilterChip`: selected is filled `action/primary` with white text, height ~44 incl. touch area → change to the spec.

### FilterChip `Vestire/FilterChip` (`68:1058`)
- Same metrics as CategoryChip, no leading icon, trailing `chevron-down` 16.
- Selected: `surface/brand-subtle`, label shows the value (e.g. "Farbe: Gelb"), trailing icon becomes `x` (tap clears).
- Replaces the toolbar filter menu: a "Farbe" and a "Saison" chip below the category chips; tapping opens a menu/sheet with the options.

### Reason chips + explanation `Vestire/Heute-Begründung` (`92:91`)
- Row of chips, gap 8, height **44**, padding 0/14, gap 6, radius full, label **14 M**.
  - Selected: `surface/brand-subtle`, stroke 1.5 `action/primary`, leading 16 pt check.
  - Default: `surface/card`, stroke 1.5 `border/default`.
- Below: explanation box `surface/background`, radius 12, padding 12, gap 10, 18 pt icon + text **14 R** `text/primary`.
- Behaviour: tapping a chip selects it and shows that reason's explanation (Wetter / Termine / Farben). First chip selected by default.
- Current `ReasonChip` is a small passive label → turn the Heute reasons into this interactive group (keep `ReasonChip` for passive use elsewhere).

### Toast `Vestire/Toast` (`68:1220`)
- `surface/card` (Success) or `surface/brand-subtle` (Undo), radius 24, 1 pt `border/default`, padding 16, gap 16; 24 pt `circle-check` + text **15 M**. Undo kind has a trailing "Rückgängig" text button (`action/primary`, 15 SB).

### FormInput `Vestire/FormInput` (`68:1239`)
- Card `surface/card`, radius 24, padding 16, 1 pt `border/default`, gap 8.
- Label **12 SB** `text/secondary` · field 48 high, radius 12, 1 pt border, padding 0/16, text **16 R** · helper **12 R** `text/secondary`. States: Default, Focused (border `action/primary`), Error.

### ChecklistRow `Vestire/ChecklistRow` (`84:49`)
- 56 high, padding 8/10, gap 12, radius 14. Marker 24 circle (Offen: 2 pt `text/secondary` stroke; Erledigt: filled check; Als Nächstes: highlighted). Title **15 SB**, hint **13 R** secondary.

## 3. Screens

### Flow-07 · Heute (`86:461`)
1. **Header**: wordmark + context line "MONTAG, 2. NOVEMBER" (uppercase date, 13 R) + `…`. Title **"Guten Morgen"** 34 SB (D7).
2. **"Dein Tag" card**: `surface/warm`, radius 16, padding 12/14, horizontal, gap 12.
   - 28 pt weather icon · column 1: "17° · Teils bewölkt" (15 SB) + "Regen ab 15 Uhr · Berlin" (13 R secondary) · column 2 (only when calendar is connected): next events "09:30 Team-Meeting" (13 SB) / "18:00 Abendessen" (13 R secondary).
   - Current `WeatherCard` is r24, 48 pt icon, padding 16 → align. Show the place name from the weather service.
3. **Outfit card** "Outfit des Tages": `surface/card`, r24, padding 16, gap 12, no border.
   - Title row: outfit title (20 SB, e.g. "Leicht durch deinen Tag") + "4 Teile" (13 R secondary).
   - **Flat-lay**: 150 high area, `surface/background`, r16, item cut-outs arranged freely (heights ~48–126, r12), no tiles/labels. Replaces the current tile grid inside the card.
   - Row "Darum passt es heute" (13 SB secondary) + link "Alle Gründe ›" (14 SB `action/primary`) → opens Flow-07.1 "Warum dieses Outfit?" sheet (`86:610`) — can be a simple sheet listing all reasons for now.
   - Interactive reason chips + explanation (component above).
4. **Action bar** (sticky): "Anderes Outfit" (Secondary) | "Anziehen" (Primary), side by side.

Outfit title: needs a short title per outfit (e.g. from weather/occasion templates: "Leicht durch deinen Tag", "Warm eingepackt", "Bereit für den Regen"). Add to the engine's explanation output, deterministic, tested.

### Flow-07b/07c · Erststart 0 von 3 / 2 von 3 (`86:763`, `86:855`) — replaces "Noch zu wenig im Schrank"
- Card `surface/card` r24 p16: illustration area 64 high (`surface/background`, r16) · "Dein erstes Outfit ist 3 Teile entfernt." (20 SB; counts down) · "Vestire kombiniert nur, was du wirklich hast." (15 R secondary).
- "Schon erledigt" pills: 32 high, r full, `surface/brand-subtle`, check 14 + 13 M (e.g. "Wetter: Görlitz"; "Farbprofil: …" once onboarding exists).
- Card "Deine ersten Teile" (r24, padding 12/16): header "Deine ersten Teile" 15 SB + "0 von 3" 13 SB secondary · progress bar 6 high r full (track `border/default`, fill `action/primary`) · 3 ChecklistRows: "Ein Oberteil — Pullover, Shirt oder Bluse", "Eine Hose oder ein Rock — Was du am häufigsten trägst", "Ein Paar Schuhe — Deine Alltagsschuhe reichen" (state from the wardrobe).
- Action bar: "Erstes Teil hinzufügen" (Primary) + "Aus Fotos wählen" (Tertiary) → open the add flow (camera / library directly).
- Note: Figma's 3 starter items include shoes; the engine only needs top + bottom (or dress). Keep the engine rule, use the checklist as guidance only.

### Flow-09 · Angezogen (`50:430`) — currently a sheet
- Full screen state (not a sheet): 40 pt circle `surface/brand-subtle` with check · "Gut angezogen." 34 SB · "Ganz du. Dein Outfit ist für heute eingetragen. Hab einen schönen <Wochentag>." 16 R secondary.
- Outfit image/flat-lay 354 × 184, r24.
- Card (r24 p16, gap 8): outfit title 16 SB · "<Wochentag>, <Datum> · 4 Teile getragen" 14 R secondary · row with history icon 18 + "Trageverlauf deiner 4 Teile aktualisiert." 13 R.
- Action bar: "Zurück zu Heute" (Primary) · "Eintrag rückgängig machen" (Tertiary).
- Implementation hint: push this screen (or present full-screen) instead of the current sheet; keep the persistent "Angezogen ✓" state on Heute afterwards.

### Flow-10 · Kleiderschrank (`50:473`)
1. **Page header row** (gap 8): title "Kleiderschrank" 32 SB + subtitle "48 Teile · viele Möglichkeiten" 14 R secondary (filtered: "0 von 48 Teilen") · IconButton **Add** on the right.
2. **Search field** (custom, not `.searchable`): 48 high, r12, `surface/card`, padding 16, gap 12, 20 pt magnifier + placeholder "Deine Kleidung suchen" 16 R secondary.
3. **Category chips** (horizontal scroll, gap 8): Oberteile, Hosen, Schuhe, Jacken, Accessoires (+ Röcke, Kleider from our model).
4. **Filter chips**: "Farbe", "Saison" (FilterChip).
5. Section header "Zuletzt hinzugefügt" 18 SB.
6. **Grid**: 2 columns, gap 16 (both axes). Tile = vertical stack gap 8:
   - image 169 × 168, **r24** (cut-out on `surface/card` with padding, or photo filling the frame),
   - name 16 SB `text/primary`,
   - meta 12 R secondary: "<Farbe> · <n>× getragen" (wear count from `WearTracker`).
   - Tiles have **no card background** (one Figma variant has a bordered card with favourite heart — skip until favourites exist).
   - Current `ClothingTile` has a card background, r16 image, category as subtitle → change to spec.

### Flow-10a · Leerer Kleiderschrank (`88:1069`)
- Header as above with subtitle "Noch keine Teile" (Add button stays).
- Illustration area 220 × 136 (empty rail — use an SF Symbol composition or a simple drawing; no external assets needed).
- "Hier beginnt dein Kleiderschrank" 24 SB · "Fotografiere ein Teil. Vestire stellt es frei und erkennt Kategorie und Farbe – du prüfst nur noch." 15 R secondary.
- Buttons (gap 10): "Erstes Teil hinzufügen" (Primary) · "Aus Fotos wählen" (Secondary).
- Privacy line: lock 14 + "Deine Fotos bleiben auf deinem iPhone." 13 R secondary.
- Tip card: `surface/card` r16 p14, 1 pt border, gap 12 · 36 pt square r10 `surface/warm` with sun 18 · "So wird dein Foto richtig gut" 14 SB + "Teil flach hinlegen, ruhiger Untergrund, Tageslicht." 13 R secondary.

### Flow-10b · Keine Filtertreffer (`62:537`)
- Header subtitle "0 von 48 Teilen"; search, chips and active filter chip ("Farbe: Gelb" selected) stay visible.
- 64 pt circle `surface/brand-subtle` with magnifier 28 · "Keine Teile gefunden." 20 SB · context text 16 R secondary, e.g. "Für „Gelb“ in Oberteile gibt es nichts. Probier eine andere Farbe." · "Filter zurücksetzen" (Secondary, full width).

### Flow-12 · Teile hinzufügen (sheet `88:681`)
- Sheet `surface/card`, padding 8/20/34/20, gap 14, grabber 36 × 5.
- Header: "Teile hinzufügen" 24 SB + "Ein Foto pro Teil reicht." 14 R secondary · close button 44 circle `surface/background` with x 18.
- Option group (r20, 1 pt border, rows 64 high, padding 12/16, gap 14, separator 1 pt): each row = 40 pt square r12 `surface/background` with 20 pt icon + title 15 SB + subtitle 13 R secondary. Rows (D5):
  - `camera` "Foto aufnehmen" — "Ein Teil, direkt mit der Kamera"
  - `photo` "Aus Fotos wählen" — "Ein Foto aus deiner Mediathek"
  - `pencil` "Manuell hinzufügen" — "Ohne Foto, nur Name und Kategorie" (skips straight to the details form; tile shows colour + symbol)
- Privacy line: lock 14 + "Vestire liest nur die Fotos, die du auswählst." 13 R secondary.
- Present as a sheet with `.presentationDetents([.height(…)])`, not a full navigation screen.

### Flow-13 · Freistellen (`50:600`)
- Nav: back chevron · "Freistellen" (13 R secondary, centered) · close x.
- "Nur dein Lieblingsstück." 34 SB · "Der Hintergrund ist entfernt. Passt alles?" 16 R secondary.
- **Side by side** (gap 16): two images 169 × 176 r24 with captions "Original" (13 R secondary) and "Freigestellt ✓" (13 SB primary). Replaces the segmented control.
- Card `surface/brand-subtle` r24 p16 gap 8: check-circle 20 + "Automatisch erkannt" 16 SB · "<Kategorie> · <Farbe>" 14 R · "Du kannst die Angaben im nächsten Schritt ändern." 13 R. (If no category was recognised: show only the colour.)
- Action bar: "Sieht gut aus · Weiter" (Primary) · "Erneut fotografieren" (Tertiary).

### Flow-13a · Freistellen fehlgeschlagen (`61:642`)
- "Das hat nicht geklappt." 34 SB · "Der Hintergrund ließ sich nicht sauber vom Teil trennen. …" 16 R secondary.
- Original image 354 × 220 r24.
- "So klappt es meistens" 20 SB · list (r16, rows 48, padding 12/16, gap 12, 20 pt icon, text 16 R primary, 1 pt separators):
  - `sun.max` "Bei Tageslicht fotografieren" · `photo` "Ruhiger, einfarbiger Hintergrund" · `sparkles` "Teil flach und ganz zeigen".
- Action bar: "Erneut fotografieren" (Primary) · "Ohne Freistellen speichern" (Secondary).

### Flow-14 · Angaben (`50:643`)
- "Fast im Schrank." 34 SB.
- Identity row (gap 16): image 96 × 104 r16 · suggested name as a sentence 20 SB (e.g. "Dein cremefarbener Strick" — keep our `NameSuggester` output) + pill "Automatisch erkannt" (12 SB, `surface/brand-subtle`, padding 8/12, r full; only when something was suggested).
- FormInput "Name des Kleidungsstücks" (required).
- Rows (D4): **Kategorie** · **Hauptfarbe** · **Marke** · **Größe** · **Saison** — label 16 R left, value 13 R secondary right, chevron 18. Each opens a picker (chips for category/season, swatches for colour, text field for brand/size).
- Footnote "Alle Angaben sind später jederzeit änderbar." 13 R secondary.
- Action bar: "Teil speichern" (Primary; disabled until name and category are set).

### Flow-15 · Gespeichert (`50:704`)
- 32 pt circle `surface/brand-subtle` with check 20 · "Ein Liebling mehr." 34 SB · "Dein <Name> ist jetzt dabei." 16 R secondary.
- Image 184 × 184 r24 (left-aligned).
- Name 20 SB + "<Marke> · <Größe> · <Saisons>" 13 R secondary (omit empty parts).
- **Undo toast** (Toast/Undo): "Dein Teil ist im Kleiderschrank" + "Rückgängig".
- Action bar: "Noch ein Teil hinzufügen" (Primary) · "Zum Kleiderschrank" (Tertiary).

## 4. Out of scope for this pass
Flows 01–06 (onboarding, colour analysis), 07.1 full "Warum"-sheet details, 08 Andere Outfits, 09a Teilen, 12.1–12.3 batch import, 16 Kleidungsdetail, 16a/b Archiv, 17 Outfitdetail, 18–24 — they belong to their own issues.
