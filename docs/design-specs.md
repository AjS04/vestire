# Design specs from Figma — Vestire v2

_Extracted read-only from Figma file `z1eEpZCqt8s9ExWdb9g64T`, page "Vestire v2" (`50:2`) and "Components v2" (`68:622`), on 11 Dec 2026._
_Open a frame in Figma: `https://www.figma.com/design/z1eEpZCqt8s9ExWdb9g64T/Vestire?node-id=<id with - instead of :>` (e.g. `86-461`)._

All sizes are in points. Figma frames are 402 × 874 (iPhone 17 Pro). Colour names are the tokens from `docs/design.md` / `VColor` (`surface/card` = `VColor.card`, etc.). **SB** = Semibold, **M** = Medium, **R** = Regular.

## 0. Decisions (defaults chosen — change them if you disagree)

| # | Question | Figma | Default for the code |
|---|---|---|---|
| D1 | Number of tabs | **4** tabs: Heute · Kleiderschrank · Entdecken · Profil. Statistik lives inside Entdecken (section "03 · Entdecken & Statistik") | **Follow Figma: 4 tabs.** Move the Statistik placeholder into Entdecken. **Since #153 in another order (I11):** Kleiderschrank · Heute · Entdecken · Profil |
| D2 | Tab bar style | Custom floating card (r24, `surface/card`, border, active item on `surface/brand-subtle` pill) | **Keep the native iOS 26 `TabView`** (Liquid Glass, accessibility, less code). Use Figma's labels and icons: `sun.max`, `tshirt`, `safari`, `person` |
| D3 | Page header | Custom: wordmark "vestire" (25 SB) + context line (13 R secondary, e.g. "MONTAG, 2. NOVEMBER") + `…` button; the real page title is a large text inside the content (32–34 SB) | **Build a reusable `VPageHeader`** in DesignSystem (title, subtitle, optional trailing button) inside the scroll content; hide the system large title (`.navigationBarTitleDisplayMode(.inline)` with an empty or wordmark principal item) |
| D4 | Details form (Flow-14) | List rows (Kategorie, Hauptfarbe, Marke, Größe, Saison) with value + chevron that open pickers | **Follow Figma.** Rows push or sheet-present pickers; the pickers can reuse the existing chip and swatch grids |
| D5 | Add sheet (Flow-12) | "Mehrere Fotos auf einmal" (batch, Flow-12.1/12.2), "Foto aufnehmen", "Manuell hinzufügen" | **Foto aufnehmen · Aus Fotos wählen · Manuell hinzufügen.** Batch import is not in the Muss/Soll issues → leave it out of v1. **Since #153 "Aus Fotos wählen" takes up to 20 photos (I9),** still without a batch screen |
| D6 | Primary button, pressed state | Label switches to `text/primary` on `action/primary-pressed` (#223B68) — contrast ≈ 1.6 : 1 | **Design bug — keep `text/on-primary` when pressed** |
| D7 | Greeting with name ("Guten Morgen, Lea") | Name comes from onboarding | "Guten Morgen" / "Guten Tag" / "Guten Abend" by time of day, no name and no name field (O14) |

### 0.1 Decisions after interview P1 (24 Dec 2026)

Source: Interview P1, 24.12.2026. Four issues, #150 to #153. Figma follows (`docs/beleg/abweichungen.md`).

| # | Question | Decision |
|---|---|---|
| I1 | How to talk about colours outside the palette (#150) | **Combine, never judge.** A comparison colour comes with the palette colour that differs most from it in lightness (CIELAB); an item outside the palette gets the two that do. The segment is called "Andere Farben". `NoJudgingTests` reads every text of the app |
| I2 | Does every garment get its turn? (#150) | **Yes, and the note under the colour texts promises it:** "Alle deine Teile bleiben in den Vorschlägen." Outfits with a garment not worn in the last 28 days get +3 once and come first among equally good ones (rule V7, `docs/beleg/engine-analyse.md`). The palette keeps its weight |
| I3 | How to log many types of clothes without a longer form? (#151) | **One new row, "Details"**, under "Kategorie" in Flow-14, "Optional" or e.g. "Pullover · Rollkragen". It opens one sheet with chip groups for Art, Ausschnitt, Ärmel and Länge, only what the category has. Tapping a selected chip clears it. Nothing is required, and every option is there for everyone |
| I4 | Who fills in the details? (#151) | **The typed name first**, then the photo (only the Art). In a German compound the last part decides ("Jeansjacke" is a Jacke). Suggestions carry "Vorgeschlagen" and never replace a choice; a detail that the user cleared stays empty. Unclear names suggest nothing. A "Pullunder" never gets "Ärmellos": it is worn over something, so the points against airy pieces in the cold (V8) would be wrong |
| I5 | What do the details change in the suggestions? (#151) | **−3 for a piece that is too airy below 12 °C or a turtleneck above 20 °C**, once per piece (rule V8). A score, never a filter |
| I6 | Which accessory belongs to an outfit? (#152) | **At most one, added after the clothes are chosen,** so it never changes which clothes win. Below 12 °C Schal, Mütze, Handschuhe; above 20 °C without rain Sonnenbrille, Hut; Tasche, Gürtel, Schmuck, Uhr, Tuch, Krawatte in any weather; without an Art by its seasons. A tie only with a top that is a Hemd or has a Hemdkragen, never with a dress; a belt never with Leggings, Jogginghose or Jumpsuit. **Calm colours:** the outfit stays at one accent colour, or the accessory repeats one that is there. A second one only from an accessory not worn for 28 days while no calmer one is due, never a third. **No accessory is better than one that doesn't fit.** Those not worn for a long time come first, of these the ones that go with few outfits, and it stays the same all day. The page of an accessory shows its calm outfits, and those with two accent colours only if there are no others (decided on 25 Dec 2026, measured in `docs/beleg/engine-analyse.md`) |
| I7 | What if the user doesn't want it? (#152) | **"Ohne Accessoire"** on Flow-17, below the items. It counts for today and on every screen, and "Mit Accessoire" brings the same one back. "Anziehen" records only what is worn |
| I8 | Is the same outfit with another scarf a new one? (#152) | **No.** Outfits are compared by their clothes: one entry a day, "Eine frische Kombination.", "Neu kombiniert" and Andere Outfits |
| I9 | How to log a whole wardrobe quickly? (#153) | **"Aus Fotos wählen" takes up to 20 photos.** They go through Flow-13, 14 and 15 one after the other, loaded one at a time. The title counts ("Freistellen · 2 von 8"), Flow-15 leads on with "Nächstes Foto (2 von 8)", and "Überspringen" leaves one out. Closing early asks: "Noch 5 Fotos offen". No batch screen. "Foto ändern" still takes one photo |
| I10 | What if a photo can't be loaded? (#153) | **A screen says so** and offers the next photo or to try again; before, nothing happened. For a single photo: try again or choose another one |
| I11 | Which screen comes first? (#153) | **Kleiderschrank**, as the first tab and on every start, also after the onboarding: logging what you own matters more than the suggestions. Heute is second and otherwise unchanged. Changes D1; its own commit, so it is easy to undo |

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
| Primary | `action/primary` / `text/on-primary` | `action/primary-pressed` (label stays on-primary, D6) | fill `surface/track`, label `text/secondary`, no opacity (with Figma's 0.55 the label is not readable, #32) |
| Secondary | `surface/button-secondary` / `text/primary`, no border | `surface/brand-pressed` | same as above |
| Tertiary | `surface/card` / `text/primary`, no border | `surface/track` | same as above |

Current `VButton`: height 52 → 48, radius 14 → 12, Secondary is card + border → brand-subtle without border, Tertiary is clear + blue label → card fill + `text/primary` label, disabled uses opacity 0.4 → spec above.

### IconButton `Vestire/IconButton` (`68:660`)
- 48 × 48 circle (radius 24), `surface/card` + 1 pt `border/control`, icon 24 (`plus`, `heart`, `ellipsis`). Pressed: `surface/brand-subtle`.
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
  - Default: `surface/card`, stroke 1.5 `border/control`.
- Below: explanation box `surface/background`, radius 12, padding 12, gap 10, 18 pt icon + text **14 R** `text/primary`.
- Behaviour: tapping a chip selects it and shows that reason's explanation (Wetter / Termine / Farben). First chip selected by default.
- Current `ReasonChip` is a small passive label → turn the Heute reasons into this interactive group (keep `ReasonChip` for passive use elsewhere).

### Toast `Vestire/Toast` (`68:1220`)
- `surface/card` (Success) or `surface/brand-subtle` (Undo), radius 24, 1 pt `border/default`, padding 16, gap 16; 24 pt `circle-check` + text **15 M**. Undo kind has a trailing "Rückgängig" text button (`action/primary`, 15 SB).

### FormInput `Vestire/FormInput` (`68:1239`)
- Card `surface/card`, radius 24, padding 16, 1 pt `border/default`, gap 8.
- Label **12 SB** `text/secondary` · field 48 high, radius 12, 1 pt `border/control`, padding 0/16, text **16 R** · helper **12 R** `text/secondary`. States: Default, Focused (border `action/primary`), Error.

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
   - **Flat-lay**: 150 high area, `surface/background`, r16, item cut-outs arranged freely (heights ~48–126, r12), no tiles/labels. Replaces the current tile grid inside the card. An accessory (I6) lies below the shoes, or below the jacket when the middle column already has two pieces.
   - Row "Darum passt es heute" (13 SB secondary) + link "Alle Gründe ›" (14 SB `action/primary`) → opens Flow-07.1 "Warum dieses Outfit?" sheet (`86:610`) — can be a simple sheet listing all reasons for now.
   - Interactive reason chips + explanation (component above).
4. **Action bar** (sticky): "Anderes Outfit" (Secondary) | "Anziehen" (Primary), side by side.

Outfit title: needs a short title per outfit (e.g. from weather/occasion templates: "Leicht durch deinen Tag", "Warm eingepackt", "Bereit für den Regen"). Add to the engine's explanation output, deterministic, tested.

### Flow-07b/07c · Erststart 0 von 3 / 2 von 3 (`86:763`, `86:855`) — replaces "Noch zu wenig im Schrank"
- Without a colour profile, the prompt card (07a) comes first, above this card (H-04).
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
4. **Filter chips**: "Farbe", "Saison" (FilterChip). "Art" comes first while a category is selected and lists its kinds (I3).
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
- "Hier beginnt dein Kleiderschrank" 24 SB · "Fotografiere ein Teil. Vestire stellt es frei und erkennt Kategorie und Farbe – du prüfst nur noch." 15 R secondary · "Ab 3 Teilen schlägt Vestire dir Outfits vor." 15 R secondary (K-06, #153).
- Buttons (gap 10): "Erstes Teil hinzufügen" (Primary) · "Aus Fotos wählen" (Secondary).
- Privacy line: lock 14 + "Vestire lädt deine Fotos nicht hoch." 13 R secondary (R9a).
- Tip card: `surface/card` r16 p14, 1 pt border, gap 12 · 36 pt square r10 `surface/warm` with sun 18 · "So wird dein Foto richtig gut" 14 SB + "Teil flach hinlegen, ruhiger Untergrund, Tageslicht." 13 R secondary.

### Flow-10b · Keine Filtertreffer (`62:537`)
- Header subtitle "0 von 48 Teilen"; search, chips and active filter chip ("Farbe: Gelb" selected) stay visible.
- 64 pt circle `surface/brand-subtle` with magnifier 28 · "Keine Teile gefunden." 20 SB · context text 16 R secondary, e.g. "Für „Gelb“ in Oberteile gibt es nichts. Probier eine andere Farbe." · "Filter zurücksetzen" (Secondary, full width).

### Flow-12 · Teile hinzufügen (sheet `88:681`)
- Sheet `surface/card`, padding 8/20/34/20, gap 14, grabber 36 × 5.
- Header: "Teile hinzufügen" 24 SB + "Ein Foto pro Teil reicht." 14 R secondary · close button 44 circle `surface/background` with x 18.
- Option group (r20, 1 pt border, rows 64 high, padding 12/16, gap 14, separator 1 pt): each row = 40 pt square r12 `surface/background` with 20 pt icon + title 15 SB + subtitle 13 R secondary. Rows (D5):
  - `camera` "Foto aufnehmen" — "Ein Teil, direkt mit der Kamera"
  - `photo` "Aus Fotos wählen" — "Bis zu 20 aus deiner Mediathek" (I9; for "Foto ändern" "Ein Foto aus deiner Mediathek")
  - `pencil` "Manuell hinzufügen" — "Ohne Foto, nur Name und Kategorie" (skips straight to the details form; tile shows colour + symbol)
- Privacy line: lock 14 + "Vestire liest nur die Fotos, die du auswählst." 13 R secondary.
- Present as a sheet with `.presentationDetents([.height(…)])`, not a full navigation screen.

### Flow-13 · Freistellen (`50:600`)
- Nav: back chevron · "Freistellen" (13 R secondary, centered) · close x.
- "Nur dein Lieblingsstück." 34 SB · "Der Hintergrund ist entfernt. Passt alles?" 16 R secondary.
- **Side by side** (gap 16): two images 169 × 176 r24 with captions "Original" (13 R secondary) and "Freigestellt ✓" (13 SB primary). Replaces the segmented control.
- Card `surface/brand-subtle` r24 p16 gap 8: check-circle 20 + "Automatisch erkannt" 16 SB · "<Kategorie> · <Farbe>" 14 R · "Du kannst die Angaben im nächsten Schritt ändern." 13 R. (If no category was recognised: show only the colour.)
- Action bar: "Sieht gut aus · Weiter" (Primary) · "Erneut fotografieren" (Tertiary).
- With several photos (I9), here and on 13a and 14: "Überspringen" (Tertiary) last in the action bar and no back chevron, only the x, which asks first. "Erneut fotografieren" then replaces this one photo.
- While the photo loads: "Foto wird geladen …", then "Wird freigestellt …".

### Photo can't be loaded (not in Figma, I10)
- Same layout as 13a: 64 pt circle `surface/brand-subtle` with `photo.badge.exclamationmark` · "Das Foto lässt sich nicht laden." 34 SB · "Vielleicht liegt es nur in iCloud und dein iPhone ist gerade offline. In deiner Mediathek ändert sich nichts." 16 R secondary.
- Action bar with several photos: "Nächstes Foto (3 von 8)" (Primary) · "Erneut versuchen" (Secondary); at the last one "Erneut versuchen" · "Zum Kleiderschrank"; for a single photo "Erneut versuchen" · "Anderes Foto wählen".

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
- Rows (D4): **Kategorie** · **Details** (I3) · **Hauptfarbe** · **Marke** · **Größe** · **Saison** — label 16 R left, value 13 R secondary right, chevron 18. Each opens a picker (chips for category/details/season, swatches for colour, text field for brand/size).
- Sheet "Details" (I3, full height): note "Alles freiwillig. Was du angibst, hilft beim Suchen und bei passenden Vorschlägen." 14 R secondary · groups with gap 24, each with a heading 18 SB ("Art", "Ausschnitt", "Ärmel", "Länge"), the pill "Vorgeschlagen" next to it when the value is a suggestion, and CategoryChips in columns of at least 140, gap 8. Without a category: "Wähle zuerst eine Kategorie." and the category chips.
- Footnote "Alle Angaben sind später jederzeit änderbar." 13 R secondary.
- Action bar: "Teil speichern" (Primary; disabled until name and category are set).

### Flow-15 · Gespeichert (`50:704`)
- 32 pt circle `surface/brand-subtle` with check 20 · "Ein Liebling mehr." 34 SB · "Dein <Name> ist jetzt dabei." 16 R secondary.
- Image 184 × 184 r24 (left-aligned).
- Name 20 SB + "<Marke> · <Größe> · <Saisons>" 13 R secondary (omit empty parts).
- **Undo toast** (Toast/Undo): "Dein Teil ist im Kleiderschrank" + "Rückgängig".
- Action bar: "Noch ein Teil hinzufügen" (Primary) · "Zum Kleiderschrank" (Tertiary). While photos are open (I9) the first is "Nächstes Foto (2 von 8)".
- Closing with open photos (I9): dialog "Noch 5 Fotos offen" · "Die Fotos bleiben in deiner Mediathek." · "Beenden" (Primary) · "Weitermachen" (Tertiary).

## 4. Out of scope for the first design pass
Flows 01–06 are covered in section 5. Still out of scope: 07.1 full "Warum"-sheet details, 08 Andere Outfits, 09a Teilen, 12.1–12.3 batch import, 16 Kleidungsdetail, 16a/b Archiv, 17 Outfitdetail, 18–24 — they belong to their own issues.

## 5. Onboarding and colour profile (Flows 01–06, issues #1–#7)

_Added 12 Dec 2026. Reference PNGs (2x): `docs/figma-reference/onboarding/`._

### 5.0 Decisions for onboarding (defaults chosen — change them if you disagree)

| # | Question | Figma | Default for the code |
|---|---|---|---|
| O1 | Explicit consent before the first selfie (A-01 requires it) | **No frame in Figma** | Add a consent sheet after "Farbanalyse starten" (spec in 5.3). Camera permission is only requested after "Einwilligen" |
| O2 | "Schon dabei? Anmelden" on Flow-01 | Tertiary button | **Remove.** Vestire has no accounts or backend; a login button would lead nowhere |
| O3 | "Meinen Alltag verbinden" (Flow-02) | Connects weather + calendar | **Connects weather (location) and, since P-04 (#28), the calendar** (iOS prompt, then every calendar except birthdays). Refused access just continues. "Vorerst überspringen" asks for nothing. The example block says "Beispiel" until events are connected |
| O4 | "Farbkarte teilen" (Flow-06, 06b) | Secondary button + share screen | **Out of scope here** (not in A-01…A-07). Hide the button until a share issue is built |
| O5 | Palettes for Sommer, Herbst, Winter | Figma only defines Warmer Frühling (`warm-spring/*`) | Use the proposal in 5.5; flag as "proposal" in the PR so the designer can adjust |
| O6 | Questions 2 and 3 of the questionnaire | Figma shows only question 1 | Use the proposal in 5.4 |
| O7 | Where the colour profile is stored | — | Small Codable struct in `UserDefaults` via a `ColorProfileStore` in VestireServices — **no SwiftData schema change**. "Alle Daten löschen" (P-01, later) must clear it |

**Decided after parts A and B (12 Dec 2026)**

| # | Question | Decision |
|---|---|---|
| O8 | Palettes for Sommer, Herbst, Winter (O5) and questions 2 and 3 (O6) | **Accepted for v1** as implemented |
| O9 | Label on questionnaire results | **"Illustrativ · aus deinen Antworten"** – the questionnaire is a fixed table, not AI. Selfie results keep "KI-generiert · illustrativ". The stored profile source decides, also in Profil |
| O10 | Warm + neutral in the questionnaire | **Counts as warm** (a neutral answer does not vote; cool + neutral is cool) |
| O11 | "Eher kräftigere Farben" on a type that is already clear (Frühling, Winter) | Type stays, note **"Dein Profil ist schon kräftig."** |
| O12 | Prompt card on Heute without a profile (07a) | Mentioned **only the weather** until P-04. **Reverted with #28:** with a connected calendar it says "Die Vorschläge achten gerade nur auf das Wetter und nennen deinen Termin." – events explain the outfit but don't choose it (no formality attribute in v1) |
| O13 | Colour families of the palettes | **Every palette and comparison colour has an explicit `ColorFamily`** in the data (table in 5.5); `OutfitRequest.palette` uses these, the hex is not classified |
| O14 | Name in the greeting (D7) | **No name field.** The greeting stays by time of day |
| O15 | Contrast in the selfie analysis | **Relative to the skin, skin depth is not a criterion** – deliberate, for fairness across skin tones |
| O16 | Consent text, row "Danach gelöscht" | "Das Foto bleibt nur, solange du dein Ergebnis ansiehst, und wird danach verworfen. Gespeichert wird nur dein Farbtyp." |
| O17 | First step on Flow-05 | **"Licht und Bild prüfen"** while running, "Licht und Bild geprüft" when done. Also on 05a: interrupted during step 1 it says "Licht und Bild prüfen — Abgebrochen" |

### 5.1 Shared onboarding chrome
- **Navigation row** (48 high, padding 0/24): back chevron 24 (hidden on step 1) · centered context label 13 R `text/secondary`, uppercase: "DEIN START · n / 6" (questionnaire: "FARBEN · FRAGE n / 3") · close `x` 20 on the right.
- **Steps**: 1 Willkommen · 2 Dein Alltag · 3 Deine Farben · 4 Selfie (or Fragebogen) · 5 Analyse · 6 Farbprofil / Passt das zu dir?
- **Close (x)** at any step → leave onboarding; the app opens with the Kleiderschrank (I11), and Heute shows "ohne Farbprofil" (Flow-07a). The colour analysis stays reachable from Profil → Farbprofil.
- Content padding, typography and action bar exactly as section 1 (34 SB titles, 16 R intro, sticky action bar with Primary + Tertiary/Secondary).
- **Privacy line** component (used on 03, 04, 05): `shield-check` 18 + 13 R `text/secondary`, "Deine Selfies bleiben auf deinem iPhone. Die Farbanalyse erfolgt direkt auf deinem Gerät."
- **Hint card** (04a, 05a): `surface/brand-subtle`, r16, padding 16, gap 12, `shield-check` 20 + 13 R `text/primary`.
- **Choice list** (03a, 06a): group r16, rows 48, padding 12/16, gap 12, 16 R label. Selected row: `surface/brand-subtle` + trailing `circle-check` 20 (`action/primary`). Unselected: `surface/card` + trailing 20 pt circle, 1.5 pt `border/default`. Separators 1 pt `border/default`. Single selection.
- Shown once on first launch (`hasCompletedOnboarding`); later steps use their own entry points.

### 5.2 Screens

**Flow-01 · Willkommen (`50:4`)** — nav without back, label "DEIN START · 1 / 6".
- Image 354 × 350, r24 (editorial wardrobe photo — bundle one royalty-free/own asset, or a calm illustration if no photo is available; no stock photos of real people).
- Pill "Deine Kleidung. Neu entdeckt." (12 SB, `surface/brand-subtle`, padding 8/12, r full).
- "Mehr du. Weniger Grübeln." 34 SB · "Trag, was du schon liebst. Entdecke Outfits aus deinem Kleiderschrank – passend zu deinen Farben und deinem Tag." 16 R secondary.
- Action bar: "Jetzt starten" (Primary). (O2: no login button.)

**Flow-02 · Dein Alltag (`50:36`)** — "DEIN START · 2 / 6".
- "Dein Tag. Dein Outfit." 34 SB · "Nicht nur schön. Sondern passend zu dem, was du vorhast." 16 R secondary.
- Image 354 × 136, r24.
- Weather card: `surface/warm`, r24, padding 16; `cloud-sun` 32 + "17° · Berlin" 16 SB + "Teils bewölkt · Nachmittags Regen" 13 R. Use live data once the user connected; before that show the example text in `text/secondary`.
- "MONTAG, 2. NOVEMBER" 13 SB secondary (today's date) + two example appointment rows (`surface/card`, r16, padding 12, gap 16: time 16 SB · title 16 SB + context 13 R secondary · `calendar-days` 20). O3: label the block "Beispiel" until P-04.
- Privacy line with `shield-check` 20: "Wetter und Kalender sind optional. Du entscheidest, welche Daten Vestire nutzen darf."
- Action bar: "Meinen Alltag verbinden" (Primary → location permission via the existing WeatherModel, then continue) · "Vorerst überspringen" (Tertiary → continue without asking).

**Flow-03 · Deine Farben (`50:93`)** — "DEIN START · 3 / 6".
- "Farben, die dich zum Strahlen bringen." 34 SB.
- Image 354 × 260, r24.
- Swatch row: 5 swatches 64 × 48, r12, gap 8 (example palette Warmer Frühling: `#E8DECA #BE9972 #A4AF96 #BC8068 #3D4944`).
- "Ein Selfie bei Tageslicht gibt dir eine persönliche Farbrichtung. Für neue Ideen mit den Kleidungsstücken, die du bereits hast." 16 R secondary.
- Privacy line.
- Action bar: "Farbanalyse starten" (Primary → consent sheet, O1) · "Vielleicht später" (Tertiary → finish onboarding without profile). Add a text link "Lieber ohne Selfie? Drei Fragen beantworten" below the privacy line → Flow-03a (A-03 requires the questionnaire to be reachable from here).

**Flow-03a · Fragebogen (`61:291`)** — label "FARBEN · FRAGE n / 3".
- "Lieber ohne Selfie?" 34 SB · "Drei kurze Fragen reichen für eine erste Einschätzung deiner Farben." 16 R secondary (intro only on question 1).
- Question 20 SB · choice list (5.1) · footnote 13 R secondary: "Frage n von 3. Auch dieses Ergebnis ist eine illustrative Einschätzung, keine wissenschaftliche Analyse."
- Action bar: "Weiter" (Primary, disabled until a choice; on 3/3 "Ergebnis ansehen") · "Doch lieber ein Selfie" (Tertiary → consent sheet).

**Flow-04 · Selfie (`50:138`)** — "DEIN START · 4 / 6".
- "Du im besten Licht." 34 SB · "Halte dein Gesicht mittig im Rahmen." 16 R secondary.
- Live front-camera preview 354 × 342, r24, with a face guide oval 216 × 270 (2 pt `surface/card` stroke). Before the camera runs: small label "Beispielvorschau · Kamera noch nicht aktiv" (12 R, `surface/card`, r12, padding 8).
- Three hints (gap 16, icon 24 + 12 R): `sun.max` "Tageslicht" · `face.smiling` "Ohne Make-up" · `sparkles` "Ohne Filter".
- Privacy line.
- Camera controls (instead of buttons): library icon 24 (pick an existing selfie) · shutter 72 circle (3 pt `action/primary` ring, 60 pt filled `action/primary` center) · switch-camera icon 24 (hide if only one camera).

**Flow-04a · Kamera nicht erlaubt (`61:373`)** — same label as 04.
- 64 circle `surface/brand-subtle` with `camera` 28 · "Die Kamera ist aus." 34 SB · "Vestire darf gerade nicht auf deine Kamera zugreifen. Kein Problem – es gibt zwei Wege weiter." 16 R secondary.
- List: "In den Einstellungen erlauben" (value "Kamera", chevron) · "Drei Fragen statt Selfie" (value "ca. 1 Min.", chevron).
- Hint card: "Wenn du später ein Selfie machst, wird es nur auf deinem iPhone verarbeitet."
- Action bar: "Kamera in Einstellungen erlauben" (Primary → `UIApplication.openSettingsURLString`) · "Fragebogen statt Selfie" (Secondary). Re-check permission when the app becomes active again.

**Flow-05 · Analyse (`50:194`)** — "DEIN START · 5 / 6".
- "Deine Farben nehmen Form an." 34 SB · "Ein ruhiger Moment. Die Analyse läuft nur auf deinem iPhone." 16 R secondary.
- The captured selfie 354 × 216, r24 (in memory only).
- Progress card `Vestire/Progress` Steps: `surface/card`, r24, padding 24, 1 pt border, gap 16 · "Deine Farbanalyse" 16 SB + "n von 3" 13 R · 3 segment bars 8 high r4, gap 8 (`action/primary` done, `border/default` open) · status 14 R.
- Steps list (gap 20; icon 24 + title 16 SB + status 13 R secondary): `checkmark.circle` "Licht und Bild prüfen" while running, "Licht und Bild geprüft" when done (O17) · `faceid` "Hautunterton einordnen" · `paintpalette` "Deine Palette zusammenstellen"; statuses "Abgeschlossen" / "Wird auf deinem Gerät verarbeitet" / "Als Nächstes".
- No action bar. If the light check fails: return to 04 with a hint "Zu dunkel – bitte bei Tageslicht wiederholen."

**Flow-05a · Analyse unterbrochen (`61:453`)** — shown on next launch if the app was closed during analysis.
- 64 circle with `faceid` 28 · "Analyse unterbrochen." 34 SB · "Die App wurde geschlossen, bevor deine Farben fertig waren." 16 R secondary.
- List with step states: "Licht und Bild geprüft — Fertig" · "Hautunterton einordnen — Abgebrochen" · "Palette zusammenstellen — Offen" (reflect the real last state; interrupted during step 1: "Licht und Bild prüfen — Abgebrochen", O17).
- Hint card: "Es wurde nichts gespeichert. Dein Selfie wurde verworfen."
- Action bar: "Analyse neu starten" (Primary → 04) · "Fragebogen nutzen" (Secondary → 03a).

**Flow-06 / 06.1 · Farbprofil mit Draping (`87:595`, `93:778`)** — "DEIN START · 6 / 6" (from Profil: normal nav title "Farbprofil").
- Title = profile name, e.g. "Warmer Frühling" 32 SB · "Deine illustrative Farbrichtung. Probier sie an." 15 R secondary.
- **Draping component** (`97:423`, 354 wide, gap 12):
  - Portrait 354 × 236, r24: the user's selfie if it is still in memory right after the analysis, otherwise a neutral silhouette illustration (never a stored photo). Lower part overlaid with a fabric shape in the selected colour (the "drape"). Pills on the image (`surface/card`, r full, padding 6/10): lock 12 + "Beispielfoto · dein Selfie bleibt auf dem iPhone" 12 M; selected colour name 13 SB.
  - Segmented control 52 high, r14, track `border/default`, padding 4: "Deine Farben" | "Andere Farben" (I1; Figma: "Zum Vergleich").
  - 5 colour circles 56 (48 swatch + 4 pt ring), selected: 2.5 pt `text/primary` ring + check 18; unselected swatches with 1 pt `border/default`.
  - Explanation card `surface/card`, r16, padding 14, 1 pt border: sentence 14 R `text/primary` (e.g. "Camel gehört zu deiner Palette. Warme, klare Töne harmonieren mit deinem warmen Unterton." / comparison (I1): "Eisblau ist kühl und klar. Trag es, wie du magst – besonders schön mit Waldgrün dazu.") + 12 R secondary "Illustrative Einordnung, kein wissenschaftliches Ergebnis. Alle deine Teile bleiben in den Vorschlägen."
- **Label (A-02, EU AI Act Art. 50; O9):** a visible pill under the title (12 SB, `surface/brand-subtle`): "KI-generiert · illustrativ" for a selfie result, "Illustrativ · aus deinen Antworten" for a questionnaire result.
- Action bar: "Meinen Kleiderschrank entdecken" (Primary → 06a during onboarding; from Profil → closes) · O4: no share button.

**Flow-06a · Passt das zu dir? (`61:542`)** — "DEIN START · 6 / 6".
- "Passt das zu dir?" 34 SB · "Dein Ergebnis: <Profil>. Du kennst dich am besten." 16 R secondary.
- Swatch row (5 × 64 × 48, r12) of the profile palette.
- Choice list: "Ja, das passt" (preselected) · "Eher kühlere Farben" · "Eher kräftigere Farben" · "Ich bin unsicher".
- Footnote: "Deine Antwort verfeinert die Vorschläge. Die Einschätzung bleibt illustrativ."
- Action bar: "Bestätigen" (Primary → save, finish onboarding → Kleiderschrank/Heute) · "Analyse wiederholen" (Tertiary → 04, or 03a if the profile came from the questionnaire).

### 5.3 Consent sheet (O1 — not in Figma, follow the system)
Sheet `surface/card`, padding 8/20/34/20, grabber, title "Bevor du ein Selfie machst" 24 SB, then three rows (icon 20 + 15 SB title + 13 R secondary text):
- `iphone` "Nur auf deinem iPhone" — "Das Selfie wird direkt auf dem Gerät ausgewertet und nirgendwohin hochgeladen."
- `trash` "Danach gelöscht" — "Das Foto bleibt nur, solange du dein Ergebnis ansiehst, und wird danach verworfen. Gespeichert wird nur dein Farbtyp." (O16)
- `sparkles` "KI-Einschätzung" — "Das Ergebnis ist eine illustrative Einschätzung, keine wissenschaftliche oder medizinische Aussage."
Buttons: "Einwilligen und Kamera öffnen" (Primary) · "Lieber drei Fragen beantworten" (Tertiary). Store consent with a timestamp; without it the camera is never requested.

### 5.4 Questionnaire content (O6, accepted for v1: O8)
1. "Wie wirken deine Venen am Handgelenk?" — Eher grünlich (warm) · Eher bläulich (kühl) · Beides oder schwer zu sagen (neutral)
2. "Welcher Schmuck steht dir besser?" — Gold (warm) · Silber (kühl) · Beides (neutral)
3. "Wie stark ist der Kontrast zwischen Haar, Augen und Haut?" — Eher sanft · Mittel · Eher stark
Scoring: undertone = majority of Q1 + Q2; a neutral answer does not vote, so warm + neutral is warm (O10); warm + cool or two neutrals → neutral. Warm + sanft/mittel → Frühling · warm + stark → Herbst · kühl + sanft/mittel → Sommer · kühl + stark → Winter · neutral → Frühling for sanft, Sommer for mittel, Winter for stark. Pure function in VestireCore, every combination tested.

### 5.5 Colour types and palettes (O5, accepted for v1: O8)

| Type | Display name | Undertone | 5 Alltagsfarben (name · hex) | 5 "Andere Farben" |
|---|---|---|---|---|
| Frühling | Warmer Frühling | warm | Creme `#E8DECA` · Camel `#BE9972` · Salbei `#A4AF96` · Terrakotta `#BC8068` · Waldgrün `#3D4944` (from Figma) | Eisblau `#CFE3F0` · Fuchsia `#B0306A` · Reinweiß `#FFFFFF` · Schwarz `#111111` · Silbergrau `#B8BCC2` |
| Sommer | Kühler Sommer | kühl | Taubenblau `#8DA2B8` · Rosenholz `#C4A0A6` · Lavendel `#A9A1C4` · Salbeigrau `#9DAAA2` · Schiefer `#4B5568` | Orange `#E07B2E` · Camel `#BE9972` · Senf `#C99A2E` · Schwarz `#111111` · Rost `#A0522D` |
| Herbst | Warmer Herbst | warm | Oliv `#6B6B3A` · Rost `#A0522D` · Senf `#C99A2E` · Petrol `#2F5D62` · Schokobraun `#5A3E2B` | Eisblau `#CFE3F0` · Fuchsia `#B0306A` · Reinweiß `#FFFFFF` · Silbergrau `#B8BCC2` · Pink `#E07AA8` |
| Winter | Klarer Winter | kühl | Reinweiß `#F7F7F5` · Schwarz `#1A1A1A` · Königsblau `#2A4BA0` · Smaragd `#0F7A5C` · Beere `#8E2A55` | Camel `#BE9972` · Senf `#C99A2E` · Orange `#E07B2E` · Oliv `#6B6B3A` · Rost `#A0522D` |

- The engine palette (`OutfitRequest.palette`) = the explicit `ColorFamily` of the 5 Alltagsfarben (O13), in the order of the table above:
  - Frühling: Beige · Braun · Grün · Braun · Grün
  - Sommer: Blau · Rosa · Lila · Grau · Blau
  - Herbst: Grün · Orange · Gelb · Blau · Braun
  - Winter: Weiß · Schwarz · Blau · Grün · Rosa
  - Only for comparison: Eisblau → Blau, Fuchsia and Pink → Rosa, Reinweiß → Weiß, Schwarz → Schwarz, Silbergrau → Grau, Orange → Orange
- Explanation sentences per colour: template "<Farbe> gehört zu deiner Palette. <Eigenschaft> Töne harmonieren mit deinem <warm/kühl>en Unterton." / comparison (I1) "<Farbe> ist <kühl/warm> und <klar/gedeckt>. Trag es, wie du magst – besonders schön mit <Palettenfarbe> dazu." The palette colour is the one with the largest difference in CIELAB lightness; if two are equal, the first in the order of the table. Keep them in VestireCore, tested.

### 5.6 Feedback "Passt das zu dir?" (A-07) — how it changes the rules
| Answer | Effect |
|---|---|
| Ja, das passt | Keep type, palette weight normal (+2 per item, as today) |
| Eher kühlere Farben | Warm types move to their cool counterpart with the same depth: Frühling → Sommer, Herbst → Winter. Cool types stay (show "Dein Profil ist schon kühl" note) |
| Eher kräftigere Farben | Soft types move to the clearer counterpart: Sommer → Winter, Herbst → Frühling. Clear types stay (show "Dein Profil ist schon kräftig" note, O11) |
| Ich bin unsicher | Keep type, palette weight halved (+1 per item) — needs a `paletteWeight` field in `OutfitRequest` (default 2) |
Store the answer with the profile; changes are visible in Profil → Farbprofil.

### 5.7 Selfie analysis (A-02) — implementation notes
- VestireServices `ColorAnalysisService`: `VNDetectFaceRectanglesRequest` + `VNDetectFaceLandmarksRequest` on the captured image → exactly one face required (else back to 04 with a hint).
- Light check: mean luminance and clipping of the face region; too dark / overexposed → fail step 1.
- Sample skin from cheek and forehead regions defined by the landmarks (exclude eyes, brows, lips, hair), and the eyebrow region for contrast. Convert to CIELAB in VestireCore (pure, tested).
- Undertone from the hue angle of the skin samples (warm = more yellow, kühl = more pink, neutral in between); contrast from L* of skin vs. brows, relative to the skin and without skin depth (O15). Map to the four types with the same table as the questionnaire (warm/kühl/neutral × sanft/mittel/stark).
- Output only the colour type and undertone. **Never** output, store or log skin tone names, ethnicity or other sensitive attributes (A-02, AI Act Art. 5).
- The selfie lives only in memory. If a temporary file is unavoidable, write it to the caches/tmp directory with `isExcludedFromBackup = true` and delete it right after the analysis. Persist an "analysis in progress" flag at start and clear it at the end — if it is still set on launch, show 05a.
- Thresholds are heuristics: put them in one place, document them, and test the classifier with synthetic Lab values. The UI must always say "illustrativ".

## 6. Remaining screens (Flows 07.1, 08, 09a, 16–24a)

_Added 13 Dec 2026. Reference PNGs (2x): `docs/figma-reference/remaining/`. Shared chrome, typography, buttons and list rows as in sections 1–2; content padding 24, gap 16, sticky action bar._

### 6.0 Decisions (defaults chosen — change them if you disagree)

| # | Question | Figma | Default for the code |
|---|---|---|---|
| R1 | Archive date ("Archiviert am 12. Okt.") | Shown in Flow-16b | Add **one optional field `archivedAt: Date?`** to `ClothingItem` (lightweight migration). Set on archive, cleared on restore |
| R2 | "… bis du sie wiederherstellst **oder löschst**" (16b) | No delete control drawn | Each archive row gets a trailing menu with **"Wiederherstellen"** and **"Endgültig löschen"** (destructive, confirmation dialog). Deleting removes the item **and** its image file; outfits and wear logs keep existing without that item |
| R3 | "Als getragen markieren" on Kleidungsdetail (16) | Primary action | Records a wear entry for **this single item** (an outfit with one item), max. one per item per day, undo like H-03 |
| R4 | "3 passende Outfits" and "So passt alles zusammen" (16) | Example values | Count = number of distinct outfits the engine can build **with this item** today (new filter-only engine API, no scoring change); the image/link shows the best of them → Outfitdetail |
| R5 | Profile header with photo and name "Lea · Berlin" (21) | Avatar + name | **No name, no photo** (O14). Header = title "Dein Vestire." + weather place as subtitle |
| R6 | "Sprache" rows (21, 23) | Deutsch › | **Omit** — the app is German only in v1 |
| R7 | "Kontrast erhöhen", "Bewegung reduzieren", "Textgröße" (23) | Own settings | Show the **system state read-only** ("An"/"Aus"/"Systemstandard") with a link to iOS Settings; the app follows the system (P-05/Q-01). Only "System / Hell / Dunkel" is an in-app setting |
| R8 | "Selfies und Farbprofil löschen" (22) | Button label | Keep the label (it matches A-02/P-01 wording); it deletes the colour profile, consent and any in-flight analysis — selfies are never stored, the confirmation says so |
| R9 | "Für Wetter wird die gewählte Stadt übermittelt" (22) and P-02 "nur Stadt" | City | Text must match the code: **"Für das Wetter wird nur ein auf etwa 10 km gerundeter Standort oder die von dir gewählte Stadt an den Wetterdienst Bright Sky übermittelt – niemals dein Selfie."** |
| R9a | iCloud backup and city search (decided 14 Dec 2026) | "Alle Daten bleiben auf deinem iPhone" | Wardrobe, photos and colour profile stay **in** the device backup, so the wardrobe survives a new iPhone, and the text says so: **"Nutzt du iCloud-Backup, sind sie auch in deinem Backup enthalten."** "Dein Farbprofil bleibt auf diesem Gerät" became **"Vestire lädt dein Farbprofil nicht hoch."** The city search uses Apple's geocoding; R9 ends with **"Suchst du selbst nach einer Stadt, geht dein Suchbegriff an Apple."** The texts are in `PrivacyCopy.swift` |
| R10 | Analytics (TelemetryDeck in `CLAUDE.md`) | — | **No analytics in v1.** Remove TelemetryDeck from the stack, so the privacy screen can truthfully say "keine Daten an Dritte außer der Wetterabfrage" |
| R11 | Statistik entry point | Profil → "Deine Statistik" (21) | Profil row as in Figma **and** a card on Entdecken linking to it (the Statistik tab was removed in D1) |
| R12 | "Dein Stil: entspannt & klar" card (18) | Free text | **Omit in v1** — no reliable basis in the data |
| R13 | Bookmark icon on outfit cards (18) | Shown | **Omit** until favourites exist |

### 6.1 Flow-16 · Kleidungsdetail (`50:744`) — K-07 #19
Nav: back · "Kleidungsdetail" · `…` (menu: "Bearbeiten", "Teil archivieren"). Content gap 16:
- Image 240 × 240, r24 (cut-out on `surface/card`, else photo; no image → colour swatch + symbol).
- Name 28 SB · "<Marke> · <Größe> · <Kategorie plural>" 14 R secondary · details "<Art> · <Ausschnitt> · <Ärmel> · <Länge>" 14 R secondary (I3; no line without details) · "<Farbe> · <Saisons>" 13 R secondary (omit empty parts).
- Two stat cards side by side (gap 16, `surface/card`, r24, p16): big number 28 SB ("12×" / "3") + 13 R secondary label ("getragen" / "passende Outfits").
- "Passt zu deinen Farben" 20 SB + palette swatches 64 × 48 r12 with 11 R name below (hidden without a colour profile). Item outside the palette (I1): heading "So kombinierst du <Farbfamilie>", sentence "Besonders schön mit <A> und <B> aus deiner Palette." 14 R `text/primary`, then the same swatches.
- "Zuletzt getragen" 20 SB + up to 3 dates 14 R secondary, "·"-separated ("Noch nie getragen" if none).
- "So passt alles zusammen" 20 SB + flat-lay of the best outfit 354 × 200 r24 + link "<Outfittitel> →" 16 SB → Outfitdetail (17).
- "Teil verwalten" 20 SB · "Bearbeiten" (Secondary) · "Teil archivieren" (Tertiary) · note 14 R secondary: "Archivierte Teile verschwinden aus Vorschlägen und lassen sich unter Kleiderschrank → Archiv wiederherstellen."
- Action bar: "Als getragen markieren" (Primary, R3); after wearing: "Heute getragen ✓" + undo.
- No price or cost-per-wear anywhere (K-07).
- Entry: tap a tile in the Kleiderschrank grid.

### 6.2 Flow-16a · Archivieren bestätigen (`62:653`) — K-09 #21
Centered dialog 338 wide, `surface/card`, r24, padding 24, gap 12, over a dim layer:
- "<Name> archivieren?" 20 SB
- "Das Teil verschwindet aus Kleiderschrank und Vorschlägen. Trageverlauf und Statistik bleiben erhalten." 16 R secondary
- "Wiederherstellen kannst du es jederzeit unter Kleiderschrank → Archiv." 13 R secondary
- "Archivieren" (Primary) · "Abbrechen" (Tertiary). After archiving: back to the grid with an undo toast ("Archiviert" · "Rückgängig").

### 6.3 Flow-16b · Archiv (`62:732`) — K-09 #21
Entry: Kleiderschrank header `…` → "Archiv (n)" (hidden when empty). Nav: back · "Archiv".
- "Archiv" 34 SB · "<n> Teile · erscheinen nicht in Vorschlägen" 16 R secondary.
- Rows `surface/card`, r16, padding 12, gap 12: image 64 r12 · name 16 R + "Archiviert am <d. MMM> · <n>× getragen" 13 R secondary · trailing "Wiederherstellen" 13 R `action/primary` (+ menu with "Endgültig löschen", R2).
- Footnote 13 R secondary: "Archivierte Teile bleiben gespeichert, bis du sie wiederherstellst oder löschst." (R9a)
- Empty: VEmptyState "Das Archiv ist leer."

### 6.4 Edit (K-08 #20)
"Bearbeiten" opens the Flow-14 form ("Fast im Schrank." → title "Teil bearbeiten") with the current values, no "Vorgeschlagen" hints, button "Änderungen speichern". Photo can be replaced ("Foto ändern" → add-flow source choice; old file deleted after saving). Changes show immediately in grid, detail and today's suggestion.

### 6.5 Flow-08 · Andere Outfits (`51:271`) — H-02 #9
Nav: back · "Andere Outfits".
- "Heute auch schön." 34 SB · "Neue Kombinationen. Alles schon deins." 16 R secondary.
- Selected outfit card: `surface/card`, r24, padding 12, gap 8, **1 pt `action/primary` border**; flat-lay 330 × 152 r16 · title 19 SB + `checkmark.circle` 24 · "Ausgewählt · <n> Teile · <Anlass> · <Wetter>" 13 R secondary.
- Alternatives (≥ 2): no card; flat-lay 354 × 152 r24 · title 19 SB · "<n> Teile · <kurze Begründung>" 13 R secondary. Tap selects.
- Action bar: "Dieses Outfit wählen" (Primary) → replaces today's suggestion on Heute and pops back.
- Entry: "Anderes Outfit" on Heute and Outfitdetail.

### 6.6 Flow-17 · Outfitdetail (`50:351`) — H-05 #12
Nav: back · "Outfitdetail".
- Flat-lay 354 × 224 r24 · title 28 SB · "<n> vertraute Teile. Eine frische Kombination." 14 R secondary.
- "Diese <n> Teile sind dabei" 20 SB + row of item thumbnails 83 × 88 r12 with 12 R name (tap → Kleidungsdetail).
- Text button "Ohne Accessoire" / "Mit Accessoire" below the thumbnails (I7), only while the outfit isn't worn yet and there is one to take off or put back.
- Harmony card `surface/brand-subtle`, r24, p16: "Harmonisch für deinen <Farbtyp>" 16 SB + explanation 14 R (template from palette families; without profile: "Ruhige Kombination mit <n> Akzentfarbe(n)").
- Suitability row: "✓ <Wetter>" · "✓ <Termine>" 13 R (only what is known).
- Weather card (as on Heute) and, with P-04, the next event card.
- Palette swatches row (as in 6.1).
- Action bar: "Anderes Outfit" (Secondary) | "Angezogen" (Primary), side by side.
- Entry: tap the outfit card on Heute; the "Alle Gründe" link stays the 07.1 sheet.

### 6.7 Flow-07.1 · Warum dieses Outfit? (sheet `86:610`)
Sheet `surface/card`, padding 8/20/28/20, gap 14, grabber; header "Warum dieses Outfit?" 24 SB + "<Titel> · <n> Teile" 14 R secondary + close 44.
Reason rows (gap 14; icon tile 40 r12 + overline 12 SB secondary uppercase + 15 SB headline + 14 R text): WETTER (`surface/warm`), TERMINE, DEINE FARBEN (with 22 pt swatch dots), ABWECHSLUNG ("<Teil> seit <n> Tagen nicht getragen"). Show only rows that apply.
Divider · "Passt das zu dir?" with "Ja, passt" / "Eher nicht" (stored as feedback, no rule change in v1) · lock note 13 R: "Vestire schlägt vor, du entscheidest. Die Farbeinordnung ist illustrativ, nicht wissenschaftlich. Alles wird auf deinem iPhone berechnet." · "Verstanden" (Primary).

### 6.8 Flow-18 · Entdecken (`50:818`) — E-01 #22
Header row: wordmark "vestire" + "Entdecken".
- "Mehr aus deinem Stil." 34 SB · "Inspiration beginnt in deinem Kleiderschrank." 16 R secondary.
- Palette card (`Vestire/PaletteCard`, `surface/card`, r24, padding 24, border): "Deine Farbrichtung" + type name + "<Eigenschaften> Nuancen für deinen Alltag. Deine illustrative Farbrichtung." + swatches. Without profile: prompt card → analysis.
- "Zusammen noch schöner" 21 SB + colour-idea rows (image 144 × 136 r24 + title 19 SB "Creme trifft Camel" + 14 R text + "Kombination ansehen →" 14 SB) → Flow-19. Only pairs of palette colours that exist in the wardrobe.
- Statistik card linking to Flow-20 (R11).
- "Neu kombiniert, nicht neu gekauft" 21 SB + outfit cards (`surface/card`, r24, p16, border): flat-lay 322 × 208 r16 · title 18 SB · "<n> Teile aus deinem Kleiderschrank" 14 R · pills 12 SB ("Alltag", "Passt zu deiner Palette").
- No shopping, no prices, no links to shops (E-01).

### 6.9 Flow-19 · Farbkombination (`50:869`)
Nav: back · "Farbkombination". "<Farbe A> trifft <Farbe B>." 34 SB · subtitle 16 R · flat-lay 354 × 252 r24 · colour pair (40 swatch r12 + 15 SB name, two columns) · "Darum funktioniert's" 21 SB + 16 R explanation (template) · card "Mit deinen vorhandenen Teilen" 15 SB + item names 14 R + optional tip 13 R secondary · pill "Passt zu <Farbtyp>" · Action bar "Diese Kombination anziehen" (Primary → wear flow H-03).

### 6.10 Flow-20 / 20a · Statistik (`50:916`, `62:818`) — E-02 #23, E-03 #24
Nav: back · "Statistik". "Mehr getragen." 34 SB · "Letzte 30 Tage" 14 SB + date range 12 R secondary.
- Usage card `surface/brand-subtle`, r24, p16: "67 %" **48 SB** + "deiner Garderobe getragen · 32 von 48 Teilen" 15 R; bar 8 high r8 (used `action/primary-pressed`, rest `surface/card`).
- Two stat cards: "58 Trageeinträge" (`surface/card`) · "8 Teile wiederentdeckt" (`surface/brand-subtle`; = items worn again after ≥ 30 days).
- "Getragen im Verlauf" 16 SB + "Einträge" 12 R: 4 weekly bars (value label 12 R above, bar `accent/line`, current week `action/primary-pressed`), labels "Woche 1–4" 11 R. Use Swift Charts.
- Most worn: image 64 r12 + "Dein meistgetragenes Teil" 16 SB + "<Name> · <n>× getragen" 13 R.
- Average card: "Durchschnittlich getragen pro Teil" 16 SB + "1,8×" 24 SB + explanation 13 R.
- Rarely worn card: image 88 r16 + "Dein <Name>" 16 SB + "<n>× getragen · Lust auf ein Wiedersehen?" 13 R + "Neu kombinieren" (Secondary → Entdecken/Andere Outfits with that item).
- Footnote: "Mehr aus Vorhandenem machen – ganz ohne Vergleich und ohne Kaufdruck."
- No prices, no comparison with others (E-02).
- **Empty (20a, < 3 entries):** 64 circle with chart icon · "Noch keine Statistik." 20 SB · "Markiere Outfits als getragen. Nach den ersten Einträgen siehst du hier, was du oft und was du selten trägst." 16 R · progress card "<n> von 3 Einträgen bis zur ersten Auswertung" + bar · "Zum heutigen Outfit" (Primary → Heute tab) · "Ganz ohne Vergleich mit anderen." 13 R.

### 6.11 Flow-21 · Profil (`50:1000`)
Header: wordmark + "Profil". "Dein Vestire." 34 SB (R5: no avatar/name; weather place as 14 R secondary subtitle).
Grouped sections with 13 SB uppercase overline and `VListRow`s (icon 20 + label 16 R + value 13 R secondary + chevron):
- DEIN STIL: Farbprofil (<Typ>) · Deine Statistik (Letzte 30 Tage)
- DEIN ALLTAG: Wetter (<Ort> / Aus) · Kalender (<Kalender> / Nicht verbunden)
- APP & DATENSCHUTZ: Datenschutz · Erscheinungsbild (System/Hell/Dunkel)
- Footer "Vestire · Version <x.y>" 12 R secondary.

### 6.12 Flow-22 · Datenschutz (`50:1095`) — P-01 #25, P-02 #26
Nav: back · "Datenschutz". "Deine Daten bleiben deine." 34 SB.
- Card `surface/brand-subtle`, r24, p16: shield 32 + "Privat. Auf deinem iPhone." 20 SB · privacy line.
- "Kein Selfie-Upload." 20 SB + "Dein Selfie wird nur lokal verarbeitet, nie hochgeladen und nicht für das Training von Modellen genutzt. Dein Farbprofil bleibt auf diesem Gerät." 16 R.
- "Du entscheidest, was du teilst." 20 SB + rows Kalenderzugriff (An/Aus) · Wetterstandort (<Ort> · automatisch/manuell) + note (R9 wording).
- Retention (P-01 AC): "Alle Daten bleiben auf deinem iPhone, bis du sie hier löschst oder die App entfernst. Selfies werden nie gespeichert." 13 R.
- "Löschen heißt löschen." 20 SB + "Entferne Selfies und Farbprofil von diesem iPhone. Deine Kleidung bleibt erhalten. Alle App-Daten kannst du separat löschen; vorher fragen wir zur Bestätigung." 14 R + "Selfies und Farbprofil löschen" (Secondary) + "Alle App-Daten löschen" (Tertiary, destructive confirmation; deletes SwiftData store, all image files, UserDefaults, caches → app restarts at onboarding).
- Status of calendar and location must be identical on Profil, Datenschutz and Heute (P-02) — read from one shared source.

### 6.13 Flow-23 · Erscheinungsbild (`50:1156`) — P-05 #29
Nav: back · "Erscheinungsbild". "So fühlt sich Vestire an." 34 SB.
- Segmented pills (48 high, r full, padding 12/16, border): "System" · "Hell" · "Dunkel" (selected `surface/brand-subtle` + "✓", 14 SB).
- Two previews 170 × 218 r20 (light / dark mini Heute; selected one with `action/primary` border) — greeting text without name.
- Note "„System" folgt der Darstellung deines iPhones. Deine Auswahl gilt für die ganze App." 13 R.
- LESBARKEIT rows read-only (R7): Textgröße · Kontrast erhöhen · Bewegung reduzieren + note "Vestire unterstützt die Textgröße und Bedienungshilfen deines iPhones." No language section (R6).

### 6.14 Flow-24 / 24a · Kalender (`50:1228`, `61:726`) — P-04 #28
Nav: back · "Kalender". "Dein Tag im Blick." 34 SB.
- Card `surface/brand-subtle`: calendar-check 28 + "Optional: Nur Uhrzeit und Anlass helfen bei Outfitideen. Vestire ändert keine Termine und lädt sie nicht hoch." 15 R.
- "Deine Kalender auswählen" 20 SB + one row per EventKit calendar ("Ausgewählt" + check / "Nicht ausgewählt").
- Example events block (before connecting) · note "Die iOS-Freigabe folgt erst beim Verbinden. Zugriff jederzeit in den Einstellungen widerrufbar."
- Action bar: "Ausgewählte Kalender verbinden" (Primary → EventKit read access) · "Ohne Kalender fortfahren" (Tertiary).
- **Built (#28):** iOS lists calendars only after access is granted, so the list appears after "verbinden"; before that the block says so. Connected: the example block becomes today's events, the actions become "Fertig" and "Kalender trennen". Event context = calendar name (no style label like "Entspannt elegant", there is no basis for it in v1).
- **24a (denied):** 64 circle + "Kein Kalenderzugriff." 34 SB + "Vestire funktioniert auch ohne Termine. Vorschläge richten sich dann nach Wetter und Farbprofil." + hint card "Vestire liest nur Uhrzeit und Anlass, ändert nichts und lädt nichts hoch. Den Zugriff kannst du jederzeit in den iOS-Einstellungen erlauben." · "In Einstellungen erlauben" (Primary) · "Ohne Kalender weiter" (Secondary).

### 6.15 Flow-09a · Outfit teilen (sheet `62:377`) — P-06 #30 (Kann)
Sheet: "Outfit teilen" 20 SB · share card (`surface/background`, r20, p12: flat-lay 330 × 180 r12 + "Mein Outfit" 16 R + "vestire" 13 R; not the outfit title, which can name an appointment) · hint `surface/brand-subtle`: "Geteilt wird nur dieses Bild – kein Selfie, kein Farbprofil, kein Standort." · "Teilen …" (Primary → system share sheet with the rendered image) · "Abbrechen" (Tertiary).
