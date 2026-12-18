# Bekannte Fehler und Einschränkungen (Release Candidate v1.0.0-rc1)

Stand: 17.12.2026. Schwere: **hoch** = ein Ablauf geht nicht oder ein Ergebnis ist falsch, ohne dass man es merkt; **mittel** = funktioniert, aber spürbar schlechter; **niedrig** = Kleinigkeit oder nur in seltenen Fällen. Keiner der Punkte führt zu Datenverlust oder schickt Daten vom Gerät.

## Funktion

| Fehler oder Einschränkung | Schwere | Umgehung | Beleg |
|---|---|---|---|
| Die Kategorie wird oft nicht erkannt. Visions Klassifikator kennt keine Röcke, Hemden/T-Shirts, schlichten Kleider, Shorts und Tanktops; „Rock“ wird nie vorgeschlagen | mittel | Kategorie selbst wählen; ohne sichere Erkennung ist keine vorausgewählt, „Speichern“ wartet auf die Auswahl | `CategorySuggester.table`, `docs/status.md` (K-03) |
| Freistellen und Kategorie-Erkennung laufen nur auf einem echten iPhone; im Simulator endet „Freistellen“ immer auf „Das hat nicht geklappt.“ | mittel (nur Simulator) | „Ohne Freistellen speichern“ oder „Manuell hinzufügen“; zum Prüfen ein iPhone nutzen | `docs/status.md` (Cut-out needs a real iPhone) |
| Die Farbanalyse per Selfie nutzt Schwellenwerte, die noch nicht mit echten Selfies abgestimmt sind | mittel | „Passt das zu dir?“ beantworten oder den Fragebogen nutzen; das Ergebnis ist als „KI-generiert · illustrativ“ gekennzeichnet | `SelfieThresholds`, Gerätetests |
| Ein Foto lässt sich ersetzen, aber nicht entfernen | niedrig | Teil löschen und ohne Foto neu anlegen | `docs/beleg/crud.md` |
| Schnee wird als Regen angezeigt | niedrig | – (Outfit mit Jacke passt trotzdem) | `WeatherContext` hat kein Schnee-Merkmal |
| Farbklassifikation: Eierschale zählt als Gelb, Flieder als Rosa | niedrig | Farbe im Formular selbst wählen | `ColorFamily` |
| Anlässe aus dem Kalender gehen noch nicht in die Bewertung ein (P-04 vorbereitet, nicht angeschlossen) | niedrig | – | `docs/status.md` (Engine inputs) |

## Darstellung und Barrierefreiheit

| Fehler oder Einschränkung | Schwere | Umgehung | Beleg |
|---|---|---|---|
| Das Namensfeld ist bei größter Schrift einzeilig, lange Namen laufen aus dem Bild | niedrig | Text wird beim Tippen verschoben; gespeichert wird der ganze Name | `docs/design-qa.md` |
| Titel, Tasten und Chips wachsen nur bis zu einer Obergrenze | niedrig | Absicht: lange deutsche Wörter würden sonst mitten im Wort umbrechen. Lesetexte wachsen ohne Grenze | `docs/beleg/barrierefreiheit.md` |
| Symbole in Hinweisen und Listen bleiben bei großer Schrift klein | niedrig | Sie wiederholen nur den Text daneben | `docs/beleg/barrierefreiheit.md` |
| Bewusste Abweichungen vom Figma-Entwurf | – | – | `docs/beleg/abweichungen.md` |

## Noch nicht auf einem Gerät geprüft

| Punkt | Schwere | Stand |
|---|---|---|
| Kamera, Freistellen, Gesichtsanalyse mit echten Fotos | mittel | Gerätetests in `docs/status.md`, fällig 18.12.2026 |
| VoiceOver-Durchgang (im Simulator gibt es kein VoiceOver; die Lesereihenfolge ist aus dem Bedienungshilfen-Baum geprüft) | mittel | Gerätetest |
| Dateischutz: Fotos sind bei gesperrtem iPhone nicht lesbar | mittel | Im Code gesetzt und im Quelltext geprüft; der Test braucht ein Gerät |
| Teilen-Ziele außerhalb des Simulators (Nachrichten, AirDrop, „Bild sichern“) | niedrig | Im Simulator öffnet sich das Teilen-Menü (UI-Test); die Ziele selbst gehören zu iOS |

## Tests

| Punkt | Schwere | Umgehung |
|---|---|---|
| Die Bedienungshilfen-Prüfung von iOS (`performAccessibilityAudit`) bricht manchmal mit „Audit failed to complete in time“ ab, vor allem wenn der Mac nebenher baut. Bei größter Schrift lief die Kontrastprüfung auf Heute in 3 von 6 Versuchen in diese Grenze und ist dort deshalb ausgelassen | niedrig | Test einzeln wiederholen; Kontrast ist bei normaler Schrift in Hell, Dunkel und mit erhöhtem Kontrast geprüft |
| GitHub hat zeitweise keinen macOS-Rechner frei; der Lauf endet dann „cancelled“ oder „failure“ ohne einen einzigen Schritt | niedrig | Lauf neu starten (`gh run rerun`) |
| `AccessibilityLargeTextUITests.testEmptyWardrobeAndAddItem` schlug am 16.12.2026 einmal fehl: erster Test auf einem frisch angelegten iOS-26.5-Simulator; ✕ im Onboarding wurde nach 11,75 s getippt, als die Taste tippbar war, die App antwortete weiter, blieb aber 30 s lang im Onboarding. Danach 66 Starts ohne Fehler: 4 Wiederholungen (2 davon auf frisch gelöschtem Simulator), 29 Starts mit ✕ unter hoher Last, 24 auf zwei frischen Simulatoren ohne Last, 9 in einem abgebrochenen dritten Lauf; auch auf GitHub grün. Ausgeschlossen: Last, frischer Simulator, abweichende Startargumente. Im Code (`OnboardingFlowView.close()`, `RootView`, `AppSession`) fand sich kein Weg, auf dem das Onboarding offen bleibt. Ursache unbekannt, nichts geändert | niedrig | Test wiederholen; tritt der Fehler erneut auf, das Ergebnis-Bundle (`.xcresult`) aufheben |
