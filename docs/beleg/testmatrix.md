# Testmatrix (V2)

Erzeugt mit `python3 scripts/testmatrix.py` aus den Testnamen im Repository; nicht von Hand bearbeiten.

**Bestand:** 349 Unit-Tests (Swift Testing, Pakete VestireCore, VestireServices, DesignSystem), 42 UI-Tests (XCUITest). Manuelle Tests: Liste „Open device tests“ in `docs/status.md`.

**End-to-End-Test der kritischen Journey:** `JourneyUITests.testCriticalJourney` – Onboarding mit Fragebogen → drei Teile hinzufügen → Outfit des Tages → Anziehen → Alle App-Daten löschen → die App beginnt wieder beim Onboarding.

Status: ✅ Unit- und UI-Test · 🟡 nur eine Testart · ❌ ohne Test · ⏸ nicht umgesetzt (Kann).

## Anforderungen

| ID | Anforderung | Prio | Unit-Tests | UI-Tests | Manueller Test | Status |
|---|---|---|---|---|---|---|
| A-01 | Onboarding mit Einwilligung | Muss | 3: `ColorProfileStoreTests · Consent keeps its timestamp and is independent of the profile`, `ColorProfileStoreTests · Delete all clears profile, consent and the analysis flag`, `ColorProfileStoreTests · Setting nil removes the profile, consent stays` | 3: **`JourneyUITests.testCriticalJourney`**, `OnboardingUITests.testCloseOnEveryStep`, `OnboardingUITests.testQuestionnairePath` | Gerät: Onboarding Teil A | ✅ |
| A-02 | Farbanalyse per Selfie auf dem Gerät | Muss | 27: `ColorAnalysisServiceTests · A head tilted by 90° keeps the same arrangement`, `ColorAnalysisServiceTests · An underexposed picture is rejected in the light check`, `ColorAnalysisServiceTests · Camera pictures are cropped to what the preview showed` und 24 weitere | 1: `SelfieUITests.testSelfiePath` | Gerät: Onboarding Teil B (echte Kamera, Vision) | ✅ |
| A-03 | Fragebogen statt Selfie | Muss | 4: `ColorProfileTests · Every combination of answers`, `ColorProfileTests · No result while an answer is missing`, `ColorProfileTests · The table covers every pair exactly once` und 1 weitere | 2: **`JourneyUITests.testCriticalJourney`**, `OnboardingUITests.testQuestionnairePath` | – | ✅ |
| A-04 | Kamera nicht erlaubt abfangen | Muss | 0: – | 1: `SelfieUITests.testCameraDenied` | Gerät: Onboarding Teil B (Ablehnen → Einstellungen → zurück) | 🟡 |
| A-06 | Farbprofil anzeigen | Muss | 15: `ColorProfileStoreTests · Consent keeps its timestamp and is independent of the profile`, `ColorProfileStoreTests · Delete all clears profile, consent and the analysis flag`, `ColorProfileStoreTests · Empty at first start` und 12 weitere | 2: **`JourneyUITests.testCriticalJourney`**, `OnboardingUITests.testQuestionnairePath` | – | ✅ |
| H-01 | Tagesoutfit vorschlagen (regelbasiert) | Muss | 34: `ColorProfileTests · Default is +2 per item, 'unsicher' +1, no palette nothing`, `OutfitEngineTests · Adds a jacket when cold or raining`, `OutfitEngineTests · Alternatives are distinct and respect the limit` und 31 weitere | 2: `HeuteUITests.testWearOutfitAndUndo`, **`JourneyUITests.testCriticalJourney`** | – | ✅ |
| H-02 | Andere Outfits | Muss | 25: `OtherOutfitsTests · A small wardrobe gives what there is`, `OtherOutfitsTests · Applies on the same day until midnight, in the calendar's time zone`, `OtherOutfitsTests · Ends when an item is archived or deleted` und 22 weitere | 3: `OutfitUITests.testChooseOtherOutfit`, `OutfitUITests.testOutfitDetailFromHeute`, `OutfitUITests.testWhySheet` | Gerät: Andere Outfits (über Mitternacht) | ✅ |
| H-03 | Outfit als getragen markieren mit Rückgängig | Muss | 13: `WearTrackerTests · A different outfit on the same day is allowed`, `WearTrackerTests · Day boundary is midnight in Europe/Berlin, not UTC`, `WearTrackerTests · Double tap on the same day gives one entry` und 10 weitere | 2: `HeuteUITests.testWearOutfitAndUndo`, **`JourneyUITests.testCriticalJourney`** | – | ✅ |
| H-04 | Heute ohne Farbprofil | Muss | 1: `OutfitEngineTests · H-04: without a colour profile there is still an outfit, and no reason claims your colours` | 1: `HeuteUITests.testColorProfilePrompt` | – | ✅ |
| K-01 | Teil per Foto hinzufügen mit Freistellung | Muss | 22: `CameraAccessTests · Allowed opens, not asked yet shows the prompt, refused explains and offers alternatives`, `CutoutRulesTests · A too-short buffer is treated as empty instead of crashing`, `CutoutRulesTests · Coverage and bounding box of a square mask` und 19 weitere | 0: – | Gerät: PR #41 (Kamera und Freistellung; im Simulator keine Kamera, Vision nur auf Hardware) | 🟡 |
| K-02 | Freistellen fehlgeschlagen | Muss | 21: `CutoutRulesTests · A too-short buffer is treated as empty instead of crashing`, `CutoutRulesTests · Coverage and bounding box of a square mask`, `CutoutRulesTests · Coverage between 4 % and 96 % (inclusive) passes` und 18 weitere | 1: `WardrobeUITests.testReplacePhotoAndDeleteFromArchive` | Gerät: PR #41 (unruhiges Motiv) | ✅ |
| K-03 | Angaben vorschlagen und bearbeiten | Muss | 32: `ItemAnalysisServiceTests · CategorySuggester only uses labels Vision can actually return`, `ItemAnalysisServiceTests · Pixel sample keeps alpha and straight colours`, `ItemAnalysisServiceTests · Sample garment is analysed (real Vision)` und 29 weitere | 2: **`JourneyUITests.testCriticalJourney`**, `WardrobeUITests.testAddItemManually` | Gerät: PR #42 (Vorschläge aus echten Fotos) | ✅ |
| K-05 | Kleiderschrank durchsuchen und filtern | Muss | 14: `WardrobeFilterTests · Category, colour and season narrow the result`, `WardrobeFilterTests · Classifies typical garment colours`, `WardrobeFilterTests · Colour families of the sample items` und 11 weitere | 0: – | – | 🟡 |
| K-06 | Leerer Kleiderschrank | Muss | 4: `TodayTests · A dress counts as top and bottom; skirt counts as bottom`, `TodayTests · Empty wardrobe: nothing done, 3 items away`, `TodayTests · Several tops still count once` und 1 weitere | 1: `WardrobeUITests.testAddItemManually` | – | ✅ |
| K-07 | Kleidungsdetail | Muss | 20: `ItemDetailTests · A day with two outfits is listed once`, `ItemDetailTests · A jacket only in jacket weather, an accessory never`, `ItemDetailTests · An item out of season is matched with all items and gets no season reason` und 17 weitere | 2: `OutfitUITests.testWearFromItemDetail`, `WardrobeUITests.testWearAndEditItem` | – | ✅ |
| K-08 | Teil bearbeiten | Muss | 10: `ItemValidationTests · At least one season`, `ItemValidationTests · Brand and size are optional but limited`, `ItemValidationTests · Category is required` und 7 weitere | 2: `WardrobeUITests.testReplacePhotoAndDeleteFromArchive`, `WardrobeUITests.testWearAndEditItem` | Gerät: Item detail, edit, archive | ✅ |
| K-09 | Teil archivieren und wiederherstellen | Muss | 12: `ItemDetailTests · Archiving hides the item and keeps its wear history; restoring brings it back`, `ItemDetailTests · Only archived items: no suggestion, and the starter checklist begins at zero`, `ViewRulesTests · A palette colour matches, others and unreadable hex don't` und 9 weitere | 4: `WardrobeUITests.testArchiveAndUndo`, `WardrobeUITests.testOnlyArchivedItems`, `WardrobeUITests.testReplacePhotoAndDeleteFromArchive`, `WardrobeUITests.testRestoreFromArchive` | – | ✅ |
| P-01 | Daten löschen | Muss | 16: `ColorProfileStoreTests · Consent keeps its timestamp and is independent of the profile`, `ColorProfileStoreTests · Delete all clears profile, consent and the analysis flag`, `ColorProfileStoreTests · Empty at first start` und 13 weitere | 3: **`JourneyUITests.testCriticalJourney`**, `PrivacyUITests.testDeleteAllData`, `PrivacyUITests.testDeleteColorProfile` | Gerät: #25 / #26 (Container ohne Fotos) | ✅ |
| P-02 | Ehrliche Datenschutz-Übersicht | Muss | 13: `PermissionStatusTests · A chosen place doesn't need the location permission`, `PermissionStatusTests · A refused location is shown as refused, even while an old reading is known`, `PermissionStatusTests · Automatic shows the station as soon as it is known` und 10 weitere | 1: `PrivacyUITests.testSameStatusEverywhere` | Gerät: #25 / #26 (Standort in iOS ablehnen) | ✅ |
| Q-01 | Barrierefreiheit | Muss | 9: `ContrastTests · formula`, `ContrastTests · increasedContrastIsNotWeaker`, `ContrastTests · increasedContrastShowsLines` und 6 weitere | 8: `AccessibilityUITests.testEmptyWardrobeAndAddItem`, `AccessibilityUITests.testEntdecken`, `AccessibilityUITests.testHeuteAndOutfits`, `AccessibilityUITests.testKalender` und 4 weitere | Gerät: VoiceOver-Durchgang und Dynamic Type | ✅ |
| Q-02 | Lokale Datenhaltung | Muss | 6: `ImageStoreTests · Deleting several names removes only those files and ignores missing ones`, `ImageStoreTests · Load, delete and count work when the folder name contains a space`, `ImageStoreTests · Loading a missing file throws notFound` und 3 weitere | 1: `WardrobeUITests.testAddItemManually` | Gerät: Q-02 (#33) Update über ältere Version | ✅ |
| A-05 | Unterbrochene Analyse | Soll | 1: `ColorProfileStoreTests · The running step survives a restart until it is cleared` | 1: `SelfieUITests.testInterruptedAnalysis` | Gerät: Onboarding Teil B (App während 05 beenden) | ✅ |
| A-07 | Farbprofil bestätigen („Passt das zu dir?“) | Soll | 5: `ColorProfileTests · A note appears only when the type already has the quality`, `ColorProfileTests · Every answer for every type`, `ColorProfileTests · Only 'unsicher' halves the palette weight` und 2 weitere | 1: `OnboardingUITests.testQuestionnairePath` | – | ✅ |
| H-05 | Outfitdetail mit Erklärung | Soll | 15: `OtherOutfitsTests · Most items in the palette`, `OtherOutfitsTests · No item in the palette`, `OtherOutfitsTests · One item in the palette doesn't claim harmony` und 12 weitere | 2: `OutfitUITests.testOutfitDetailFromHeute`, `OutfitUITests.testWearFromItemDetail` | – | ✅ |
| K-04 | Gespeichert mit Rückgängig | Soll | 0: – | 1: `WardrobeUITests.testAddItemManually` | Gerät: PR #42 | 🟡 |
| E-01 | Entdecken: Kombinationen aus dem eigenen Schrank | Soll | 15: `ColorIdeaTests · A jacket only when the weather asks for one`, `ColorIdeaTests · A large wardrobe is fast enough for every redraw`, `ColorIdeaTests · An accessory is added to an outfit of the engine` und 12 weitere | 3: `EntdeckenUITests.testTooFewItemsAndNewOutfit`, `EntdeckenUITests.testWearColorIdea`, `EntdeckenUITests.testWithoutProfile` | – | ✅ |
| E-02 | Statistik der letzten 30 Tage | Soll | 16: `WardrobeStatsTests · 0 % and 100 % only when it is nothing or everything`, `WardrobeStatsTests · 30 days including today, from midnight to midnight in Europe/Berlin`, `WardrobeStatsTests · An item worn today needs no reunion` und 13 weitere | 4: `StatistikUITests.testCombineAgainAfterWearing`, `StatistikUITests.testEmptyStateThenStatistics`, `StatistikUITests.testNoPricesOrShopping`, `StatistikUITests.testStatisticsAndCombineAgain` | – | ✅ |
| E-03 | Leere Statistik | Soll | 16: `WardrobeStatsTests · 0 % and 100 % only when it is nothing or everything`, `WardrobeStatsTests · 30 days including today, from midnight to midnight in Europe/Berlin`, `WardrobeStatsTests · An item worn today needs no reunion` und 13 weitere | 1: `StatistikUITests.testEmptyStateThenStatistics` | – | ✅ |
| P-03 | Wetter einbinden | Soll | 47: `RainForecastTests · 21 o'clock still counts, 22 o'clock and later doesn't`, `RainForecastTests · Dry and mild now, rain later: jacket, chip and sentence`, `RainForecastTests · Label names the hour` und 44 weitere | 2: `HeuteUITests.testStaleAndMissingWeather`, `PrivacyUITests.testSameStatusEverywhere` | – | ✅ |
| P-04 | Kalender optional verbinden | Soll | 21: `CalendarTests · A choice of calendars that no longer exist counts as none`, `CalendarTests · Connecting again keeps an earlier choice`, `CalendarTests · Connecting selects every calendar except birthdays, like Flow-24` und 18 weitere | 3: `KalenderUITests.testConnectShowsEventsOnHeute`, `KalenderUITests.testRefusedLeadsToNoAccessAndHeuteWorks`, `KalenderUITests.testSkippingTheOnboardingAsksNothing` | Gerät: #28 Kalender (echte Kalender) | ✅ |
| P-05 | Erscheinungsbild und Lesbarkeit | Soll | 12: `AppearanceSettingTests · German labels in the order of the design`, `AppearanceSettingTests · The choice goes with all app data, not with the colour profile`, `AppearanceSettingTests · The stored values must not change, otherwise an update loses the choice` und 9 weitere | 2: `AppearanceUITests.testChoiceAppliesAndPersists`, `AppearanceUITests.testSystemFollowsIPhone` | Gerät: #29 / #32 (Kontrast, Bewegung reduzieren) | ✅ |
| Q-03 | Automatisierte Tests für Outfitlogik | Soll | 21: `OutfitEngineTests · Adds a jacket when cold or raining`, `OutfitEngineTests · Alternatives are distinct and respect the limit`, `OutfitEngineTests · An appointment changes the explanation, not the choice` und 18 weitere | 3: `HeuteUITests.testWearOutfitAndUndo`, **`JourneyUITests.testCriticalJourney`**, `WardrobeUITests.testOnlyArchivedItems` | – | ✅ |
| P-06 | Outfit teilen | Kann | 0: – | 0: – | – | ⏸ |
| P-07 | Widget mit Tagesoutfit | Kann | 0: – | 0: – | – | ⏸ |

## Kritische Abläufe

| Ablauf | Anforderungen | UI-Tests | Status |
|---|---|---|---|
| Onboarding | A-01, A-03, A-06, A-07 | `OnboardingUITests.testQuestionnairePath`, `OnboardingUITests.testCloseOnEveryStep`, **`JourneyUITests.testCriticalJourney`** | ✅ |
| Teil hinzufügen | K-01, K-03, K-04 | `WardrobeUITests.testAddItemManually`, `WardrobeUITests.testReplacePhotoAndDeleteFromArchive`, **`JourneyUITests.testCriticalJourney`** | ✅ |
| Outfit des Tages | H-01, H-03 | `HeuteUITests.testWearOutfitAndUndo`, **`JourneyUITests.testCriticalJourney`** | ✅ |
| Alle Daten löschen | P-01 | `PrivacyUITests.testDeleteAllData`, **`JourneyUITests.testCriticalJourney`** | ✅ |

## Ohne Test

- Keine Muss- oder Soll-Anforderung ohne Test.

## Warum nur eine Testart

- **A-04, K-04:** Verhalten der Oberfläche (Systemdialog, Toast); die Logik dahinter liegt im App-Target, das keine Unit-Tests hat.
- **K-01:** Der Simulator hat keine Kamera, und Vision stellt dort nicht frei; der UI-Test nimmt deshalb den Weg „Ohne Freistellen“ (K-02). Kamera und Freistellung prüft die Geräteliste.
- **K-05:** Suche und Filter sind reine Logik (`WardrobeFilter`) und dort vollständig getestet; einen eigenen UI-Test gibt es noch nicht.

## Tests ohne Anforderung

- Keine.
