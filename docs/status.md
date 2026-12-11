# Project status — read this before starting work

_Last updated: 11 Dec 2026. Update this file at the end of every PR that changes what is done or what comes next._

Read `CLAUDE.md` first (stack, structure, rules), then this file. Requirements live in `docs/anforderungen.md` and as GitHub issues #1–#34; design rules and colour tokens in `docs/design.md`; phases in `docs/zeitplan.md`.

## Deadlines

| Gate | Date | Must be true |
|---|---|---|
| Gate 2 | **3 Jan 2027** | Core loop runs on a real iPhone: add item → outfit on Heute → mark as worn |
| Gate 3 | **17 Jan 2027** | All Muss issues closed |
| Launch | **1 Feb 2027** | TestFlight build, test plan passed |

The holidays (21 Dec – 3 Jan) run at roughly half capacity — plan for it.

## Done

| PR | What | Issues |
|---|---|---|
| #35 | Xcode project via XcodeGen, 3 local packages, colour tokens, `VButton`, `ReasonChip`, SwiftData models, `ImageStore`, CI | — |
| #36 | Kleiderschrank: grid, search, category chips, colour/season filter, empty and no-results states; `ColorFamily`, `WardrobeFilter`, sample data; `FilterChip`, `VEmptyState` | #17, #18 |
| #37 | Heute: outfit of the day. `OutfitEngine` v1 (deterministic score, ranked alternatives, reason sentence + chips), `OutfitRequest`, weather card, "Anderes Outfit", tab switching | #8 |
| #39 | Wetter: `WeatherService` (Bright Sky `/current_weather`, coarse location or manual city), offline fallback with last snapshot (max 24 h), "Wetter folgt" never blocks the outfit, Profil → Wetter switch and location choice | #27 |
| #40 | Anziehen mit Rückgängig: `WearTracker` (no stored wear count — counts and last-worn are derived from `WearLog`s, so undo is exact), one log per outfit per day, "Angezogen" state on Heute for the rest of the day, confirmation sheet "Gut angezogen." | #10 |
| #41 | Teil per Foto hinzufügen: `CutoutService` (Vision foreground mask on device → crop with padding → PNG with alpha), pure `CutoutRules` (no instance / coverage < 4 % or > 96 % → failure), add-item sheet (source → processing → result compare → failure with tips → details), "Ohne Freistellen speichern" stores the normalised JPEG, `ClothingTile` shows stored photos (async thumbnails + cache), DEBUG "Alle Teile löschen" removes image files, `ImageStore` path fix | #13, #14 |
| #42 | Angaben vorschlagen + Gespeichert mit Rückgängig: pure suggesters in Core (`CategorySuggester` lookup table, `DominantColor` k-means, `SeasonSuggester` heuristic, `NameSuggester` with German adjective endings), `ItemAnalysisService` (`VNClassifyImageRequest` + 64×64 pixel sample, off the main actor), details form with "Vorgeschlagen" hints, detected colour swatch, brand/size; `ClothingItem.brand` / `.size` (optional); "Ein Liebling mehr." with exact undo (item + file), "Noch ein Teil hinzufügen", "Zum Kleiderschrank" | #15, #16 |

## Next, in this order

1. **Figma design pass** — compare Kleiderschrank, Heute and the add-item flow (Flow-07, 10, 10a, 10b, 12–15) in the Simulator against Figma file `z1eEpZCqt8s9ExWdb9g64T` and fix spacing, tile style, button heights and copy.
2. **Onboarding and colour profile (#1–#7).**
3. Then #9 H-02 alternatives screen, #12 H-05 outfit detail, #19–#21 item detail / edit / archive, #22–#24 Entdecken & Statistik, #25–#26 privacy, #28 P-04 calendar.

## Open device tests — due 18 Dec 2026

Vision does not run in the Simulator, so these can only be checked on a real iPhone. Tick them off here (and in the PR) and file an issue for anything that fails.

**PR #41 — K-01 / K-02 (merged)**
- [ ] "Beispielfoto verwenden" (DEBUG) → result screen appears, "Freigestellt" shows the shirt without background; switching to "Original" shows the photo.
- [ ] "Weiter" → name → "Speichern" → tile shows the cut-out on the card background (no grey rectangle around it).
- [ ] "Foto aufnehmen": camera opens, garment on a plain surface → cut-out works; the photo is upright (portrait and landscape).
- [ ] "Aus Mediathek wählen" with a real iPhone photo (HEIC) → cut-out works.
- [ ] Photo of a busy scene (or fabric filling the whole frame) → K-02 screen; "Ohne Freistellen speichern" saves the original.
- [ ] "Abbrechen" during "Wird freigestellt …" returns to the source screen without a crash.
- [ ] Rough timing: how long "Wird freigestellt …" stays visible.
- [ ] VoiceOver: buttons and images are read sensibly; "Freigestellt" / "Freistellen hat nicht geklappt" are announced.
- [ ] Relaunch → photos still shown.

**PR #42 — K-03 / K-04**
- [ ] Real photos of a jacket, jeans, sneakers and a bag → category pre-selected with "Vorgeschlagen" (Jacke, Hose, Schuhe, Accessoire). A T-shirt or skirt is expected to get *no* category (Vision has no label for them) — note what it gets.
- [ ] Detected colour ("Erkannt: …") matches the garment, for a cut-out and for "Ohne Freistellen speichern".
- [ ] Jacket or boots → Herbst + Winter pre-selected; sandals → Frühling + Sommer; jeans → all four.
- [ ] Suggested name reads correctly (e.g. "Blaue Jacke", "Schwarze Schuhe"); after typing your own name, changing category/colour no longer overwrites it.
- [ ] "Angaben werden vorgeschlagen …" disappears quickly (note the time); the form is usable meanwhile.
- [ ] Save → "Ein Liebling mehr." is announced by VoiceOver; "Rückgängig" removes the item from the grid and returns to the filled-in form.
- [ ] "Noch ein Teil hinzufügen" starts again at the source choice; "Zum Kleiderschrank" closes the sheet.
- [ ] Existing items from an older build are still there after updating (SwiftData lightweight migration for `brand` / `size`).

## Known gaps and decisions

- **Figma not yet compared:** Kleiderschrank and Heute were built from `docs/design.md` rules, not from the Figma frames (Flow-07, 10, 10a, 10b). Spacing, tile style and button height may need adjusting — compare in the Simulator against Figma file `z1eEpZCqt8s9ExWdb9g64T`.
- **Wear tracking:** Heute shows today's latest worn outfit instead of a suggestion; today's logs are left out of `recentlyWorn`, so wearing or undoing never changes today's suggestion. Undo deletes only the `WearLog`; the `Outfit` stays (it may get more logs or become a favourite). Use `WearTracker.wearCounts` / `lastWorn` for Statistik (#22–#24) — don't add a counter field.
- **Snow currently shows as rain:** `WeatherContext` has no snow flag, so snowfall (precipitation > 0) sets `isRaining` and the card says rain. Add a snow case if the engine should treat it differently (e.g. boots).
- **Engine inputs prepared, not connected:** `.occasion` (→ P-04), `.palette` (→ A-06 colour profile).
- **Cut-out needs a real iPhone:** in the Simulator Vision fails with "Could not create inference context", so the flow always lands on the K-02 failure screen there — that is expected. The success path is covered by an opt-in test on the Mac (`VESTIRE_VISION_TESTS=1 swift test --package-path Packages/VestireServices`) and must be checked on device. DEBUG builds have "Beispielfoto verwenden" (bundled `sample-garment.jpg`, excluded from Release via `EXCLUDED_SOURCE_FILE_NAMES`).
- **Photos on disk:** cut-outs are stored as `.png` (shown fitted on `VColor.card`), photos saved without cut-out as `.jpg` (shown filling the tile) — `ItemImage` decides by extension. Only one file per item; nothing is written to temp. Any future item delete (#21 archive/delete) must also call `ImageStore.delete`.
- **Suggestions (K-03):** Vision's classifier has no label for skirts, shirts/T-shirts, plain dresses, shorts or tank tops (checked against all 1303 identifiers; a test keeps `CategorySuggester.table` in sync). So Rock is never suggested, tops only via hoodie/polo, and the summer heuristic uses sandal/swimsuit/sunhat. No confident label → no category pre-selected (Save stays disabled until the user picks one). In the Simulator — and for the drawn sample photo even on a Mac — no category is suggested; colour and name still are (pixel analysis doesn't need Vision). The name follows category and colour until the user types.
- **Undo after saving (K-04)** keeps the photo in memory and returns to the filled-in form; the item and its image file are deleted. `ClothingItem` gained optional `brand` and `size` (lightweight migration, no price field).
- **Tiles without a photo** (sample data) still show the garment colour + a category SF Symbol. Symbol names are in `ClothingCategory+UI.swift`.
- **Project file:** `Vestire.xcodeproj` is generated by XcodeGen and not committed. After adding files or pulling, run `xcodegen`. Add new source files under `Vestire/` or a package — never edit the project file by hand.
- **Signing:** each person's team ID goes in `Config/Local.xcconfig` (gitignored).
- **DEBUG helpers:** 🔨 menu in Kleiderschrank (insert/delete sample data, delete also removes photo files), "Beispielfoto verwenden" in the add-item sheet, ☁️ menu on Heute (simulate weather). Wrap any new debug UI in `#if DEBUG` and give `#else` a harmless fallback — CI builds Release too.

## Workflow

- One branch per issue: `feature/<issue>-<short-name>`, PR into `main`, `Closes #<n>` in the PR body.
- PR evidence: small JPEG screenshots in `docs/screenshots/<issue-short-name>/` (one subfolder per issue).
- Before opening a PR: build, run tests (`⌘U` or `swift test --package-path Packages/VestireCore`), check previews in Light and Dark.
- CI (GitHub Actions, macOS) runs package tests, a Debug build and a Release build on every PR — it must be green before merging.
- Logic goes in `VestireCore` (pure, tested); platform and network code in `VestireServices`; views in `Vestire/Features/<Area>/`.
