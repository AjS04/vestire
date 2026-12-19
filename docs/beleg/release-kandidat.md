# Release Candidate (V1)

| | |
|---|---|
| Tag | [`v1.0.0-rc2`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc2) (Vorabversion, veröffentlicht am 19.12.2026); ersetzt [`v1.0.0-rc1`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc1) vom 18.12.2026 |
| Commit | `9a5199e3` auf `main` (Merge von PR #112) |
| Version | 1.0.0 |
| Starten | [README → App starten](../../README.md#app-starten): `./scripts/bootstrap.sh`, dann in Xcode das Schema **Vestire**, ein iPhone-17-Simulator und ⌘R. Für genau diesen Stand vorher `git checkout v1.0.0-rc2` |

## Neu seit rc1

Fünf Fehler aus [bekannte-fehler.md](bekannte-fehler.md) behoben, je ein Issue und ein PR:

| Fehler | Anforderung | Issue / PR |
|---|---|---|
| Kategorie lernt aus Korrekturen (nach 2 gleichen), 8 weitere Vision-Labels | K-03 | #102 / #103 |
| „Foto entfernen“ in „Teil bearbeiten“ | K-08 | #104 / #105 |
| Wetterkarte zeigt „Schnee“; Outfit wie bei Regen | P-03 | #106 / #107 |
| Helle Neutraltöne → Beige, gedämpfte Violetttöne → Lila | K-03 (Farbe) | #108 / #109 |
| Namensfeld wächst bei größter Schrift auf bis zu 3 Zeilen | Q-01 | #110 / #111, #112 |

## Läufe auf diesem Commit

Alle grün. Der erste vollständige Lauf auf `ddbde3d` ([50491859184](https://github.com/AjS04/vestire/actions/runs/50491859184)) scheiterte an `AccessibilityLargeTextUITests.testEmptyWardrobeAndAddItem`: Das mehrzeilige Namensfeld meldet außerhalb des Bildschirms keinen Rahmen, die Test-Hilfe scrollte deshalb in die falsche Richtung. Behoben in PR #112 (nur Test-Code); im selben Lauf scheiterte `testFullItemCycle` einmal an „Größe“, lokal dreimal grün und im zweiten Lauf ebenfalls grün.

| Lauf | Ergebnis | Tests | Dauer |
|---|---|---|---|
| [CI 50540814870](https://github.com/AjS04/vestire/actions/runs/50540814870) (Push auf `main`): Debug- und Release-Build, Unit-Tests | erfolgreich | 388 Unit-Tests | 4 min |
| [UI-Tests Smoke 50540814868](https://github.com/AjS04/vestire/actions/runs/50540814868) | erfolgreich | 9, davon 1 übersprungen | 17 min (Tests 608 s) |
| [UI-Tests vollständig 50540829403](https://github.com/AjS04/vestire/actions/runs/50540829403), Job `features` | erfolgreich | 55, davon 1 übersprungen | 89 min (4822 s) |
| derselbe Lauf, Job `audit` (Bedienungshilfen Hell und Dunkel) | erfolgreich | 10 | 53 min (2619 s) |
| derselbe Lauf, Job `audit-contrast` (erhöhter Kontrast) | erfolgreich | 10 | 56 min (2810 s) |

Übersprungen wird jeweils `AppearanceUITests.testSystemFollowsIPhone`: Der Simulator auf GitHub wechselt nicht zwischen Hell und Dunkel; der Test prüft das in der Einstellungen-App und überspringt sich dann. Die Unit-Tests einzeln (CI-Lauf oben): VestireCore 247, VestireServices 128, DesignSystem 13, je unter 3 s Laufzeit. In der Testmatrix: 388 Unit-Tests und 65 UI-Tests (davon laufen die 10 Bedienungshilfen-Tests im Job `audit-contrast` ein zweites Mal).

Bekannte Fehler und Einschränkungen dieses Stands: [bekannte-fehler.md](bekannte-fehler.md).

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
