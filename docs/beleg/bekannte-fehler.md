# Bekannte Fehler und Einschränkungen (Release Candidate v1.0.0-rc6)

Stand: 29.12.2026. Schwere: **hoch** = ein Ablauf geht nicht oder ein Ergebnis ist falsch, ohne dass man es merkt; **mittel** = funktioniert, aber spürbar schlechter; **niedrig** = Kleinigkeit oder nur in seltenen Fällen. Keiner der Punkte führt zu Datenverlust oder schickt Daten vom Gerät.

## Behoben nach rc6

| Fehler | Behoben durch |
|---|---|
| Die App hatte kein Icon, auf dem Home-Bildschirm stand der leere Platzhalter | #165: Icon in Hell, Dunkel und Getönt, erzeugt aus den SVGs in `design/app-icon/` |
| Der Startbildschirm hatte nicht die Hintergrundfarbe der App, beim Öffnen konnte sie kurz aufblitzen | #165: Farbe `LaunchBackground`, gleich wie `surface/background` (`LaunchScreenTests`). Der Startbildschirm richtet sich nach dem iPhone, nicht nach der Auswahl unter „Erscheinungsbild“ |

## Behoben in rc6

| Fehler | Behoben durch |
|---|---|
| Im offenen Menü „Mehr“ ging ein Tipp verloren, wenn im selben Moment die Meldung „Archiviert“ verschwand (10 s nach dem Archivieren, in Kleiderschrank und Heute). Das Menü blieb offen, ein zweiter Tipp half | #159 / PR #160: Nur noch die Meldung selbst hängt am zuletzt archivierten Teil, das Menü wird nicht mehr neu aufgebaut (`testMenuKeepsTapWhileToastGoes` in `WardrobeUITests` und `HeuteUITests`) |

## Behoben in rc5

rc4 wurde übersprungen, die Gründe stehen in [release-kandidat.md](release-kandidat.md#rc4-wurde-übersprungen).

| Fehler | Behoben durch |
|---|---|
| Outfit-Vorschläge wiederholten sich stark, z. B. 2 verschiedene in 14 Sommertagen | #129 / PR #130: neue Bewertung, vorher und nachher gemessen in [engine-analyse.md](engine-analyse.md) |
| Der Vorschlag wechselte um 1 Uhr (Sommerzeit: 2 Uhr) statt um Mitternacht | #129 / PR #130: Es zählt der Kalendertag des iPhones, nicht der Tag in GMT (`ScoringRulesTests`) |

## Behoben in rc3

| Fehler | Behoben durch |
|---|---|
| Beim schnellen Tippen gingen in Textfeldern Buchstaben verloren | #125 / PR #126 |

## Behoben in rc2

| Fehler | Behoben durch |
|---|---|
| Kategorie-Erkennung lernte nicht aus Korrekturen, „Rock“ wurde nie vorgeschlagen | #102 / PR #103: lernt nach 2 gleichen Korrekturen; „kilt“ → Rock und 7 weitere Vision-Labels |
| Ein Foto ließ sich ersetzen, aber nicht entfernen | #104 / PR #105: „Foto entfernen“ in „Teil bearbeiten“ |
| Schnee wurde als Regen angezeigt | #106 / PR #107: „Schnee“ mit `cloud.snow`; die Outfitwahl bleibt wie bei Regen. Schneeregen (`sleet`) ist nur mit einer aus der Schnee-Antwort abgeleiteten Testdatei geprüft, nicht mit einer echten Bright-Sky-Antwort |
| Eierschale und Creme zählten als Gelb, Flieder als Rosa | #108 / PR #109: helle Neutraltöne → Beige, gedämpfte Violetttöne → Lila |
| Das Namensfeld war bei größter Schrift einzeilig, lange Namen liefen aus dem Bild | #110 / PR #111: wächst auf bis zu 3 Zeilen (`docs/screenshots/beleg/fixes/`) |

## Funktion

| Fehler oder Einschränkung | Schwere | Umgehung | Beleg |
|---|---|---|---|
| Die Kategorie wird oft nicht vorgeschlagen. Visions Klassifikator kennt keine Hemden, T-Shirts, schlichten Kleider, Shorts und Tanktops; „Rock“ schlägt die Tabelle nur bei „kilt“ vor. Seit rc2 lernt die App aus Korrekturen: Nach 2 gleichen Korrekturen für dasselbe Vision-Label wird die gewählte Kategorie vorausgewählt. Auf einem iPhone 13 hat das Lernen funktioniert (Gerätetest T4); wie oft Vision bei echten Fotos gar kein passendes Label liefert, ist nicht gezählt | mittel | Kategorie selbst wählen; ohne sichere Erkennung ist keine vorausgewählt, „Speichern“ wartet auf die Auswahl | `CategorySuggester.table`, `CategoryLearning` (K-03, #102) |
| Freistellen und Kategorie-Erkennung laufen nur auf einem echten iPhone; im Simulator endet „Freistellen“ immer auf „Das hat nicht geklappt.“ | mittel (nur Simulator) | „Ohne Freistellen speichern“ oder „Manuell hinzufügen“; zum Prüfen ein iPhone nutzen | `docs/status.md` (Cut-out needs a real iPhone) |
| Die Farbanalyse per Selfie nutzt Schwellenwerte, die noch nicht mit echten Selfies abgestimmt sind. Der Ablauf funktioniert auf einem iPhone (Gerätetest T7), geprüft mit einer Person; ob der Farbtyp stimmt, ist damit nicht belegt | mittel | „Passt das zu dir?“ beantworten oder den Fragebogen nutzen; das Ergebnis ist als „KI-generiert · illustrativ“ gekennzeichnet | `SelfieThresholds`, [geraetetest.md](geraetetest.md) |
| Farbklassifikation: Sehr helle Pfirsich- und Weizentöne (wheat, peach puff, moccasin) zählen als Orange, Vanille, Ecru und Blassgold als Gelb. Eierschale, Creme und Flieder sind seit rc2 behoben (#108) | niedrig | Farbe im Formular selbst wählen | `ColorFamily`, PR #109 |
| Das Outfit des Tages bleibt, auch wenn es deutlich wärmer oder kälter wird; nur die Jacke kommt dazu oder fällt weg (#129). Nach einem kalten Morgen kann es am Nachmittag zu warm sein | niedrig | „Anderes Outfit“: Die Alternativen richten sich nach dem aktuellen Wetter | [engine-analyse.md](engine-analyse.md) |
| Mit wenigen Teilen wiederholen sich Outfits weiter: Mit den 12 Beispielteilen, Farbprofil und ohne „Anziehen“ kommen im Sommer 4 statt der angestrebten 5 verschiedenen in 14 Tagen | niedrig | Mehr Teile anlegen oder „Anziehen“ nutzen; Getragenes wird seltener vorgeschlagen | [engine-analyse.md](engine-analyse.md) |
| Die App ist einmal auf der leeren Statistik abgestürzt: am 28.12.2026 im Simulator (iOS 26.5, Hell), während die Bedienungshilfen-Prüfung die Schriftgröße mehrmals schnell wechselte. In 1 von 26 Durchläufen von `testStatistik` auf GitHub. Ursache nicht geklärt: Der Absturzbericht nennt die auslösende Stelle nicht; Reste im Speicher deuten auf die Sprach- und Formatfunktionen von iOS, die App ist als Auslöser aber nicht ausgeschlossen. Am 28.12.2026 lokal in 55 Durchläufen nicht nachgestellt (40 normal, 15 mit Address Sanitizer; Xcode 27.3, iOS 26.5, `main` `7697170`): kein Absturz, kein Abbruch der Prüfung. GitHub nutzt Xcode 26.6 und andere Rechner, der Fehler ist damit nicht ausgeschlossen. Im nächtlichen Lauf vom 29.12.2026 bestanden beide Teile der Bedienungshilfen-Prüfung. #172 bleibt offen | niedrig | App neu öffnen | #172, `AccessibilityUITests.testStatistik` |
| Anlässe aus dem Kalender gehen noch nicht in die Bewertung ein (P-04 vorbereitet, nicht angeschlossen) | niedrig | – | `docs/status.md` (Engine inputs) |

## Darstellung und Barrierefreiheit

| Fehler oder Einschränkung | Schwere | Umgehung | Beleg |
|---|---|---|---|
| Titel, Tasten und Chips wachsen nur bis zu einer Obergrenze | niedrig | Absicht: lange deutsche Wörter würden sonst mitten im Wort umbrechen. Lesetexte wachsen ohne Grenze | `docs/beleg/barrierefreiheit.md` |
| Symbole in Hinweisen und Listen bleiben bei großer Schrift klein | niedrig | Sie wiederholen nur den Text daneben | `docs/beleg/barrierefreiheit.md` |
| Bewusste Abweichungen vom Figma-Entwurf | – | – | `docs/beleg/abweichungen.md` |

## Noch nicht auf einem Gerät geprüft

| Punkt | Schwere | Stand |
|---|---|---|
| Dateischutz: Fotos sind bei gesperrtem iPhone nicht lesbar | mittel | Im Code gesetzt und im Quelltext geprüft; in der Oberfläche nicht sichtbar, deshalb nicht Teil des Gerätetests |
| Die aktuelle Version: Der Gerätetest lief mit `v1.0.0-rc2`. Alle Änderungen danach (rc3 bis rc6, App-Icon) sind nur im Simulator geprüft | mittel | Gerätetest der aktuellen Version offen |

## Auf dem Gerät geprüft (20.12.2026)

Gerätetest T1–T11 mit `v1.0.0-rc2` auf einem iPhone 13 mit iOS 27, alle bestanden ([geraetetest.md](geraetetest.md)). Für rc2 sind damit diese Punkte geprüft:

| Punkt | Gerätetest |
|---|---|
| Kamera und Freistellen mit echten Fotos | T3 |
| Gesichtsanalyse mit einem echten Selfie | T7 |
| VoiceOver-Durchgang „Teil hinzufügen“ | T9 |
| Teilen-Ziele außerhalb des Simulators, auch „Bild sichern“ | T8 |

## Tests

| Punkt | Schwere | Umgehung |
|---|---|---|
| Die Bedienungshilfen-Prüfung von iOS (`performAccessibilityAudit`) bricht manchmal mit „Audit failed to complete in time“ ab, vor allem wenn der Mac nebenher baut. Bei größter Schrift lief die Kontrastprüfung auf Heute in 3 von 6 Versuchen in diese Grenze und ist dort deshalb ausgelassen | niedrig | Test einzeln wiederholen; Kontrast ist bei normaler Schrift in Hell, Dunkel und mit erhöhtem Kontrast geprüft |
| GitHub hat zeitweise keinen macOS-Rechner frei; der Lauf endet dann „cancelled“ oder „failure“ ohne einen einzigen Schritt | niedrig | Lauf neu starten (`gh run rerun`) |
| `AccessibilityLargeTextUITests.testEmptyWardrobeAndAddItem` schlug am 16.12.2026 einmal fehl: erster Test auf einem frisch angelegten iOS-26.5-Simulator; ✕ im Onboarding wurde nach 11,75 s getippt, als die Taste tippbar war, die App antwortete weiter, blieb aber 30 s lang im Onboarding. Danach 66 Starts ohne Fehler: 4 Wiederholungen (2 davon auf frisch gelöschtem Simulator), 29 Starts mit ✕ unter hoher Last, 24 auf zwei frischen Simulatoren ohne Last, 9 in einem abgebrochenen dritten Lauf; auch auf GitHub grün. Ausgeschlossen: Last, frischer Simulator, abweichende Startargumente. Im Code (`OnboardingFlowView.close()`, `RootView`, `AppSession`) fand sich kein Weg, auf dem das Onboarding offen bleibt. Ursache nie nachgewiesen, vermutlich der Fehler des Simulators in der nächsten Zeile | niedrig | Test wiederholen |
| Der Simulator verliert einzelne Tipps: Er meldet den Touchscreen des Tests doppelt an und bricht die Berührung ab, die App bekommt den Tipp nicht. Nachgewiesen im Systemprotokoll („unknown digitizer“) bei 3 von 1.715 Berührungen: „Dunkel“ am 24.12.2026, ✕ im Onboarding und Tab „Heute“ am 26.12.2026. Im Code der App fand sich keine Ursache | niedrig (nur Simulator) | Die meisten UI-Tests wiederholen einen verlorenen Tipp höchstens einmal und protokollieren ihn („Second tap“); die übrigen folgen mit #163. Braucht dieselbe Taste das in zwei Läufen, im Systemprotokoll des Ergebnis-Bundles nachsehen |
| Apples Kontrastprüfung brach am 26.12.2026 auf Entdecken (Dunkel, erhöhter Kontrast, Seite 2) zweimal hintereinander nach 15 s ab. In der Wiederholung des Laufs bestand derselbe Test ohne Abbruch. Ursache nicht geklärt, ein Kontrastfehler wurde nicht gemeldet. Am 28.12.2026 geschah dasselbe auf Entdecken (Dunkel, normaler Kontrast, Seite 3); dieser Teil wurde nicht wiederholt. Im nächtlichen Lauf vom 29.12.2026 bestanden beide Teile ohne Abbruch | niedrig | Lauf wiederholen |
