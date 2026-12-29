# Release Candidate (V1)

| | |
|---|---|
| Tag | [`v1.0.0-rc6`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc6) (Vorabversion, veröffentlicht am 26.12.2026); davor [`rc5`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc5), [`rc3`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc3), [`rc2`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc2) und [`rc1`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc1). Einen rc4 gibt es nicht, siehe unten |
| Commit | `2594948` auf `main` (Merge von PR #162) |
| Version | 1.0.0 |
| Starten | [README → App starten](../../README.md#app-starten): `./scripts/bootstrap.sh`, dann in Xcode das Schema **Vestire**, ein iPhone-17-Simulator und ⌘R. Für genau diesen Stand vorher `git checkout v1.0.0-rc6` |

**Auf einem echten iPhone:** rc6 ist im Simulator geprüft. Der letzte Gerätetest (T1–T11, 20.12.2026, iPhone 13) lief mit `v1.0.0-rc2` ([geraetetest.md](geraetetest.md)). Der Gerätetest der aktuellen Version ist noch offen. Eine Veröffentlichung im App Store ist nicht geplant, sie ist laut Aufgabenstellung (Abschnitt 2) nicht Bestandteil der Arbeit.

Seit dem 24.12.2026 gilt der **Feature-Freeze**: Es kommen nur noch Fehlerbehebungen und Befunde aus dem Usability-Test. Ausnahmen gibt es zwei: den Datenzugriff über ein Repository (P4, #141), ohne sichtbare Änderung, und vier Änderungen nach dem ersten Interview (Interview P1, 24.12.2026): #150 Farben ohne Wertung, #151 mehr Angaben zu Teilen, #152 Accessoires in Outfits, #153 Kleiderschrank zuerst. Nach dem Review kamen sie am 25.12.2026 auf `main` (PRs #154 bis #157); sie sind Teil von rc6, nicht von rc5.

## Läufe auf diesem Commit

**Zwei der fünf Teile des nächtlichen Laufs waren erst in einer Wiederholung grün.**

| Lauf | Ergebnis | Tests | Versuch | Dauer |
|---|---|---|---|---|
| [CI 51811631315](https://github.com/AjS04/vestire/actions/runs/51811631315) (Push auf `main`): Debug- und Release-Build, Unit-Tests | bestanden | 531 (VestireCore 368, VestireServices 150, DesignSystem 13) | 3 | 7 min |
| [UI-Tests Smoke 51811631263](https://github.com/AjS04/vestire/actions/runs/51811631263) | bestanden | 8, dazu 1 übersprungen | 3 | 14 min |
| [UI-Tests, nächtlicher Lauf 51919323707](https://github.com/AjS04/vestire/actions/runs/51919323707), Teil `features-1` | bestanden | 21 | 1 | 61 min |
| derselbe Lauf, Teil `features-2` | bestanden | 42, dazu 2 übersprungen | **4** | 69 min |
| Teil `audit` (Bedienungshilfen Hell und Dunkel) | bestanden | 11 | 1 | 66 min |
| Teil `audit-contrast` (erhöhter Kontrast) | bestanden | 11 | **3** | 64 min |
| Teil `item-cycle` (`testFullItemCycle` fünfmal hintereinander, P2) | bestanden | 5 von 5 | 1 | 40 min |

Im ersten Versuch des nächtlichen Laufs sind drei Tests gescheitert:

| Teil | Test | Ursache |
|---|---|---|
| `features-2` | `KomponentenUITests.testStatesAreSpokenAndBlockTaps` | Der Simulator verlor den Tipp auf „Einführung schließen“, die App blieb auf Willkommen |
| `features-2` | `HeuteUITests.testColorProfilePrompt` | Der Simulator verlor den Tipp auf den Tab „Heute“, die App blieb im Kleiderschrank |
| `audit-contrast` | `AccessibilityUITests.testProfil` | Apples Kontrastprüfung brach auf Entdecken (Dunkel, Seite 2) zweimal nach 15 s ab. Die Ursache ist nicht geklärt; ein Kontrastfehler wurde nicht gemeldet |

**Verlorene Tipps:** Der Simulator meldet den Touchscreen des Tests manchmal doppelt an, verliert das Abheben des Fingers und bricht die Berührung ab. In seinem Systemprotokoll steht dann „unknown digitizer“: im Teil `features-2` genau zweimal, genau bei diesen beiden Tipps. Die Tests, die einen so verlorenen Tipp noch nicht wiederholen, werden mit #163 angepasst (nur Tests, nicht Teil von rc6).

**Versuche:** Wiederholt wurden nur diese beiden Teile, auf demselben Commit. In Versuch 2 (beide Teile) und in Versuch 3 (`features-2`) hatte GitHub keinen Rechner, es startete kein Test.

**Wiederholungen in den grünen Teilen:** eine Prüfung wegen Apples Zeitlimit (`testEmptyWardrobeAndAddItem`, „Teil hinzufügen“, beim zweiten Mal bestanden). **Zweite Tipps:** keine.

### Zweiter nächtlicher Lauf (27.12.2026)

Der Lauf [52079031984](https://github.com/AjS04/vestire/actions/runs/52079031984) prüfte denselben Commit `2594948` noch einmal. **Alle fünf Teile sind grün, kein Test ist gescheitert.**

| Teil | Tests | Versuch | Dauer |
|---|---|---|---|
| `features-1` | 21 | 1 | 67 min |
| `features-2` | 42, dazu 2 übersprungen | 1 | 64 min |
| `audit` | 11 | 1 | 66 min |
| `audit-contrast` | 11 | 3 | 61 min |
| `item-cycle` (`testFullItemCycle`) | 5 von 5 | 3 | 28 min |

In den Versuchen 1 und 2 hatte GitHub für `audit-contrast` und `item-cycle` keinen Rechner, es startete kein Test. Apples Kontrastprüfung hing diesmal nicht. **Wiederholte Prüfungen und zweite Tipps:** keine.

### Nächtliche Läufe nach rc6 (28. und 29.12.2026)

| Teil | [28.12.2026](https://github.com/AjS04/vestire/actions/runs/52264189676), `4a03bf0` | [29.12.2026](https://github.com/AjS04/vestire/actions/runs/52486915131), `7697170` |
|---|---|---|
| `features-1` | bestanden (Versuch 2) | kein Rechner |
| `features-2` | bestanden (Versuch 3) | kein Rechner |
| `item-cycle` | bestanden | kein Rechner |
| `audit` | gescheitert (Versuch 4): ein Absturz und ein Abbruch der Kontrastprüfung ([bekannte-fehler.md](bekannte-fehler.md), #172) | bestanden |
| `audit-contrast` | bestanden | bestanden |

„Kein Rechner“ heißt: GitHub hatte keinen Mac frei, es startete kein Test, also ist auch keiner gescheitert. Zwischen den beiden Commits wurden nur Dokumente geändert.

## Läufe auf rc5 (`3275975`)

| Lauf | Ergebnis | Tests | Dauer |
|---|---|---|---|
| [CI 51661418691](https://github.com/AjS04/vestire/actions/runs/51661418691) (Push auf `main`): Debug- und Release-Build, Unit-Tests | bestanden | 433 (VestireCore 274, VestireServices 146, DesignSystem 13) | 7 min |
| [UI-Tests, nächtlicher Lauf 51755539974](https://github.com/AjS04/vestire/actions/runs/51755539974), Teil `features-1` | bestanden | 19 | 53 min |
| derselbe Lauf, Teil `features-2` | bestanden | 37, dazu 2 übersprungen | 54 min |
| Teil `audit` (Bedienungshilfen Hell und Dunkel) | bestanden | 10 | 57 min |
| Teil `audit-contrast` (erhöhter Kontrast) | bestanden | 10 | 53 min |
| Teil `item-cycle` (`testFullItemCycle` fünfmal hintereinander, P2) | bestanden | 5 von 5 | 38 min |

**Versuche:** Vier Teile waren im ersten Versuch grün. Für den Teil mit erhöhtem Kontrast hatte GitHub 15 Minuten lang keinen Rechner, es startete kein Test. Nur dieser Teil wurde danach auf demselben Commit wiederholt und bestand sofort. Kein Test ist gescheitert, und keine Prüfung musste wegen Apples Zeitlimit wiederholt werden.

**Zweite Tipps** (höchstens einer je Tipp, protokolliert, nie in Tests, die einen Tipp selbst prüfen): keine.

## rc4 wurde übersprungen

Der Stand `82e3258` war als `v1.0.0-rc4` vorgesehen, bekam aber keinen Tag. Dafür gab es zwei Gründe:

1. **P4 war nicht erfüllt.** Neun Bildschirme griffen direkt auf die Datenbank zu statt über ein Repository. Dieser Stand konnte also nie die Abgabe werden. Behoben mit #141 (PRs #142, #143, #144).
2. **Der Nachweis für P2 fehlte auf GitHub.** `WardrobeUITests.testFullItemCycle` scheiterte in allen drei Versuchen, die einen Rechner bekamen. Die Ursachen lagen im Test, der für die langsamen Rechner zu knapp gebaut war; Buchstaben gingen nicht verloren. Behoben mit #145 (PR #146).

| Lauf auf `82e3258` | Ergebnis |
|---|---|
| [CI 51599547539](https://github.com/AjS04/vestire/actions/runs/51599547539): Debug- und Release-Build, 417 Unit-Tests | bestanden im 3. Versuch, vorher zweimal kein Rechner |
| [UI-Tests Smoke 51599547484](https://github.com/AjS04/vestire/actions/runs/51599547484) | bestanden, 1 von 9 übersprungen |
| [UI-Tests vollständig 51599557083](https://github.com/AjS04/vestire/actions/runs/51599557083), `features-1` | bestanden, 19 Tests |
| derselbe Lauf, `features-2` | **gescheitert**: Versuch 1 mit 2 Fehlern, Versuche 3 und 4 mit je 1 Fehler in 39 Tests; in Versuch 2 kein Rechner |
| `audit` (Bedienungshilfen Hell und Dunkel) | auf GitHub zweimal kein Rechner, lokal bestanden, 10 Tests |
| `audit-contrast` (erhöhter Kontrast) | auf GitHub zweimal kein Rechner, lokal im 2. Versuch bestanden, 10 Tests |

Die Fehler in `features-2` und in der lokalen Kontrastprüfung:

| Versuch | Test | Ursache |
|---|---|---|
| 1 | `testFullItemCycle` | Der Test fragte die Zeile „Marke“ ab, während sich das Fenster darüber noch schloss. Sie hatte in dem Moment keine gültige Position |
| 1 | `AppearanceUITests.testChoiceAppliesAndPersists` | Der Simulator verlor den Tipp auf „Dunkel“, die App bekam ihn nicht (derselbe Fehler wie bei rc6, im Systemprotokoll nachgewiesen; hier stand zuerst fälschlich eine Systemgeste von iOS) |
| 3 | `testFullItemCycle` | Der Test gab der App 5 s für „38“. Eine einzelne Abfrage dauerte 4,2 s. Der Text war danach vollständig |
| 4 | `testFullItemCycle` | Dasselbe beim Namen „Testteil“ |
| lokal, 1 | `AccessibilityUITests.testStatistik` | Der Tipp auf „Deine Statistik“ ging verloren. Vermutlich derselbe Fehler des Simulators, für diesen Lauf nicht nachgewiesen |

## Neu seit rc2

| Stand | Änderung | Anforderung | Issue / PR |
|---|---|---|---|
| rc6 | Kein Text bewertet Kleidung, die man schon besitzt; jedes Teil kommt dran | A-06, E-01, H-01 | #150 / #154 |
| rc6 | Art, Ausschnitt, Ärmel und Länge als freiwillige Angaben | K-03, K-05, K-08 | #151 / #155 |
| rc6 | Höchstens ein Accessoire pro Outfit, die übrigen Teile bleiben gleich | H-01, H-02, H-05 | #152 / #156 |
| rc6 | Kleiderschrank als erster Tab, mehrere Fotos auf einmal, Hinweis auf 3 Teile | K-01, K-06 | #153 / #157 |
| rc6 | Im offenen Menü „Mehr“ ging ein Tipp verloren, wenn „Archiviert“ verschwand | K-09, H-05 | #159 / #160 |
| rc6 | Nur Tests: feste IDs in einem Unit-Test, der durch Zufall scheiterte | Q-03 | #161 / #162 |
| rc5 | Alle Bildschirme erreichen die Daten über `WardrobeRepository`; ein Test verhindert den direkten Zugriff | P3, P4 | #141 / #142, #143, #144 |
| rc5 | Outfit-Vorschläge wiederholen sich weniger, der Vorschlag des Tages bleibt; Tageswechsel um Mitternacht statt um 1 Uhr | H-01 | #129 / #130 |
| rc5 | Nur Tests: langsame Rechner, Uhrzeit Mittag, Kontrastprüfung, gleiche Outfits in jedem Lauf, je eine protokollierte Wiederholung bei Apples Zeitlimit und bei einem verlorenen Tipp | Q-01, Q-03 | #134, #136, #138, #140, #146 |
| rc3 | Seitentitel nur einmal, ein Seitenrand für alle Screens; Haptik, Druckzustand, weichere Wechsel | Q-01 | #120, #122 |
| rc3 | Beim schnellen Tippen gingen Buchstaben verloren | K-03 | #125 / #126 |

Frühere Behebungen und bekannte Einschränkungen: [bekannte-fehler.md](bekannte-fehler.md).

## Backlog und Umfang

Jede Anforderung aus `docs/anforderungen.md` mit ihrem Issue; „Test-Status“ aus [testmatrix.md](testmatrix.md) (✅ Unit- und UI-Test, 🟡 nur eine Testart, ⏸ nicht umgesetzt).

**Ergebnis:** Muss 21 von 21 ausgeliefert, Soll 11 von 11, Kann 1 von 2 (P-07 Widget bewusst nicht, siehe „Nicht-Ziele in v1“ in `docs/anforderungen.md`).

| ID | Anforderung | Prio | Issue | Ausgeliefert | Test-Status |
|---|---|---|---|---|---|
| A-01 | Onboarding mit Einwilligung | Muss | #1 | ja | ✅ |
| A-02 | Farbanalyse per Selfie auf dem Gerät | Muss | #2 | ja | ✅ |
| A-03 | Fragebogen statt Selfie | Muss | #3 | ja | ✅ |
| A-04 | Kamera nicht erlaubt abfangen | Muss | #4 | ja | 🟡 |
| A-06 | Farbprofil anzeigen | Muss | #6 | ja | ✅ |
| H-01 | Tagesoutfit vorschlagen (regelbasiert) | Muss | #8 | ja | ✅ |
| H-02 | Andere Outfits | Muss | #9 | ja | ✅ |
| H-03 | Outfit als getragen markieren mit Rückgängig | Muss | #10 | ja | ✅ |
| H-04 | Heute ohne Farbprofil | Muss | #11 | ja | ✅ |
| K-01 | Teil per Foto hinzufügen mit Freistellung | Muss | #13 | ja | 🟡 |
| K-02 | Freistellen fehlgeschlagen | Muss | #14 | ja | ✅ |
| K-03 | Angaben vorschlagen und bearbeiten | Muss | #15 | ja | ✅ |
| K-05 | Kleiderschrank durchsuchen und filtern | Muss | #17 | ja | 🟡 |
| K-06 | Leerer Kleiderschrank | Muss | #18 | ja | ✅ |
| K-07 | Kleidungsdetail | Muss | #19 | ja | ✅ |
| K-08 | Teil bearbeiten | Muss | #20 | ja | ✅ |
| K-09 | Teil archivieren und wiederherstellen | Muss | #21 | ja | ✅ |
| P-01 | Daten löschen | Muss | #25 | ja | ✅ |
| P-02 | Ehrliche Datenschutz-Übersicht | Muss | #26 | ja | ✅ |
| Q-01 | Barrierefreiheit | Muss | #32 | ja | ✅ |
| Q-02 | Lokale Datenhaltung | Muss | #33 | ja | ✅ |
| A-05 | Unterbrochene Analyse | Soll | #5 | ja | ✅ |
| A-07 | Farbprofil bestätigen („Passt das zu dir?“) | Soll | #7 | ja | ✅ |
| H-05 | Outfitdetail mit Erklärung | Soll | #12 | ja | ✅ |
| K-04 | Gespeichert mit Rückgängig | Soll | #16 | ja | 🟡 |
| E-01 | Entdecken: Kombinationen aus dem eigenen Schrank | Soll | #22 | ja | ✅ |
| E-02 | Statistik der letzten 30 Tage | Soll | #23 | ja | ✅ |
| E-03 | Leere Statistik | Soll | #24 | ja | ✅ |
| P-03 | Wetter einbinden | Soll | #27 | ja | ✅ |
| P-04 | Kalender optional verbinden | Soll | #28 | ja | ✅ |
| P-05 | Erscheinungsbild und Lesbarkeit | Soll | #29 | ja | ✅ |
| Q-03 | Automatisierte Tests für Outfitlogik | Soll | #34 | ja | ✅ |
| P-06 | Outfit teilen | Kann | #30 | ja | ✅ |
| P-07 | Widget mit Tagesoutfit | Kann | #31 | nein (Won’t) | ⏸ |
