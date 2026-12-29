# Project status — read this before starting work

_Last updated: 29 Dec 2026. Update this file at the end of every PR that changes what is done or what comes next._

Read `CLAUDE.md` first (stack, structure, rules), then this file. Requirements live in `docs/anforderungen.md` and as GitHub issues #1–#34; design rules and colour tokens in `docs/design.md`; phases in `docs/zeitplan.md`.

## Deadlines

| Gate | Date | Must be true |
|---|---|---|
| Gate 2 | **3 Jan 2027** | Core loop runs on a real iPhone: add item → outfit on Heute → mark as worn |
| Gate 3 | **17 Jan 2027** | All Muss issues closed |
| Hand-in | **3 Feb 2027, 23:59** | Release candidate runs on a real iPhone, test plan passed, Beleg complete |

TestFlight and the App Store are not part of the plan: the assignment (section 2) excludes publishing, and V1 asks for an app that runs on an emulator or a device.

**Release state (29 Dec 2026):** `v1.0.0-rc6` is the current release candidate and passed its full run in the simulator (two of the five parts only on a repeat). The last device test (T1–T11, 20 Dec 2026, iPhone 13) was on `v1.0.0-rc2`. **The device test of the current version is still open.**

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
| #44 | Design system v2 (decisions D1–D7 in `docs/design-specs.md`): `VFont` type scale with Dynamic Type, `VSpacing`/`VRadius`/`VSize`, `VButton` spec, new components (`VIconButton`, `CategoryChip`, `FilterChip`, `ReasonChipGroup`, `VToast`, `VFormInput`, `VChecklistRow`, `VListRow`/`VListGroup`, `VPageHeader`, `VActionBar`, `VCard`), component gallery; 4 tabs (Heute, Kleiderschrank, Entdecken, Profil — Statistik moves into Entdecken) | — |
| #45 | Design pass, screens per spec §3: Heute (greeting by time of day, "Dein Tag" card, outfit card with title + flat-lay + interactive reasons, "Alle Gründe" sheet, sticky action bar), Erststart checklist (07b/07c), "Gut angezogen." full screen (09), Kleiderschrank header/search/filter chips/tiles with "<Farbe> · <n>× getragen" (10, 10a, 10b), add sheet with "Manuell hinzufügen" (12), Freistellen side by side (13, 13a), Angaben as list rows with pickers (14), Gespeichert with undo toast (15). Core: deterministic `OutfitEngine.title(for:)` (scoring unchanged), `Greeting`, `StarterChecklist` | — |
| #46 | Visual QA of the 11 design-pass screens against Figma (Light, Dark, largest text size): all High and Medium differences fixed. `VFont` has Figma line heights and size caps for headings, buttons and chips; new `VAdaptiveStack`, `EmptyRailIllustration`. Full list and open Low items in `docs/design-qa.md` | — |
| #47 | Specs for onboarding and colour profile (`docs/design-specs.md` section 5, decisions O1–O7) | — |
| #48 | Rain forecast: Bright Sky `/weather` for the rest of today → `WeatherContext.rainStartsAt` (first hour ≥ 0.1 mm before 22:00, `RainForecast` in Core); jacket rule, chip and weather card "Regen ab 15 Uhr". If only the forecast fails, the last known rain hour of today is kept | #27 |
| #49 | Onboarding part A, questionnaire path: 01 Willkommen → 02 Dein Alltag → 03 Deine Farben → 03a Fragebogen → 06 Farbprofil → 06a Passt das zu dir?, plus consent sheet, 04a Kamera nicht erlaubt and a "Selfie folgt" placeholder. Core: `ColorType` with palettes, `ColorQuestionnaire`, `ColorFeedback`, `ColorExplanation`, `OutfitRequest.paletteWeight`; Services: `ColorProfileStore` (UserDefaults). Profil → Farbprofil, prompt on Heute without a profile, suggestions use the palette | #1, #3, #6, #7, part of #4 |
| #50 | Onboarding part B, selfie analysis: 04 Selfie (live front camera, library), 05 Analyse, 05a Analyse unterbrochen, selfie as draping picture on 06. Core: `LabColor`, `SelfieClassifier`, `SelfieThresholds`; Services: `ColorAnalysisService` (Vision), `SelfieCamera`, `ColorProfileStore.runningStep`. Profil → Farbprofil offers "Selfie-Analyse" and "Fragebogen" | #2, #4, #5 |
| #54 | UI test target `VestireUITests` (8 tests, see "Testing") with its own data via DEBUG launch arguments, workflow `ui-tests.yml`; "Noch kein Farbprofil" is the first card on Heute in every state; on-disk test that the wardrobe survives a relaunch | #11, #33 |
| #51 | Onboarding decisions O8–O17: label by profile source, "schon kräftig" note, explicit colour families for the palettes, weather-only prompt on Heute, new consent text, "Licht und Bild prüfen" while running | — |
| #52 | `ColorFamily(_:)` handles muted and dark colours (forest green, olive, dusty rose, lavender, mustard, rust), so garments match the palettes; consistency test against O13 | — |
| #56 | Kleidungsdetail (16) from a tap on a tile: wear count, matching outfits, palette, last wear dates, "Als getragen markieren" with undo. "Teil bearbeiten" with photo replacement. Archive with confirmation (16a) and undo toast, Archiv (16b) with restore and delete for good. Core: `ItemStats`, `WearTracker.wearSingle`, `OutfitEngine.suggestions(containing:…)`, `ClothingItem.archivedAt` with migration test; Services: `WardrobeStore`; design system: `VDialog`, `overlay/scrim` | #19, #20, #21, #34 |
| #57 | Andere Outfits (08): current outfit plus alternatives with a short reason, "Dieses Outfit wählen" replaces the suggestion on Heute for the day. Outfitdetail (17) from Heute and Kleidungsdetail: items, colour harmony, weather, "Anderes Outfit" and "Angezogen". "Warum dieses Outfit?" (07.1) with only the rows that apply and "Passt das zu dir?". Core: `OutfitEngine.alternatives(to:…)`, `shortReason`, `ColorHarmony`, `TodayChoice`, `WearTracker.longestUnworn`; Services: `TodayStore`. No schema or scoring change | #9, #12 |
| #58 | UI tests split: scheme `VestireSmokeTests` on every push to `main`, all tests every night and by hand | — |
| #59 | Profil (21) with grouped rows and Datenschutz (22) with checked sentences, "Selfies und Farbprofil löschen" and "Alle App-Daten löschen" (the app starts at the onboarding again without a relaunch). Services: `DataEraser`, `StorageLocations`, `AppDefaults`, `PermissionStatus`; app: `AppSession`. `PrivacyAuditTests` read the source code and fail for unregistered keys, storage and network calls | #25, #26 |
| #61 | Erscheinungsbild (23): System / Hell / Dunkel for the whole app, readability settings of iOS shown read-only. Accessibility: stronger colours for "Kontrast erhöhen", visible outlines on all controls, no animations with "Bewegung reduzieren", 44 pt tap areas, VoiceOver labels; `ContrastTests`, `MotionAuditTests`, `TypographyTests` and audits of every screen in Light and Dark | #29, #32 |
| #62 | Statistik (20) for the last 30 days: share of the wardrobe worn, entries, rediscovered items, 4 weekly bars (Swift Charts), most worn item, average, a rarely worn item with "Neu kombinieren" (only outfits with that item); empty state (20a) below 3 entries. Opens from Profil and Entdecken. Core: `WardrobeStats` (pure); no schema or scoring change | #23, #24 |
| #63 | Entdecken (18): palette card, "Zusammen noch schöner" (pairs of palette colours from the user's own items), Statistik card, "Neu kombiniert, nicht neu gekauft" (outfits never worn before); Farbkombination (19) with explanation and "Diese Kombination anziehen". Next steps for no profile, fewer than 3 items and no colour pair. Core: `ColorIdea` (pairs and text templates), `OutfitEngine.newOutfits`, `suggestions(containingAll:)`. `NoShoppingTests` reads the texts of Entdecken. No schema or scoring change | #22 |
| #65 | Kalender (24, 24a): EventKit **read-only**, full access requested only on "Ausgewählte Kalender verbinden" (Profil → Kalender, Datenschutz → Kalenderzugriff, onboarding step 02 "Meinen Alltag verbinden"). Choice of calendars (birthdays off by default) in `CalendarStore` (UserDefaults, cleared by "Alle App-Daten löschen"); denied, restricted and write-only access lead to "Kein Kalenderzugriff." with "In Einstellungen erlauben". Heute shows the next 2 events; the most relevant one becomes `OutfitRequest.occasion` (TERMINE row, ✓ line and event card on Outfitdetail, prompt-card text, O12 reverted). Events explain the outfit but don't choose it: no scoring or schema change. Core: `DayEvent`/`DayEvents` (today in the user's time zone). `PrivacyAuditTests` check that only `CalendarService.swift` uses EventKit, writes nothing and logs no titles | #28 |

## Team — who is working on what

Ownership and workflow: see `CONTRIBUTING.md`. **Each person updates only their own row** at the end of a PR (avoids merge conflicts).

> **The split is paused for now (since 13 Dec 2026): @AjS04 builds all modules.** The other rows are marked "pausiert" and keep the planned ownership for later.

| Person | AI | Modules | Now | Next |
|---|---|---|---|---|
| @AjS04 (lead) | Claude Code | **All modules for now**; before: Heute, Engine, design system, integration, reviews | Beleg-Ergebnisse (open items above); polish after the device test (#115–#118) | Device test T1–T11 passed (#114); layout audit #115, look and feel #116, engine analysis #117, Figma list #118 |
| @Phxn-tom (pausiert) | Codex | Kleiderschrank, Entdecken & Statistik | pausiert | #22–#24 Entdecken & Statistik (#19–#21 are done, #56) |
| @Jitvan25 (pausiert) | Gemini | Profil & Datenschutz, accessibility | pausiert | #28 (#25, #26, #29 and #32 are done) |

## Beleg-Ergebnisse A1–V2

The Beleg brief (Mobile Anwendungen, Hr. Omer, due **3 Feb 2027**) asks for Flutter + Riverpod; Swift/SwiftUI was approved on 15 Dec 2026. The documents for the examiner are in `docs/beleg/` (German). Issues #66–#71, one PR each, all merged.

**Tests for rc6:** 531 unit tests (VestireCore 368, VestireServices 150, DesignSystem 13) and 76 UI tests (smoke 9; 11 of them run the accessibility tests again at the largest text size). The new ones include the weather staleness rules, item and city search validation, the camera decision in the add flow, stored photos without location metadata, an outfit without a colour profile, the stale weather card (`HeuteUITests.testStaleAndMissingWeather`) and the end-to-end journey (`JourneyUITests.testCriticalJourney`). Regenerate the matrix with `python3 scripts/testmatrix.py` whenever tests change.

| Deliverable | What | Where | State |
|---|---|---|---|
| Abschnitt 1, P3 | Stack deviation, Riverpod → `@Observable` mapping, audit of logic in views | `docs/beleg/stack-abweichung.md`, PR #72 | done; the options of Andere Outfits moved to Core and `OtherOutfitsModel` (#82), the other screens stay as they are |
| P4 | Repository → stores and services | `docs/beleg/stack-abweichung.md` | done |
| P5 | Loading / error / empty / stale per screen | `docs/beleg/zustaende-und-validierung.md`, PR #74 | done |
| P6 | Validation per input field, inline messages, unit tests | `docs/beleg/zustaende-und-validierung.md`, PR #74 | done |
| P7 | Unit tests (Swift Testing) and UI tests (XCUITest) instead of flutter_test | `docs/beleg/testmatrix.md` | done |
| P2 | Create, show, edit, delete audited; crash fixed when an item is deleted while its details are open | `docs/beleg/crud.md`, `WardrobeUITests.testFullItemCycle` | done |
| V2 | Security and privacy: file protection, no logs, `PrivacyInfo.xcprivacy`, HTTPS only, no secrets in the history | `docs/beleg/sicherheit-datenschutz.md` | done; reading the files of a locked iPhone is a device test |
| V2 | Accessibility: audits in Light, Dark, largest text and increased contrast; findings with severity and status | `docs/beleg/barrierefreiheit.md`, `docs/screenshots/beleg/a11y/` | done; the walk-through with VoiceOver switched on is a device test |
| Design | Every screen compared with Figma in Light and Dark; deviations with reason and decision ID | `docs/beleg/abweichungen.md`, `docs/screenshots/beleg/screens/` | done |
| G3, P9 | Component states Standard, Laden, Fehler, Deaktiviert; DEBUG page Profil → Komponenten | `docs/beleg/komponenten.md`, screenshots in `docs/screenshots/beleg/komponenten/` | done (code and Figma, 18 Dec) |
| D3 | "veraltet" weather with "Stand", retry, refresh rules (launch, foreground after 30 min, pull-to-refresh) | `docs/beleg/datenaktualisierung.md`, PR #73, screenshots in `docs/screenshots/beleg/` | done |
| D4 | Data collection per device feature | `docs/beleg/datenerhebung.md`, PR #75 | done; the ✕ gap on step 01 is fixed too |
| V2 | Test matrix generated from test names, end-to-end test `JourneyUITests.testCriticalJourney` | `docs/beleg/testmatrix.md`, `scripts/testmatrix.py`, PR #76 | done |
| Abgabe | README "App starten", history clean, sources and AI tools, contributions | `README.md`, `docs/beleg/quellen-und-ki.md`, `docs/beleg/beitraege.md`, PR #77 | done; "Kurzbeschreibung" is for @AjS04 to write |
| Outfit teilen (P-06, #30) | Share an outfit as a picture; item names only when switched on; widget #31 closed as "Won't" | `docs/anforderungen.md` ("Nicht-Ziele in v1"), `docs/beleg/datenerhebung.md`, PR #94 | done |
| Release candidate | Known bugs and limitations with severity and workaround; tags `v1.0.0-rc1` to `v1.0.0-rc3`, `v1.0.0-rc5` and `v1.0.0-rc6`; rc4 was skipped (P4 not met, `testFullItemCycle` failed on GitHub) | `docs/beleg/bekannte-fehler.md`, #95 | done |
| D1 | Component diagram (Mermaid, checked against imports), decisions, risks, issue → requirement → PR → test table | `docs/beleg/architektur.md` | done |
| D2 | Project tree, navigation, vertical slice "Kleidungsstück anlegen" with file:line | `docs/beleg/grundgeruest.md` | done |
| P1–P9 | Each with "erfüllt durch" and "geprüft durch"; P1 navigation map (Mermaid), P8 git numbers | `docs/beleg/pflichtanforderungen.md` | done |
| V1 | `v1.0.0-rc6`: tag, commit, results of the full run, why rc4 was skipped, Muss/Soll shipped check | `docs/beleg/release-kandidat.md` | done |
| Brief overview | Every brief item (A1–V2, Abgaben 1–6, points, pass rules) quoted, with status and evidence | `docs/beleg/aufgabenstellung-uebersicht.md` | done |
| Test gaps | K-01, K-05 got UI tests, A-04, K-04 unit tests; all 33 implemented requirements have both kinds | `docs/beleg/testmatrix.md` | done |
| Known-bug fixes (rc2) | Category learns from corrections (K-03), remove a photo (K-08), snow on the weather card (P-03), pale neutrals and lilac colour families, multi-line name field at the largest text (Q-01) | PRs #103, #105, #107, #109, #111; `docs/beleg/bekannte-fehler.md` | done |
| Device test (V2) | T1–T11 on an iPhone 13 with iOS 27, 20 Dec 2026, on `v1.0.0-rc2`: all passed. File protection stays "im Code geprüft". Feedback (look and feel, suggestions, centred titles, alignment) goes to #115–#117 | `docs/beleg/geraetetest.md` | done on rc2; **open for the current version** |
| Non-code (@AjS04) | A1 project brief, A2 user research, G1 journeys + feasibility check in Figma, G2 usability test with ≥1 person by 4 Jan (@Phxn-tom; wireframes, prototype and script done, see `docs/beleg/lofi-test.md`; also gives V2 usability findings), A3 need → requirement → function table, Figma share for the examiner, Beleg PDF, Figma areas in `beitraege.md`, AI summary and sources in `quellen-und-ki.md` | `docs/beleg/aufgabenstellung-uebersicht.md` | **open** |

**Open from the Beleg work**
- [ ] Sources: the literature behind the four colour types and `SelfieThresholds`, and where `sample-garment.jpg` comes from (`docs/beleg/quellen-und-ki.md`).
- [ ] Device test: camera refused for Vestire → "Foto aufnehmen" shows "Die Kamera ist aus." with "In Einstellungen erlauben" and "Aus Fotos wählen" (new in PR #75; the simulator has no camera).

## Next, in this order

The modules "Einstieg & Farbanalyse" (#1–#7) and "Heute" (#8–#12) are complete, apart from the device tests below and the appointments (P-04). Open questions from it were decided on 12 Dec 2026 (O8–O17 in `docs/design-specs.md` 5.0).

**All Muss and Soll requirements are built** (the last one was #28 P-04, the calendar). The device test T1–T11 passed on 20 Dec 2026 on `v1.0.0-rc2` (`docs/beleg/geraetetest.md`) and is still open for the current version; what it did not cover stays in the list below.

1. **`v1.0.0-rc6` is tagged** on `2594948` (26 Dec 2026). Its full run was the nightly run [51919323707](https://github.com/AjS04/vestire/actions/runs/51919323707): all five parts green on this commit, but `features-2` and `audit-contrast` only on a repeat. In the first attempt the simulator lost two taps (the tests that didn't repeat a lost tap yet do so since #163 / PR #167, test code only, not part of rc6), and Apple's contrast check hung twice (cause not known). The nightly run of 27 Dec 2026 ([52079031984](https://github.com/AjS04/vestire/actions/runs/52079031984)) tested the same commit again: all five parts green, no test failed, no second tap; `audit-contrast` and `item-cycle` got no Mac from GitHub in attempts 1 and 2 and passed in attempt 3. Details: `docs/beleg/release-kandidat.md`. The item cycle still runs every night (`ui-tests.yml`); it was meant to stay until rc6. All 74 UI tests also ran on a local Mac on mains power after the merge of the four (25 Dec 2026): 72 passed, 1 skipped as usual, 1 failed (`AccessibilityUITests.testWardrobe`). The cause was a bug in the app, fixed with #159: when the toast "Archiviert" disappeared, SwiftUI rebuilt the screen and with it the open "Mehr" menu, which then lost a tap. Now only the toast depends on `JustArchived`; one UI test each for Kleiderschrank and Heute, so 76 in all.
   - **Nightly runs after rc6:** On 28 Dec 2026 ([52264189676](https://github.com/AjS04/vestire/actions/runs/52264189676), `4a03bf0`) `features-1`, `features-2`, `item-cycle` and `audit-contrast` passed; in `audit` two tests failed: the app crashed once (#172, cause unknown) and Apple's contrast check hung on Entdecken. On 29 Dec 2026 ([52486915131](https://github.com/AjS04/vestire/actions/runs/52486915131), `7697170`) `audit` and `audit-contrast` passed; `features-1`, `features-2` and `item-cycle` got no Mac from GitHub, so no test of these parts ran and none failed. Only docs changed between the two commits.
2. **Feature freeze since 24 Dec 2026:** only bug fixes and findings from the usability test (G2). Two exceptions: `WardrobeRepository` (P4, #141, merged) and the four changes after interview P1 (24 Dec 2026), see 3.
3. **After interview P1 (24 Dec 2026):** four issues, four PRs, each on the branch of the one before. **Reviewed on 25 Dec 2026 and merged on 25 Dec 2026** as PRs #154 to #157, after rc5. After the review, #151 got a fix for the name "Pullunder" and #152 the rules for ties, belts and calm colours (`OutfitEngine.goes(_:with:)`, `isCalm(_:with:)`). The numbers below are from before the review; all four together now have 531 unit tests (VestireCore 368, VestireServices 150, DesignSystem 13) and 74 UI tests.
   - #150 Colour trust (`feature/150-farbvertrauen`): no text judges clothes the user owns (`NoJudgingTests`), every garment gets its turn (rule V7, measured in `docs/beleg/engine-analyse.md`). 446 unit tests (VestireCore 285, VestireServices 148, DesignSystem 13), 69 UI tests. **Merged as PR #154.**
   - #151 Clothing details (`feature/151-kleidungsdetails`): Art, Ausschnitt, Ärmel and Länge for every item, suggested from its name and photo, in the search, the filter "Art" and the suggestions (rule V8). 487 unit tests (VestireCore 325, VestireServices 149, DesignSystem 13), 70 UI tests. **Merged as PR #155.**
   - #152 Accessories in outfits (`feature/152-accessoires`): at most one, added after the clothes are chosen, "Ohne Accessoire" for today, outfits compared by their clothes (`Accessories.swift`). 516 unit tests (VestireCore 353, VestireServices 150, DesignSystem 13), 71 UI tests. **Merged as PR #156.**
   - #153 The wardrobe comes first (`feature/153-kleiderschrank-zuerst`): the empty Kleiderschrank says that suggestions start at 3 items, and "Aus Fotos wählen" takes up to 20 photos that go through the add flow one after the other (`PhotoSeries`). The Kleiderschrank is the first tab and opens the app; this is the last commit, on its own, so it is easy to undo. 520 unit tests (VestireCore 357, VestireServices 150, DesignSystem 13), 74 UI tests. **Merged as PR #157.**
4. **Kann:** #30 done (Outfit teilen); #31 (widget) won't be built, see "Nicht-Ziele in v1" in `docs/anforderungen.md`.

New screens need an entry in `AccessibilityUITests`.

**Still open:** nothing from the Muss and Soll issues; from the device list the points T1–T11 did not cover, and T1–T11 again on the current version. Events only explain the outfit (there is no formality attribute on items in v1); making them change the choice would need a scoring change and is not planned.

## Testing

| What | Where | Run |
|---|---|---|
| Unit tests | `Packages/DesignSystem` (contrast, text sizes, motion), `Packages/VestireCore`, `Packages/VestireServices` | ⌘U in the `Vestire` scheme, or `swift test --package-path Packages/VestireCore` |
| UI tests, smoke (9, about 9 minutes) | `VestireUITests/` | ⌘U in the `VestireSmokeTests` scheme, or the command below |
| UI tests, all (76; on GitHub in three parallel parts: features with the largest text, accessibility, accessibility with increased contrast) | `VestireUITests/` | ⌘U in the `VestireUITests` scheme, or the command below with that scheme |

```bash
xcodegen && xcodebuild test -project Vestire.xcodeproj -scheme VestireSmokeTests -destination 'platform=iOS Simulator,name=iPhone 17' -parallel-testing-enabled NO
```

- UI tests cover the questionnaire path, closing on every step, the selfie path, an interrupted analysis, a refused camera, wearing and undoing an outfit, the prompt card, choosing another outfit, Outfitdetail, "Warum dieses Outfit?", and adding, wearing, editing, archiving, restoring and deleting an item, deleting the colour profile or all data, the same weather location on Heute, Profil and Datenschutz, the choice on Erscheinungsbild, Statistik from the empty state to "Neu kombinieren", and wearing a colour idea from Entdecken. `AccessibilityUITests` audits every screen in Light and Dark (tap areas, contrast, Dynamic Type, VoiceOver labels), `AccessibilityLargeTextUITests` the same screens at the largest text size; findings are in `docs/beleg/barrierefreiheit.md`. Times are from an iPhone 17 Pro simulator.
- **Smoke tests** are the critical paths: questionnaire, adding an item by hand, archive and restore, Anziehen with undo, choosing another outfit, "Alle App-Daten löschen", Erscheinungsbild, connecting the calendar. They are listed under `VestireSmokeTests` in `project.yml`; a renamed test must be renamed there too, otherwise it is skipped without an error. Keep them few: the run on GitHub took about 15 minutes with five tests, 9 of them for building the app and booting the simulator (all tests: about 36).
- **They never touch the app's own data.** `UITestEnvironment` (DEBUG only) uses a separate folder (`StorageLocations.current`) and separate defaults, fixed weather and no network. Launch arguments: `-uitest` (always), `-uitest-reset`, `-uitest-samples`, `-uitest-archived`, `-uitest-history` (worn 12 days ago), `-uitest-month` (14 entries in the last 30 days, for Statistik), `-uitest-profile` (colour profile "Klarer Winter"), `-uitest-slow-analysis`. A launch without reset is a relaunch with the data kept. Outside of it, the tests change only the camera permission of Vestire on that simulator.
- On GitHub the smoke tests run on every push to `main`, all tests every night (03:00 in winter, 04:00 in summer) and by hand (Actions → "UI tests" → Run workflow, "full" or "smoke"). None run on pull requests: run the smoke tests locally before opening a PR, and all of them when it changes a flow.
- The VestireServices tests need an unlocked Mac: photos are written with complete file protection, which macOS refuses while the screen is locked ("Operation not permitted").
- Use a simulator that nobody touches (no live panel): a tap in between fails the running test. That happened three times on 14 Dec and looked like bugs in Vestire.
- Some simulators ignore every change between light and dark. `AppearanceUITests/testSystemFollowsIPhone` is then skipped. On GitHub that is always so (as of 14 Dec), **so only a local run checks that Vestire follows the iPhone**. Locally a restart of the simulator helped.
- **GitHub tests on iOS 26.5** (Xcode 26.6; the runners have no Xcode 27), locally we use iOS 27.2. Both matter: the app supports iOS 26. The nightly run of 14 Dec found a real iOS 26 problem: scrolled content faded the small bar titles to 1.8 : 1, so `vOpaqueNavigationBar` now uses a hard scroll edge. iOS 26.5 also reports buttons with 13 : 1 as low contrast when the contrast check runs together with the others and then names no element; the audit therefore runs contrast in its own pass, so the screenshot check can measure them. To check a layout on iOS 26, install the runtime with `xcodebuild -downloadPlatform iOS -buildVersion 26.5` (8.5 GB).
- Keep the Mac awake and the simulator free meanwhile (`caffeinate -i` in front of the command helps); don't run two UI test runs at once.

## Open device tests — due 18 Dec 2026

> **Still open: the device test of the current version.**
>
> **Device test T1–T11 done on 20 Dec 2026 on `v1.0.0-rc2`** (iPhone 13, iOS 27, all passed): weather, calendar incl. unticked calendars, camera + cut-out, category learning, remove photo, camera denied, selfie, sharing incl. "Bild sichern", VoiceOver add-item, largest text + Dark Mode, delete all data. Details in `docs/beleg/geraetetest.md`. The detailed list below is kept as it was; its boxes stay unticked because T1–T11 was not run step by step against it. Still open from it: file protection while locked (stays "im Code geprüft"), update over an older build (Q-02), busy motif (K-02), the app open over midnight (H-02).

Vision does not run in the Simulator, so these can only be checked on a real iPhone. Tick them off here (and in the PR) and file an issue for anything that fails.

**V2 — File protection (#88)**
- [ ] Lock the iPhone while Xcode is attached and read a file in `Application Support/Images` from the running app (or `devicectl`): the read fails while locked; the app works normally after unlocking.

**PR #41 — K-01 / K-02 (merged)**
- [ ] "Beispielfoto verwenden" (DEBUG) → result screen appears, "Freigestellt" shows the shirt without background; switching to "Original" shows the photo.
- [ ] "Weiter" → name → "Speichern" → tile shows the cut-out on the card background (no grey rectangle around it).
- [ ] "Foto aufnehmen": camera opens, garment on a plain surface → cut-out works; the photo is upright (portrait and landscape).
- [ ] "Aus Mediathek wählen" with a real iPhone photo (HEIC) → cut-out works.
- [ ] "Aus Fotos wählen" with several photos, one of them only in iCloud and the iPhone offline → "Das Foto lässt sich nicht laden." (#153; the simulator has no iCloud photos).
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

**Design pass (#44, #45, design QA)**
- [ ] Flow-13 with a real cut-out: original and cut-out side by side, "Automatisch erkannt: <Kategorie> · <Farbe>" appears (or "Wird erkannt …" first); "Sieht gut aus · Weiter" opens "Fast im Schrank." with the same values. (The Simulator always lands on 13a.)
- [ ] Erststart / leerer Kleiderschrank: "Erstes Teil hinzufügen" opens the camera directly, "Aus Fotos wählen" the photo picker.
- [ ] Heute flat-lay with real cut-outs (3–5 items) looks balanced; nothing is clipped.
- [ ] Dynamic Type (largest size): Heute, Kleiderschrank and the add flow still fit; action bar buttons stay readable.

**Andere Outfits, Outfitdetail (#9, #12)**
- [ ] With real cut-outs: the collages on Andere Outfits (152 high) and Outfitdetail (224 high) look balanced, the small item pictures show the whole garment.
- [ ] Choose another outfit, leave the app open over midnight → the next morning Heute shows a new suggestion.
- [ ] VoiceOver: the outfit card on Heute, the cards on Andere Outfits ("ausgewählt") and the rows of "Warum dieses Outfit?" are read sensibly.

**Item detail, edit, archive (#19–#21)**
- [ ] Edit an item with a real photo: "Foto ändern" → camera and library → cut-out → "Änderungen speichern" → the new photo shows in grid, detail and Heute.
- [ ] VoiceOver: the archive dialog is read as a dialog and closes with the two-finger scrub; the "Archiviert" toast is announced and "Rückgängig" can be reached.

**Q-02 (#33)**
- [ ] Install an older build, add items with photos, install the new build over it → all items and photos are still there.

**Onboarding part A**
- [ ] First launch on a device without the app: onboarding appears once; "Meinen Alltag verbinden" asks for the location, "Vorerst überspringen" does not, and neither does ✕ on step 01 (Heute shows "Wetter aus").
- [ ] Camera switched off for Vestire: "Farbanalyse starten" → "Einwilligen und Kamera öffnen" shows 04a; "Kamera in Einstellungen erlauben" opens Settings. Allow it, return to the app, and note whether iOS restarted it (onboarding would begin at step 1). Vestire only appears under Kamera in Settings after it has asked once (add-item flow).
- [ ] VoiceOver through 01 → 06a: step label, choices with "ausgewählt", colour names and the explanation are read in a sensible order.

**Onboarding part B (selfie analysis)** — camera, shutter and Vision's landmarks have never run on a real iPhone.
- [ ] First "Einwilligen und Kamera öffnen" → system prompt; allow → live preview, upright and mirrored, face guide visible, label "Beispielvorschau" gone.
- [ ] Shutter → 05 shows the same crop as the preview, upright → 06 with a result, fabric below the chin. Repeat 3× in the same light: same type each time?
- [ ] Switch camera → back camera works, picture upright and not mirrored.
- [ ] Library: pick an existing selfie → result.
- [ ] Several people with different skin tones, in daylight: nobody gets "Zu dunkel" in good light, and the types vary. Tune `SelfieThresholds` if they don't.
- [ ] Too-dark photo → back to 04 with "Zu dunkel – bitte bei Tageslicht wiederholen." Two people in the picture → "Mehrere Gesichter erkannt …".
- [ ] Refuse the camera → 04a → Settings → allow → back. iOS may restart the app; note what happens.
- [ ] Kill the app during 05 → relaunch → 05a with the right step; "Analyse neu starten" and "Fragebogen nutzen" both work.
- [ ] App switcher while the selfie is visible (04, 05, 06) → the selfie is not shown there.
- [ ] VoiceOver: shutter, library and camera switch have names; the analysis steps and hints are announced.

**#29 / #32 — Erscheinungsbild and accessibility**
- [ ] VoiceOver walkthrough of the main path: onboarding with the questionnaire → Teil hinzufügen → Heute → "Alle Gründe" → Anziehen → undo. Everything is read in German and in a sensible order, nothing is read twice.
- [ ] Increased contrast + reduced motion on device: switch both on in iOS → lines, secondary text and secondary buttons are stronger; toasts and chips change without moving; "Erscheinungsbild" shows "An" for both.
- [ ] "Hell" while the iPhone is in Dark Mode: sheets, dialogs, camera and photo picker look right; "System" follows the iPhone again.
- [ ] "iOS-Einstellungen öffnen" opens Vestire's page in the iOS settings.

**#25 / #26 — Datenschutz and deleting**
- [ ] "Alle App-Daten löschen" with real photos → onboarding appears; in Xcode (Devices → Download Container) no photos, an empty database, no `SplashBoard/Snapshots` with the wardrobe.
- [ ] Refuse the location in the iOS settings and come back → Heute, Profil and Datenschutz all say it is not allowed; allow it again → all show the place.
- [ ] VoiceOver: both dialogs, "Farbprofil gelöscht" is announced.

**#28 — Kalender**
- [ ] Profil → Kalender → "Ausgewählte Kalender verbinden": the iOS prompt shows the same text as the screen; after "Vollzugriff erlauben" your real calendars appear, "Geburtstage" (and other birthday calendars) not ticked.
- [ ] Heute shows the next 2 events of today from the ticked calendars only; an event of an unticked calendar (e.g. a shared one) never appears.
- [ ] An event that starts after midnight is not on today's card; a running event stays until it ends.
- [ ] Refuse in the prompt → "Kein Kalenderzugriff."; "In Einstellungen erlauben" opens Vestire's settings; allow there, come back → the screen shows the calendars without a restart.
- [ ] "Kalender trennen" → Heute shows no events and the prompt card mentions only the weather; the iOS permission itself stays (iOS can only take it back in Settings).
- [ ] "Alle App-Daten löschen" → the calendar choice is gone.
- [ ] VoiceOver on Heute: the "Dein Tag" card reads the time and title of each event.

## Known gaps and decisions

- **Design pass:** screens follow `docs/design-specs.md` §3; every remaining difference is listed with its reason in `docs/design-qa.md`. Design questions decided on 12 Dec 2026: no tab bar on 09/15, no shadow token, "…" hidden in Release until Archiv/Teilen exist. Outfit titles are templates in `OutfitEngine.title(for:)` (appointment → rain → temperature band → season) and never affect ranking. Reason explanations on Heute are worded in the app (`OutfitReasons`) from the engine's chips.
- **Add sheet sizing:** "Manuell hinzufügen" shows the form in place of the options instead of pushing it — pushing from the small sheet keeps the sheet small (detent changes are ignored during the push). The small height is calculated from the number of options and the text size; at accessibility sizes the sheet opens at full height.
- **Wear tracking:** Heute shows today's latest worn outfit instead of a suggestion; today's logs are left out of `recentlyWorn` and `recentOutfits`, so wearing or undoing never changes today's suggestion. Undo deletes only the `WearLog`; the `Outfit` stays (it may get more logs or become a favourite). Use `WearTracker.wearCounts` / `lastWorn` for Statistik (#22–#24) — don't add a counter field.
- **Single-item entries (R3):** "Als getragen markieren" stores a one-item `Outfit` with a `WearLog`. Heute ignores it (`WearLog.isSingleItemEntry`), except for a dress, which is an outfit on its own. An item marked alone and then worn in an outfit on the same day counts once. If it was worn in an outfit first, the detail shows "Heute getragen ✓" without undo, because that entry belongs to the outfit on Heute.
- **"Passende Outfits" (R4):** `OutfitEngine.suggestions(containing:…)` only filters; scores are the same as on Heute. Jackets and accessories have matches only in the weather for them (`OutfitEngine.isAccessory(_:suitableFor:)`), a tie also only with a shirt (`OutfitEngine.goes(_:with:)`); the screen explains the 0 (`OutfitEngine.noOutfitHint(for:request:)`). An item that doesn't suit the temperature (without weather: the season) is matched with the whole wardrobe.
- **Today's outfit (H-02):** worn today → chosen today → first suggestion of the day → best suggestion. The first suggestion is stored once the weather request has ended (`WeatherModel.isAnswered`); new weather then only adds or removes the jacket (`OutfitEngine.suggestion(keeping:)`, #129). `TodayStore` (UserDefaults) keeps date and item IDs of both; `TodayChoice.items(in:on:calendar:)` drops it on another day or when one of its items is archived or deleted. Wearing an outfit from Outfitdetail doesn't change the choice, so undo brings back exactly what Heute showed before.
- **Accessory of the day (#152):** `TodayStore.accessory` keeps the first one shown, or that it was taken off. Choice and first suggestion only have the clothes; `OutfitEngine.complete(_:from:request:)` adds the accessory last. `OutfitSuggestion.combination` and `WearRecord.combination` leave it out: use them, not the item IDs, whenever two outfits are compared.
- **Undo the tab order (#153):** `git revert f09cd26` makes Heute the first tab again. The commit has only this change with its tests and documents, so the several photos and the hint for 3 items stay.
- **Alternatives (H-02):** `OutfitEngine.alternatives(to:…)` only filters and combines; scores are the same as on Heute. Up to three from the items that suit today. Only if there are fewer than two: other shoes or jackets that suit today, then the whole wardrobe, marked "Nicht alles für den … markiert". Still fewer than two → hint to add items.
- **Outfit texts are facts only:** "ABWECHSLUNG" needs a known last day at least 7 days ago; "Harmonisch für deinen …" needs half of the items in the palette (the engine's rule for "In deinen Farben"); the ✓ for weather needs a jacket exactly when one is needed.
- **"Passt das zu dir?" on an outfit** is stored per outfit and day (`TodayStore.feedback`); no rule uses it in v1.
- **Archive:** screens read `activeItems` from the `WardrobeRepository`, never the database (`ArchitectureTests`). An outfit worn today stays visible on Heute even if one of its items is archived later that day. Deleting for good keeps outfits and wear logs without the item.
- **Snow currently shows as rain:** `WeatherContext` has no snow flag, so snowfall (precipitation > 0) sets `isRaining` and the card says rain. Add a snow case if the engine should treat it differently (e.g. boots).
- **Bright Sky's hourly precipitation covers the hour *before* its timestamp** (the 16:00 record is rain between 15 and 16). `BrightSkyForecastResponse.rainHours` shifts it, so the rest of the app only sees the start of the rainy hour. Later rain changes the jacket and the reasons, not the outfit title (as in Figma).
- **Engine inputs prepared, not connected:** `.occasion` (→ P-04).
- **Stored data (P-01):** files go only into the folders of `StorageLocations`, settings only under keys listed in `AppDefaults`. `DataEraser` empties both. A new store: declare its keys as `static let …Key`, add `keys` to `AppDefaults`, fill them in `DataEraserTests`; `StorageRegistryTests` fails until that is done. "Alle App-Daten löschen" runs in `AppSession.eraseAll()`: close the views, the weather request and the database, delete, load again.
- **Colours and contrast (Q-01):** values are in `ColorToken`, with stronger ones for "Kontrast erhöhen"; views use `VColor`. `border/default` only decorates; outlines of controls use `border/control` (≥ 3 : 1). `ContrastTests` checks the pairs, so add a new combination there. Table in `docs/design.md`.
- **Motion (P-05):** animate only with `vAnimation` and `withVAnimation`; they do nothing while "Bewegung reduzieren" is on. `MotionAuditTests` fails for the plain SwiftUI calls.
- **Text buttons:** use `VTextButton`. A `.frame` around a plain button makes the layout larger, but not the area that reacts to taps.
- **Text size:** titles, buttons, chips and row labels stop growing at a limit (`VFont`), reading text doesn't. Vestire's size, contrast and motion follow iOS; only Light/Dark can be set in the app (R7, `AppearanceSetting`).
- **Privacy sentences (P-02)** are in `PrivacyCopy.swift`. They name Apple's city search and the iCloud backup (R9a). `PrivacyAuditTests` fails when a file starts using the network or MapKit; check the sentences before extending its lists.
- **Location state:** always read `WeatherModel.permissions` (`PermissionStatus`), never the settings or the weather status directly, so Heute, Profil and Datenschutz agree.
- **Colour profile:** stored in `UserDefaults` by `ColorProfileStore` (O7). Profile, consent and analysis flag are deleted by `DataEraser` (see "Stored data"). The label under the result depends on the stored source (`ColorProfile.Source.resultLabel`): only selfie results say "KI-generiert". In the questionnaire a neutral answer abstains: warm + neutral counts as warm; warm + cool or two neutrals count as neutral.
- **Selfie analysis:** the picture and all measurements stay in memory; only the confirmed `ColorProfile` (type, feedback, source, date) is stored. `ColorAnalysisResult` must not get more fields (a test checks this). Never log Lab values or anything about the picture; DEBUG logs only the final type. The selfie is hidden while the app is not active, so it doesn't end up in the app switcher's screenshot.
- **Selfie thresholds** are heuristics in `SelfieThresholds`, not yet tuned with real selfies. Contrast is measured relative to the skin's lightness, and a dark face alone never counts as "zu dunkel", so dark skin is neither rejected nor tied to one type.
- **Simulator:** Vision's landmark model returns wrong positions there, so Simulator builds take the eye positions from `CIDetector` (`#if targetEnvironment(simulator)`); everything after that is the real code. The real landmark path runs on the Mac: `VESTIRE_VISION_TESTS=1 swift test --package-path Packages/VestireServices`.
- **Analysis pace:** the calculation takes a fraction of a second; each step stays visible for at least 0.9 s (`OnboardingModel.minimumStepTime`).
- **Palette → engine:** every palette colour has an explicit `ColorFamily` (O13); garments are classified from their hex. A test checks that every palette and comparison colour's hex gets its explicit family, so a garment in exactly a palette colour always matches. When you change a palette or `ColorFamily(_:)`, keep that test green. Known limits of the classifier: eggshell (`#F0EAD6`) counts as Gelb, lilac (`#C8A2C8`) as Rosa.
- **Skipping Flow-02** switches weather off unless a reading is already loaded, so Heute does not ask for the location right after "Vorerst überspringen". It can be switched on in Profil → Wetter.
- **Cut-out needs a real iPhone:** in the Simulator Vision fails with "Could not create inference context", so the flow always lands on the K-02 failure screen there — that is expected. The success path is covered by an opt-in test on the Mac (`VESTIRE_VISION_TESTS=1 swift test --package-path Packages/VestireServices`) and must be checked on device. DEBUG builds have "Testporträt verwenden" on Flow-04 (three drawn faces, excluded from Release) and "Beispielfoto verwenden" (bundled `sample-garment.jpg`, excluded from Release via `EXCLUDED_SOURCE_FILE_NAMES`).
- **Photos on disk:** cut-outs are stored as `.png` (shown fitted on `VColor.card`), photos saved without cut-out as `.jpg` (shown filling the tile) — `ItemImage` decides by extension. Only one file per item; nothing is written to temp. Change or delete stored items through `WardrobeStore` (Services): it writes the new file, saves, then deletes the old file.
- **Suggestions (K-03):** Vision's classifier has no label for skirts, shirts/T-shirts, plain dresses, shorts or tank tops (checked against all 1303 identifiers; a test keeps `CategorySuggester.table` in sync). So Rock is never suggested, tops only via hoodie/polo, and the summer heuristic uses sandal/swimsuit/sunhat. No confident label → no category pre-selected (Save stays disabled until the user picks one). In the Simulator — and for the drawn sample photo even on a Mac — no category is suggested; colour and name still are (pixel analysis doesn't need Vision). The name follows category and colour until the user types.
- **Undo after saving (K-04)** keeps the photo in memory and returns to the filled-in form; the item and its image file are deleted. `ClothingItem` gained optional `brand` and `size` (lightweight migration, no price field).
- **Tiles without a photo** (sample data, "Manuell hinzufügen") show `GarmentSwatch`: garment colour + category SF Symbol; the symbol uses `text/primary` resolved in the scheme opposite to the garment's brightness, so it stays readable in Light and Dark. Symbol names are in `ClothingCategory+UI.swift`.
- **Project file:** `Vestire.xcodeproj` is generated by XcodeGen and not committed. After adding files or pulling, run `xcodegen`. Add new source files under `Vestire/` or a package — never edit the project file by hand.
- **Signing:** each person's team ID goes in `Config/Local.xcconfig` (gitignored).
- **DEBUG helpers:** "…" menu in the Kleiderschrank header (insert/delete sample data, delete also removes photo files), "Beispielfoto verwenden" in the add-item sheet, "Wetter simulieren" inside the "…" menu on Heute, "Onboarding erneut zeigen" and "Farbprofil und Einwilligung löschen" in Profil. Wrap any new debug UI in `#if DEBUG` and give `#else` a harmless fallback — CI builds Release too.

## Workflow

- One branch per issue: `feature/<issue>-<short-name>`, PR into `main`, `Closes #<n>` in the PR body.
- PR evidence: small JPEG screenshots in `docs/screenshots/<issue-short-name>/` (one subfolder per issue).
- Before opening a PR: build, run tests (`⌘U` or `swift test --package-path Packages/VestireCore`), check previews in Light and Dark.
- CI (GitHub Actions, macOS) runs package tests, a Debug build and a Release build on every PR — it must be green before merging.
- Logic goes in `VestireCore` (pure, tested); platform and network code in `VestireServices`; views in `Vestire/Features/<Area>/`.
