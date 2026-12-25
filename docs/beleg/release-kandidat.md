# Release Candidate (V1)

| | |
|---|---|
| Tag | [`v1.0.0-rc5`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc5) (Vorabversion, veröffentlicht am 25.12.2026); davor [`rc3`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc3), [`rc2`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc2) und [`rc1`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc1). Einen rc4 gibt es nicht, siehe unten |
| Nächster Stand | `v1.0.0-rc6`, noch ohne Tag. Der nächste nächtliche Lauf auf `main` nach dem Merge der vier PRs ist sein vollständiger Lauf |
| Commit | `3275975` auf `main` (Merge von PR #149) |
| Version | 1.0.0 |
| Starten | [README → App starten](../../README.md#app-starten): `./scripts/bootstrap.sh`, dann in Xcode das Schema **Vestire**, ein iPhone-17-Simulator und ⌘R. Für genau diesen Stand vorher `git checkout v1.0.0-rc5` |

Seit dem 24.12.2026 gilt der **Feature-Freeze**: Es kommen nur noch Fehlerbehebungen und Befunde aus dem Usability-Test. Ausnahmen gibt es zwei: den Datenzugriff über ein Repository (P4, #141), ohne sichtbare Änderung, und vier Änderungen nach dem ersten Interview (Interview P1, 24.12.2026): #150 Farben ohne Wertung, #151 mehr Angaben zu Teilen, #152 Accessoires in Outfits, #153 Kleiderschrank zuerst. Sie sind nicht Teil von rc5. Nach dem Review kamen sie am 25.12.2026 auf `main` (PRs #154 bis #157) und gehören zum nächsten Stand, `v1.0.0-rc6`.

## Läufe auf diesem Commit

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
| 1 | `AppearanceUITests.testChoiceAppliesAndPersists` | iOS wertete den Tipp auf „Dunkel“ als Systemgeste, die App bekam ihn nicht |
| 3 | `testFullItemCycle` | Der Test gab der App 5 s für „38“. Eine einzelne Abfrage dauerte 4,2 s. Der Text war danach vollständig |
| 4 | `testFullItemCycle` | Dasselbe beim Namen „Testteil“ |
| lokal, 1 | `AccessibilityUITests.testStatistik` | Der Tipp auf „Deine Statistik“ ging verloren wie in Versuch 1 der auf „Dunkel“ |

## Neu seit rc2

| Stand | Änderung | Anforderung | Issue / PR |
|---|---|---|---|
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
