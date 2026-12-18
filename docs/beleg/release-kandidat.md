# Release Candidate (V1)

| | |
|---|---|
| Tag | [`v1.0.0-rc1`](https://github.com/AjS04/vestire/releases/tag/v1.0.0-rc1) (Vorabversion, veröffentlicht am 18.12.2026) |
| Commit | `45afe6279c615aab8abda99fd94a0c46140e0dbb` auf `main` (Merge von PR #96) |
| Version | 1.0.0 |
| Starten | [README → App starten](../../README.md#app-starten): `./scripts/bootstrap.sh`, dann in Xcode das Schema **Vestire**, ein iPhone-17-Simulator und ⌘R. Für genau diesen Stand vorher `git checkout v1.0.0-rc1` |

## Läufe auf diesem Commit

Alle grün; keine Wiederholung nötig.

| Lauf | Ergebnis | Tests | Dauer |
|---|---|---|---|
| [CI 50169861277](https://github.com/AjS04/vestire/actions/runs/50169861277) (Push auf `main`): Debug- und Release-Build, Unit-Tests | erfolgreich | 365 Unit-Tests | 7 min |
| [UI-Tests Smoke 50169861225](https://github.com/AjS04/vestire/actions/runs/50169861225) | erfolgreich | 9, davon 1 übersprungen | 13 min Tests (765 s) |
| [UI-Tests vollständig 50169890119](https://github.com/AjS04/vestire/actions/runs/50169890119), Job `features` | erfolgreich | 50, davon 1 übersprungen | 81 min (4871 s) |
| derselbe Lauf, Job `audit` (Bedienungshilfen Hell und Dunkel) | erfolgreich | 10 | 48 min (2883 s) |
| derselbe Lauf, Job `audit-contrast` (erhöhter Kontrast) | erfolgreich | 10 | 40 min (2374 s) |

Übersprungen wird jeweils `AppearanceUITests.testSystemFollowsIPhone`: Der Simulator auf GitHub wechselt nicht zwischen Hell und Dunkel; der Test prüft das in der Einstellungen-App und überspringt sich dann. Die Unit-Tests einzeln (lokal, 18.12.2026): VestireCore 233, VestireServices 119, DesignSystem 13, je unter 3 s Laufzeit.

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
