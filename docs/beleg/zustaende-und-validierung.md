# Zustände und Eingabevalidierung (P5, P6)

Stand: 15.12.2026. Alle Angaben am Code geprüft; Pfade relativ zu `Vestire/Features/`.

„Veraltet“ betrifft nur Daten aus dem Netz, also das Wetter. Alles andere liegt auf dem Gerät (SwiftData, Dateien, UserDefaults) und ist immer aktuell; dort steht „—“. „Laden“ steht nur, wo wirklich gewartet wird. Lokale Daten erscheinen ohne Ladezeit.

## Zustände je Screen

| Screen | Laden | Fehler | Leer | Veraltet | Datei |
|---|---|---|---|---|---|
| Onboarding 01 Willkommen | — | — | — | — | `Onboarding/WelcomeView.swift` |
| Onboarding 02 „Dein Tag“ | Button zeigt „Wird verbunden …“, bis Wetter und Kalender geantwortet haben (beides optional) | Verweigerung führt ohne Meldung weiter, Beispielwerte bleiben mit Marke „Beispiel“ | Beispiel-Wetter und -Termine mit „Beispiel“ | — | `Onboarding/EverydayView.swift` |
| Selfie (A-02) | Kamera startet | Hinweis bei ungeeignetem Foto als `VHintCard`, z. B. „Zu dunkel – bitte bei Tageslicht wiederholen.“ (kein Gesicht, mehrere Gesichter, zu dunkel, zu hell); Kamera verweigert → eigener Screen | — | — | `Onboarding/SelfieView.swift`, `Onboarding/CameraDeniedView.swift` |
| Farbanalyse | Drei Schritte „1 von 3“ … mit Fortschritt | App während der Analyse geschlossen (A-05): „Analyse unterbrochen.“ – „Es wurde nichts gespeichert. Dein Selfie wurde verworfen.“ mit „Analyse neu starten“ | — | — | `Onboarding/AnalysisView.swift` |
| Fragebogen (A-03) | — | „Weiter“ erst nach einer Antwort aktiv | — | — | `Onboarding/QuestionnaireView.swift` |
| Heute | Wetterkarte „Wetter folgt“, Outfit steht sofort | Wetter: „Wetter nicht verfügbar“ + Grund + „Erneut versuchen“; Anziehen/Rückgängig gescheitert: Hinweis „Das hat nicht geklappt“ (**neu**) | Erststart-Checkliste (07b/c), „Noch kein komplettes Outfit“ (`VEmptyState`), ohne Farbprofil die Hinweiskarte | Wetter: „Stand: HH:MM Uhr“ + „veraltet“ (#67) | `Heute/HeuteView.swift`, `Heute/WeatherCard.swift` |
| Andere Outfits | — | Anziehen gescheitert: Hinweis (**neu**) | Keine Kombination möglich: „Gerade keine Kombination“ (`VEmptyState`, **neu**) | Wetter wie Heute | `Heute/OtherOutfitsView.swift` |
| Outfitdetail | — | Anziehen/Rückgängig gescheitert: Hinweis (**neu**); Teil inzwischen archiviert → „Angezogen“ deaktiviert | — | — | `Heute/OutfitDetailView.swift` |
| „Warum dieses Outfit?“ | — | — | Ohne Wetter/Termin fehlen diese Zeilen | — | `Heute/WhyOutfitSheet.swift` |
| Kleiderschrank | — | — | „Noch keine Teile“ mit Beispiel-Illustration (10a); keine Treffer: Text nennt Suchbegriff und Filter (10b) | — | `Kleiderschrank/KleiderschrankView.swift` |
| Teil hinzufügen | „Foto wird geladen …“ und „Wird freigestellt …“ mit `ProgressView`; „Wird erkannt …“ | Foto lässt sich nicht laden: eigener Screen mit „Nächstes Foto“ und „Erneut versuchen“ (#153, vorher ohne Meldung); Freistellen gescheitert: eigener Screen mit Tipps und „Ohne Freistellen speichern“ (K-02); Speichern gescheitert: Hinweis „Speichern fehlgeschlagen“ | — | — | `Kleiderschrank/AddItem/AddItemFlowView.swift`, `PhotoUnreadableView.swift`, `CutoutFailureView.swift`, `CutoutResultView.swift`, `AddItemDetailsView.swift` |
| Kleidungsdetail | — | Als getragen markieren / Rückgängig gescheitert: Hinweis (**neu**) | „Noch nie getragen“; ohne Foto „Noch kein Foto“ | — | `Kleiderschrank/ItemDetailView.swift` |
| Teil bearbeiten | Speichern läuft (Button deaktiviert) | „Speichern fehlgeschlagen“ | — | — | `Kleiderschrank/AddItem/AddItemDetailsView.swift` |
| Archiv | — | Wiederherstellen/Löschen gescheitert: „Das hat nicht geklappt“ | „Das Archiv ist leer.“ (`VEmptyState`) | — | `Kleiderschrank/ArchiveView.swift` |
| Entdecken | — | — | Ohne Farbprofil: „Welche Farben passen zu dir?“; zu wenige Teile: „Noch N Teile“; kein Farbpaar: „Noch kein Farbpaar“ | — | `Entdecken/EntdeckenView.swift` |
| Farbkombination | — | Anziehen/Rückgängig gescheitert: Hinweis (**neu**); Teil gelöscht oder archiviert → Button deaktiviert | — | — | `Entdecken/FarbkombinationView.swift` |
| Statistik | — | — | „Noch keine Statistik.“ | — | `Entdecken/StatistikView.swift` |
| Profil | — | — | „Noch keins“ beim Farbprofil | — | `Profil/ProfilView.swift` |
| Farbprofil | — | — | „Noch kein Farbprofil“ (`VEmptyState`) | — | `Profil/ColorProfileScreen.swift` |
| Wetter (Profil) | Ortssuche: `ProgressView` | Suche gescheitert: eigene Meldung (**neu**, vorher gleich wie „nichts gefunden“) | Nichts gefunden: eigene Meldung | — | `Profil/WeatherSettingsView.swift` |
| Kalender (24, 24a) | — | Kein Zugriff: „Kein Kalenderzugriff.“ mit „In Einstellungen erlauben“ | Vor der Freigabe: Hinweis, dass die Liste danach erscheint, und Beispieltermine | — (Termine werden bei jedem Öffnen neu gelesen) | `Profil/KalenderView.swift` |
| Datenschutz / Alle Daten löschen | — | „Nicht alles konnte gelöscht werden. Versuche es noch einmal.“ | — | — | `Profil/DatenschutzView.swift` |
| App-Start: Daten öffnen | — (der Start dauert nur kurz) | **Neu:** „Deine Daten lassen sich nicht öffnen“ mit „Erneut versuchen“ (scheitert es wieder: „Hat wieder nicht geklappt. Es wurde nichts gelöscht.“) und „Alle App-Daten löschen“ nach derselben Bestätigung wie im Datenschutz. Vorher beendete sich die App (`fatalError`). Getestet: `PrivacyUITests.testDamagedStoreCanBeRecovered` mit einer beschädigten Datenbank | — | — | `App/StoreFailedView.swift`, `App/AppSession.swift` |

## Eingabefelder

Regeln in `Packages/VestireCore/Sources/VestireCore/Wardrobe/ItemValidation.swift` und `Packages/VestireServices/Sources/VestireServices/Weather/PlaceQuery.swift`, getestet in `ItemValidationTests` und `PlaceQueryTests`. Meldungen stehen direkt unter dem Feld (Figma: Symbol ⓘ, kein Rot). Solange etwas fehlt, ist „Speichern“ deaktiviert und unter dem Formular steht, was fehlt.

| Feld | Wo | Regel | Meldung |
|---|---|---|---|
| Name | Teil hinzufügen / bearbeiten | Pflicht; Leerzeichen zählen nicht | „Gib dem Teil einen Namen.“ (erst nach Eingabe oder gewählter Kategorie, nicht auf dem leeren Formular) |
| | | höchstens 40 Zeichen (**neu**) | „Der Name darf höchstens 40 Zeichen haben.“ |
| Kategorie | Teil hinzufügen / bearbeiten | Pflicht | „Wähle eine Kategorie.“ (Zusammenfassung unter dem Formular) |
| Hauptfarbe | Teil hinzufügen / bearbeiten | Auswahl aus festen Farben, vorbelegt (Grau oder erkannte Farbe) | — (kann nicht ungültig sein) |
| Saison | Teil hinzufügen / bearbeiten | mindestens eine (**neu**); ohne Saison würde das Teil kaum vorgeschlagen | „Wähle mindestens eine Saison.“ |
| Marke | Teil hinzufügen / bearbeiten | optional, höchstens 30 Zeichen (**neu**) | „Die Marke darf höchstens 30 Zeichen haben.“ |
| Größe | Teil hinzufügen / bearbeiten | optional, höchstens 10 Zeichen (**neu**) | „Die Größe darf höchstens 10 Zeichen haben.“ |
| Zusammenfassung | unter dem Formular | alle verletzten Regeln (**neu**) | „Zum Speichern fehlt noch etwas bei: Name und Kategorie.“ |
| Ortssuche | Profil → Wetter | mindestens 2 Buchstaben (**neu**) | „Gib mindestens 2 Buchstaben ein.“ |
| | | nichts gefunden | „Keinen Ort mit diesem Namen gefunden. Prüfe die Schreibweise.“ |
| | | Suche gescheitert (**neu** getrennt) | „Die Suche hat nicht geklappt. Prüfe die Verbindung und versuch es noch einmal.“ |
| Suche im Kleiderschrank | Kleiderschrank | freier Text, keine Regel nötig; ohne Treffer erklärt der Leer-Zustand den Grund | „Für „…“ gibt es nichts. Probier einen anderen Suchbegriff.“ |
| Fragebogen | Onboarding | je Frage genau eine Antwort | „Weiter“ erst danach aktiv |
| Feedback „Passt das zu dir?“ | Onboarding 06a | genau eine Antwort; „Ja, das passt“ ist vorausgewählt | — (kann nicht leer sein) |
