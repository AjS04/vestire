# Datenerhebung je Gerätefunktion (D4)

Stand: 17.12.2026. Jeder Satz ist am Code geprüft; Dateien in Klammern. Vestire hat kein Backend, kein Konto und keine Analyse-Werkzeuge (Entscheidung R10). Ins Netz gehen nur die Wetteranfrage (Bright Sky / DWD) und, wenn man einen Ort selbst sucht, der Suchbegriff an Apple. Ein Outfitbild verlässt die App nur, wenn man es selbst über das Teilen-Menü von iOS weitergibt.

„Alle App-Daten löschen“ (Profil → Datenschutz) leert die Datenbank, den Fotoordner, Caches, temporäre Dateien und alle Einstellungen der App (`Privacy/DataEraser.swift`, `AppDefaults.allKeys`). Getestet: `DataEraserTests`, `PrivacyUITests.testDeleteAllData`.

## Kamera – Selfie für die Farbanalyse

| | |
|---|---|
| Erklärung vor dem Systemdialog | Sheet „Bevor du ein Selfie machst“: nur auf dem iPhone, danach gelöscht, KI-Einschätzung. Die Kamera wird erst nach „Einwilligen und Kamera öffnen“ angefragt (`Onboarding/ConsentSheet.swift`, `SelfieCamera.requestPermission`). Alternative im selben Sheet: „Lieber drei Fragen beantworten“ |
| Systemtext | „Vestire nutzt die Kamera, um deine Kleidung zu fotografieren und für die Farbanalyse.“ (`project.yml`) |
| Ablehnung | Screen „Die Kamera ist aus.“ mit „Kamera in Einstellungen erlauben“ und „Fragebogen statt Selfie“ (`Onboarding/CameraDeniedView.swift`); kommt man aus den Einstellungen zurück, prüft die App die Freigabe neu |
| Ersatzverhalten | Fragebogen mit drei Fragen (A-03) liefert ebenfalls ein Farbprofil; ein Selfie aus der Mediathek ist auch möglich |
| Fehlertest | `SelfieUITests.testCameraDenied` (lehnt im Systemdialog ab, prüft den Screen, den Weg in die Einstellungen und den Fragebogen) |
| Welche Daten | Das Selfie als Bild im Arbeitsspeicher |
| Warum | Farbanalyse (siehe Gesichtsanalyse) |
| Wo gespeichert | Nirgends: Das Bild liegt nur im Arbeitsspeicher (`OnboardingModel.selfie`, `SelfieCamera` schreibt nichts auf die Festplatte) |
| Wann gelöscht | Wenn der Ablauf endet; nach einer abgebrochenen Analyse heißt es „Es wurde nichts gespeichert. Dein Selfie wurde verworfen.“ (`AnalysisView.swift`, getestet in `SelfieUITests.testInterruptedAnalysis`) |

## Gesichtsanalyse

| | |
|---|---|
| Erklärung vor dem Systemdialog | Dieselbe Einwilligung wie oben; das Ergebnis ist als „KI-generiert · illustrativ“ gekennzeichnet (`ColorProfile.Source.resultLabel`) |
| Ablehnung | Ohne Einwilligung findet keine Analyse statt; der Fragebogen ersetzt sie |
| Ersatzverhalten | Fragebogen; Heute funktioniert auch ganz ohne Farbprofil (H-04) |
| Fehlertest | `ColorAnalysisServiceTests` „No face and two faces are rejected“, „An underexposed picture is rejected in the light check“, „Unreadable data gives no selfie“, „Cancelling stops the analysis“; Grenzwerte der Lichtprüfung in `SelfieAnalysisTests` (VestireCore). Im Selfie-Screen erscheint dann ein Hinweis, z. B. „Zu dunkel – bitte bei Tageslicht wiederholen.“ |
| Welche Daten | Vision findet das Gesicht und Merkmalspunkte (`VNDetectFaceRectanglesRequest`, `VNDetectFaceLandmarksRequest`); daraus werden Farben von Haut und Augenbrauen gemessen und einem von vier Farbtypen zugeordnet (`Selfie/ColorAnalysisService.swift`). Die Messwerte bleiben in dieser Datei: Sie werden weder zurückgegeben noch gespeichert noch protokolliert |
| Warum | Vorschläge in den eigenen Farben |
| Wo gespeichert | Nur das Ergebnis: Farbtyp, Rückmeldung „Passt das zu dir?“, Quelle (Selfie/Fragebogen) und Datum, dazu das Datum der Einwilligung, in den `UserDefaults` der App (`ColorProfileStore`, Schlüssel `color.profile`, `color.selfieConsentDate`, `color.analysisRunningStep`) |
| Wann gelöscht | Profil → Farbprofil löschen (`PrivacyUITests.testDeleteColorProfile`) und „Alle App-Daten löschen“ |

## Kamera – Teil hinzufügen

| | |
|---|---|
| Erklärung vor dem Systemdialog | Auswahl „Foto aufnehmen – Ein Teil, direkt mit der Kamera“; der Systemdialog kommt erst nach diesem Tippen (`AddItemFlowView.swift`, `AddItemModel.openCamera`) |
| Ablehnung | **Neu:** Hinweis „Die Kamera ist aus.“ – „Erlaube die Kamera in den iOS-Einstellungen oder wähle ein Foto aus deiner Mediathek.“ mit „In Einstellungen erlauben“, „Aus Fotos wählen“ und „Abbrechen“. Vorher öffnete sich nur der leere Kamera-Dialog von iOS |
| Ersatzverhalten | „Aus Fotos wählen“ oder „Manuell hinzufügen“ (ohne Foto) |
| Fehlertest | `CameraAccessTests` (Entscheidung öffnen / fragen / erklären). Der Simulator hat keine Kamera, daher gibt es keinen UI-Test; der Ablauf steht in den Gerätetests |
| Welche Daten | Ein Foto des Kleidungsstücks |
| Warum | Freistellen, Vorschläge für Kategorie, Art, Farbe und Saison, Bild im Kleiderschrank |
| Wo gespeichert | Genau ein Bild pro Teil (freigestelltes PNG oder das Original als JPEG), höchstens 1600 px lang, als Datei in `Application Support/Images` mit Dateischutz `completeFileProtection` (`ImageStore.swift`); SwiftData speichert nur den Dateinamen. Das Bild wird aus den Pixeln neu erzeugt und enthält keine Metadaten des Originals, auch keinen Aufnahmeort (`CutoutService.encode`, getestet in `CutoutServiceTests.dropsLocation`) |
| Gelernte Kategorien (K-03) | Wählt man eine andere Kategorie als die vorgeschlagene, zählt die App das zum sichersten Vision-Label des Fotos, z. B. „clothing → Rock: 2“ (`CategoryLearningStore`, Schlüssel `category.learning` in den `UserDefaults`). Gespeichert werden nur Label- und Kategorienamen, kein Bild und kein Bezug zum Teil. Gelöscht bei „Alle App-Daten löschen“; „Rückgängig“ direkt nach dem Speichern nimmt die Zählung zurück |
| Wann gelöscht | Beim endgültigen Löschen des Teils (`WardrobeStore.delete`), beim Ersetzen des Fotos (das alte wird nach dem Speichern gelöscht), bei „Alle App-Daten löschen“ |

## Fotomediathek

| | |
|---|---|
| Erklärung vor dem Systemdialog | Hinweis „Vestire liest nur die Fotos, die du auswählst.“ unter den Optionen (`AddItemFlowView.swift`) |
| Ablehnung | Es gibt keinen Systemdialog: Die Auswahl läuft über `PhotosPicker` außerhalb der App, Vestire bekommt nur die gewählten Fotos (beim Hinzufügen bis zu 20, sonst eins) und keinen Zugriff auf die Mediathek. Geladen wird immer nur das Foto, das gerade dran ist (`AddItemModel.loadPhoto`) |
| Ersatzverhalten | Abbrechen der Auswahl führt zurück; „Foto aufnehmen“ oder „Manuell hinzufügen“ |
| Fehlertest | Kein Ablehnungsfall möglich. Ein Foto, das sich nicht laden lässt: `WardrobeUITests.testAddSeveralPhotos`; ein unlesbares Bild: `CutoutServiceTests.unreadable`; Freistellen gescheitert: Screen „Das hat nicht geklappt.“ (K-02) |
| Welche Daten, warum, wo, wann gelöscht | Wie bei „Kamera – Teil hinzufügen“; für das Selfie wie bei „Kamera – Selfie“ |

## Outfit teilen

| | |
|---|---|
| Erklärung vor dem Teilen | Das Blatt „Outfit teilen“ zeigt genau das Bild, das geteilt wird, mit dem Hinweis „Geteilt wird nur dieses Bild – kein Selfie, kein Farbprofil, kein Standort.“ (`Heute/OutfitShareSheet.swift`). Danach öffnet sich das Teilen-Menü von iOS; erst dort wählt man ein Ziel |
| Ablehnung | „Abbrechen“ oder das Menü schließen: Nichts verlässt die App |
| Systemtext | Nur bei „Bild sichern“: „Vestire sichert das Bild eines Outfits in deinen Fotos, wenn du das beim Teilen auswählst.“ (`project.yml`). Die App bekommt dabei keinen Lesezugriff auf die Mediathek |
| Welche Daten | Ein neu gezeichnetes Bild: die Fotos der Teile (oder ihre Farbe), „Mein Outfit“ und „vestire“. Namen der Teile nur, wenn man sie einschaltet. Der Titel des Outfits steht nicht im Bild, weil er einen Termin nennen kann (`OutfitShareContent`) |
| Warum | Outfit jemandem zeigen (P-06) |
| Wo gespeichert | Vestire speichert das Bild nicht; es liegt nur im Arbeitsspeicher, solange das Blatt offen ist |
| Bildschirmfotos | `docs/screenshots/beleg/teilen/` |
| Test | `ShareCardTests` liest den Text aus dem fertigen Bild, `OutfitShareContentTests`, `OutfitUITests.testShareOutfit` |

## Standort

| | |
|---|---|
| Erklärung vor dem Systemdialog | Onboarding 02: „Wetter und Kalender sind optional. Du entscheidest, welche Daten Vestire nutzen darf.“; der Dialog kommt erst nach „Meinen Alltag verbinden“. „Vorerst überspringen“ schaltet das Wetter aus, damit Heute nicht fragt (`EverydayView.skip`). Dasselbe gilt, wenn man das Onboarding vor einer Antwort auf Schritt 02 mit ✕ schließt: Würde die nächste Wetterabfrage nach dem Standort fragen, wird das Wetter ausgeschaltet (`WeatherSettings.wouldAskForLocation`, `WeatherModel.leaveOnboardingEarly`). Profil → Wetter: „An den Wetterdienst geht nur ein auf etwa 10 km gerundeter Ort – sonst nichts.“ |
| Systemtext | „Vestire nutzt deinen ungefähren Standort für das Wetter. Übertragen wird nur ein auf etwa 10 km gerundeter Ort.“ |
| Ablehnung | Wetterkarte: „Standort nicht erlaubt. Im Profil kannst du einen Ort wählen.“; Profil und Datenschutz zeigen „Nicht erlaubt“ (`PermissionStatus`) |
| Ersatzverhalten | Ort selbst wählen (Stadtsuche) oder Wetter aus; das Outfit funktioniert immer, nur ohne Wetter |
| Fehlertest | `OnboardingUITests.testCloseEarlyKeepsTheLocationUnasked` (✕ vor Schritt 02 fragt nicht), `WeatherSettingsTests` „Only weather that would ask for the location unexplained is switched off“, `WeatherServiceTests` „Location denied without cache is unavailable, engine gets no weather“, `PermissionStatusTests` „A refused location is shown as refused, even while an old reading is known“. In UI-Tests ist das Wetter fest (keine echte Standortabfrage) |
| Welche Daten | Ungefährer Standort (nur „Beim Verwenden der App“) |
| Warum | Wetter für das Outfit |
| Wohin | An `api.brightsky.dev` geht nur die auf eine Nachkommastelle gerundete Koordinate (etwa 10 km) (`Coordinate.coarsened`, `BrightSkyClient`; getestet: „Request only contains a coordinate rounded to one decimal“). Bei der Stadtsuche geht der Suchbegriff an Apple (MapKit), das sagt der Hinweis unter dem Suchfeld |
| Wo gespeichert | Der Standort selbst nicht. Gespeichert werden die Einstellung (ungefährer Standort oder gewählter Ort mit Name und Koordinate) und der letzte Wetterwert (`WeatherStore`, `UserDefaults`) |
| Wann gelöscht | Ort ändern überschreibt ihn; „Alle App-Daten löschen“ |

## Kalender

| | |
|---|---|
| Erklärung vor dem Systemdialog | Kalender-Screen (Flow-24): „Optional: Nur Uhrzeit und Anlass helfen bei Outfitideen. Vestire ändert keine Termine und lädt sie nicht hoch.“; der Dialog kommt erst nach „Ausgewählte Kalender verbinden“ (oder „Meinen Alltag verbinden“) |
| Systemtext | „Vestire liest nur Uhrzeit und Anlass deiner Termine aus den Kalendern, die du auswählst, ändert nichts und lädt nichts hoch.“ |
| Ablehnung | „Kein Kalenderzugriff.“ mit „In Einstellungen erlauben“ und „Ohne Kalender weiter“ (Flow-24a) |
| Ersatzverhalten | Heute ohne Termine |
| Fehlertest | `KalenderUITests.testRefusedLeadsToNoAccessAndHeuteWorks`, `KalenderUITests.testSkippingTheOnboardingAsksNothing` |
| Welche Daten | Name und Art jedes Kalenders (für die Auswahlliste); von Terminen der gewählten Kalender nur Titel, Beginn, Ende, ganztägig und Kalender (`Calendar/CalendarService.swift`; getestet: `PrivacyAuditTests.calendarReadOnly`) |
| Warum | Die nächsten Termine auf Heute; der wichtigste erklärt das Outfit („für deinen Termin …“), wählt es aber nicht aus |
| Wo gespeichert | Termine gar nicht, sie werden bei jedem Öffnen neu gelesen. Gespeichert werden nur die IDs der gewählten Kalender (`CalendarStore`, Schlüssel `calendar.settings`) |
| Wann gelöscht | „Kalender trennen“ und „Alle App-Daten löschen“; die iOS-Freigabe selbst nimmt nur iOS in den Einstellungen zurück |
