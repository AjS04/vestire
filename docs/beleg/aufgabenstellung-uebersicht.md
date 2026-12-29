# Aufgabenstellung: Übersicht und Nachweise

Stand: 28.12.2026, `main` nach PR #169; V1 und V2 am 29.12.2026 ergänzt. Jeder Punkt der Aufgabenstellung (Mobile Anwendungen, Abgabe **03.02.2027, 23:59**) im Wortlaut, mit Stand und Nachweis.

**Stand:**
- **erfüllt** – im Repository belegt.
- **teilweise** – das Fehlende ist genannt.
- **offen** – noch nicht vorhanden.
- **offen – Nicht-Code** – liegt außerhalb des Codes, beim Team (Figma, Forschung, PDF).

## Analyse (15 Punkte)

| Punkt | Wortlaut | Stand | Nachweis / was fehlt |
|---|---|---|---|
| A1 | Projektbrief (eine Seite): Problem, Zielnutzer:innen, Evidenz, Produktziel, Randbedingungen, Annahmen und drei messbare Erfolgskriterien. | offen – Nicht-Code | Im Repository gibt es keinen Projektbrief. Fehlt: die ganze Seite, vor allem Evidenz und drei messbare Erfolgskriterien. Randbedingungen lassen sich aus `README.md` und `CLAUDE.md` übernehmen (iOS 26, nur auf dem Gerät, keine Analyse-Werkzeuge) |
| A2 | Nutzerforschung: mindestens zwei Interviews oder Beobachtungen pro Person bzw. mindestens acht pro Team. Dokumentiert mit Belegnotizen, Pain Points, Bedürfnissen und zwei bis drei Nutzungsszenarien. Jede Aussage verweist auf einen Beleg. | offen – Nicht-Code | Im Repository gibt es keine Interviews oder Beobachtungen. Fehlt: Interviews und Beobachtungen mit Belegnotizen, Pain Points, Bedürfnisse, 2–3 Szenarien |
| A3 | Anforderungen und MVP: Tabelle Bedürfnis → Anforderung → Funktion, Priorisierung nach MoSCoW (Must, Should, Could and Won't have) und mindestens drei explizite Nicht-Ziele. | teilweise | Erfüllt: 34 Anforderungen als User Stories mit Muss (21) / Soll (11) / Kann (2), dazu „Won't“ (P-07) und 8 Nicht-Ziele in [anforderungen.md](../anforderungen.md#nicht-ziele-in-v1). Fehlt: die Tabelle Bedürfnis → Anforderung → Funktion. Die Bedürfnisse kommen aus A2 |

## Gestaltung (20 Punkte)

| Punkt | Wortlaut | Stand | Nachweis / was fehlt |
|---|---|---|---|
| G1 | Nutzerreisen und Abläufe in Figma: Navigationskarte, Systemzustände sowie Happy-Path, Alternativpfad, Fehlerpfad und Wiederherstellungspfad für die Kernfunktion. Ergänzt um einen Machbarkeitscheck. | offen – Nicht-Code | Vorhanden: Figma-Seiten „Vestire v2“ und „· Dunkel“ mit Hauptpfad und „Sonderfälle & Fehlerzustände“, 10 Prototyp-Flows ([design.md](../design.md)). Die Navigationskarte aus dem Code steht in [pflichtanforderungen.md](pflichtanforderungen.md#p1-navigationskarte). Fehlt: eine Navigationskarte in Figma, die vier Pfade ausdrücklich benannt, ein Machbarkeitscheck |
| G2 | Low-Fidelity-Prototyp in Figma: Wireframes des Kernablaufs, getestet mit mindestens einer Person anhand eines Aufgabenskripts. Dokumentation von drei Usability-Problemen und den daraus abgeleiteten Änderungen. | teilweise – Wireframes und Skript fertig, Test mit ≥1 Person offen (Phxn-tom, bis 04.01.) | Figma-Seite „G2 · Lo-Fi“: 8 Wireframes W1–W8 des Kernablaufs „Kleidungsstück anlegen“, klickbarer Prototyp, Aufgabenskript mit 5 Aufgaben, Vorlage für U1–U3 ([lofi-test.md](lofi-test.md)). Erstellt nach dem Hi-Fi-Design als reduzierte Fassung für den Test. Fehlt: der Test und die 3 Usability-Probleme mit Änderungen |
| G3 | UI-Prototyp und Designsystem in Figma: High-Fidelity-Kernbildschirme, ein Designsystem mit Typografie, Abständen und Farbrollen sowie mindestens fünf wiederverwendbare Komponenten mit ihren Zuständen (Standard, Laden, Fehler, deaktiviert). | erfüllt | 56 High-Fidelity-Screens je Darstellung (Hell und Dunkel), 5 davon mit „(nicht in v1)“ markiert, am 25.12.2026 an die App angeglichen, Nachtrag am 28.12.2026, Farbvariablen „Vestire v2 · Theme“, Komponenten auf „Components v2“ ([design.md](../design.md)). Fünf Sets mit Standard, Laden, Fehler und Deaktiviert in Figma und im Code: `Vestire/Button`, `Vestire/FormInput`, `Vestire/ListRow`, `Vestire/ClothingCard`, `Vestire/WeatherCard` ([komponenten.md](komponenten.md), `docs/screenshots/beleg/komponenten/`) |

## Entwicklung (35 Punkte)

| Punkt | Wortlaut | Stand | Nachweis / was fehlt |
|---|---|---|---|
| D1 | Architektur und Backlog: Komponentendiagramm, begründete Entscheidungen zu Stack, Zustand und Datenquelle, Risikoliste sowie ein Backlog mit Issues, die sich auf Anforderungen zurückführen lassen. | erfüllt | [architektur.md](architektur.md) (Diagramm, Entscheidungen, Risiken, Issue → Anforderung → PR → Test), [stack-abweichung.md](stack-abweichung.md) |
| D2 | Grundgerüst: Projektstruktur, Navigation und ein vertikaler Schnitt von der Oberfläche bis zum Repository, mindestens ein automatisierter Test. | erfüllt | [grundgeruest.md](grundgeruest.md) (Durchstich „Kleidungsstück anlegen“ mit Tests) |
| D3 | Kernfunktionalität: Persistenz (lokal oder über eine simulierte Schnittstelle), sichtbare Lade-, Fehler-, Leer- und Veraltet-Zustände, Repository-Tests und eine dokumentierte Strategie für die Aktualisierung der Daten. | erfüllt | SwiftData lokal ([grundgeruest.md](grundgeruest.md)); Zustände in [zustaende-und-validierung.md](zustaende-und-validierung.md); Repository-Tests `WardrobeStoreTests`, `ImageStoreTests`, `WeatherTests` u. a.; Strategie in [datenaktualisierung.md](datenaktualisierung.md) |
| D4 | Plattformintegration: mindestens eine Gerätefunktion mit Erklärung vor dem Systemdialog, Behandlung der Ablehnung, Ersatzverhalten und einem Fehlertest. Dokumentation, welche Daten erhoben werden und warum. | erfüllt | [datenerhebung.md](datenerhebung.md): Kamera, Gesichtsanalyse, Fotos, Standort, Kalender, Teilen; Fehlertests z. B. `SelfieUITests.testCameraDenied`, `KalenderUITests.testRefusedLeadsToNoAccessAndHeuteWorks` |

## Validierung (15 Punkte)

| Punkt | Wortlaut | Stand | Nachweis / was fehlt |
|---|---|---|---|
| V1 | Release-Kandidat: lauffähige App auf Emulator oder Gerät, deren Funktionsumfang dem Backlog entspricht. | erfüllt | Tag `v1.0.0-rc6` (vorher rc1 bis rc3 und rc5, rc4 übersprungen), alle Läufe auf diesem Commit grün, zwei Teile des vollen UI-Laufs erst in einer Wiederholung, Muss 21/21, Soll 11/11 ausgeliefert ([release-kandidat.md](release-kandidat.md)). Geprüft im Simulator; der letzte Gerätetest lief mit rc2, der Gerätetest der aktuellen Version ist noch offen |
| V2 | Qualitätsbericht: Testmatrix aus Anforderungen und Abläufen mit mindestens einem Unit-Test, einem Widget- oder Integrationstest sowie einem End-to-End- oder manuellen Test einer kritischen Nutzerreise. Dazu bekannte Fehler, eine Prüfung auf Sicherheit und Datenschutz sowie Befunde zur Barrierefreiheit und Usability. | teilweise | Erfüllt: [testmatrix.md](testmatrix.md) (532 Unit-, 76 UI-Tests, End-to-End `JourneyUITests.testCriticalJourney`), manueller Gerätetest T1–T11 mit `v1.0.0-rc2` auf einem iPhone 13 mit iOS 27, alle bestanden ([geraetetest.md](geraetetest.md)), [bekannte-fehler.md](bekannte-fehler.md), [sicherheit-datenschutz.md](sicherheit-datenschutz.md), [barrierefreiheit.md](barrierefreiheit.md). Fehlt: Befunde zur **Usability** (kommen aus dem Test in G2, [lofi-test.md](lofi-test.md)) und der Gerätetest der aktuellen Version. Der Dateischutz bei gesperrtem iPhone ist nur im Code geprüft. Die Rückmeldungen aus dem Gerätetest (Aussehen, Outfit-Vorschläge, Ausrichtung) sind Eindrücke, keine Usability-Befunde mit Aufgabenskript |

## Übereinstimmung Design und App (5 Punkte)

| Anforderung | Stand | Nachweis |
|---|---|---|
| App entspricht Figma in Aufbau, Navigation und Zuständen, Abweichungen begründet | erfüllt | [abweichungen.md](abweichungen.md), Gegenüberstellungen in `docs/screenshots/beleg/screens/` |

## Pflichtanforderungen P1–P9

Wortlaut und Nachweise in [pflichtanforderungen.md](pflichtanforderungen.md).

| Punkt | Stand |
|---|---|
| P1 Navigation, P2 Anlegen bis Löschen, P4 Repository, P5 Zustände, P6 Eingabeprüfung, P7 Tests, P8 Git, P9 Figma-Design | erfüllt |
| P3 Riverpod mit Notifiern | erfüllt als genehmigte Abweichung ([stack-abweichung.md](stack-abweichung.md)) |

## Abgaben

| Nr. | Wortlaut | Stand | Nachweis / was fehlt |
|---|---|---|---|
| 1 | Belegarbeit als PDF mit einem Umfang von 15 bis 20 Seiten ohne Anhang. Sie dokumentiert alle Ergebnisse der Bereiche Analyse, Gestaltung, Entwicklung und Validierung, begründet die wesentlichen Entscheidungen und benennt Abweichungen zwischen Design und App. | offen – Nicht-Code | Das PDF selbst. Die Dokumente in `docs/beleg/` sind als Quellen dafür gedacht |
| 2 | Repository mit vollständiger Commit-Historie, Feature-Branches und Pull Requests. Keine Zugangsdaten, keine generierten Build-Ordner. | erfüllt | 88 zusammengeführte PRs aus Feature-Branches (Stand 27.12.2026) ([pflichtanforderungen.md](pflichtanforderungen.md#p8-git-workflow-in-zahlen)). Keine Build-Ordner im Repository (`.gitignore`: `DerivedData/`, `build/`, `.build/`, `Vestire.xcodeproj/`; `Config/Local.xcconfig` nicht eingecheckt). Keine Zugangsdaten: Suche über die Historie ohne Treffer ([sicherheit-datenschutz.md](sicherheit-datenschutz.md)) |
| 3 | Figma-Dateien mit den Gestaltungsergebnissen. Die Dateien sind für die Lehrkraft lesbar freigegeben, und die Versionsgeschichte bleibt erhalten. | offen – Nicht-Code | Datei „Vestire“ (`z1eEpZCqt8s9ExWdb9g64T`). Fehlt: die Freigabe für die Lehrkraft. Ergebnisse aus G1 und G2 kommen dazu |
| 4 | Lauffähige App als Build oder als Anleitung für den Start im Emulator, im Repository beschrieben. | erfüllt | [README → App starten](../../README.md#app-starten), Release `v1.0.0-rc6` mit derselben Anleitung |
| 5 | Individueller Beitrag bei Teamarbeit: Übersicht, welche Person welche Artefakte, Commits, Pull Requests und Figma-Bereiche verantwortet hat. | teilweise | [beitraege.md](beitraege.md): Commits, PRs, Issues und Dateien je Person, Stand 15.12.2026. Fehlt: die Figma-Bereiche je Person und eine Aktualisierung kurz vor der Abgabe |
| 6 | Kennzeichnung: Bilder, Icons und fremder Code sind mit Quelle angegeben. KI-Unterstützung wird kurz beschrieben. | teilweise | [quellen-und-ki.md](quellen-und-ki.md): Dienste, Frameworks, Icons (SF Symbols), Schrift, Testporträts. Fehlt: die Kurzbeschreibung der KI-Unterstützung, die Herkunft von `sample-garment.jpg`, die Literatur zu den Farbtypen und zu `SelfieThresholds` |

## Bewertung (100 Punkte)

| Bereich | Punkte | Stand |
|---|---|---|
| Analyse A1–A3 | 15 | A1, A2 offen – Nicht-Code; A3 teilweise |
| Gestaltung G1–G3 | 20 | G1 offen – Nicht-Code; G2 teilweise; G3 erfüllt |
| Entwicklung D1–D4 | 35 | erfüllt |
| Validierung V1–V2 | 15 | V1 erfüllt; V2 teilweise (Usability) |
| Übereinstimmung Design und App | 5 | erfüllt |
| Belegarbeit (Form, Umfang, Begründungen) und Git-Verlauf | 10 | Git-Verlauf erfüllt; PDF offen – Nicht-Code |

## Bestehensregeln

| Regel | Stand | Nachweis / was fehlt |
|---|---|---|
| Alle Ergebnisse A1–V2 liegen vor (fehlende Teile begründet) | offen | A1, A2, G1 fehlen; A3, G2, V2 teilweise (siehe oben) |
| P1–P9 erfüllt | erfüllt | [pflichtanforderungen.md](pflichtanforderungen.md) |
| App startet ohne Fehler, Tests laufen durch | erfüllt | Läufe auf `v1.0.0-rc6` ([release-kandidat.md](release-kandidat.md)): 531 Unit-Tests, voller UI-Lauf [51919323707](https://github.com/AjS04/vestire/actions/runs/51919323707) mit 21 + 42 + 11 + 11 Tests, dazu fünfmal `testFullItemCycle`; zwei Teile waren erst in einer Wiederholung grün. Der nächtliche Lauf vom 27.12.2026 ([52079031984](https://github.com/AjS04/vestire/actions/runs/52079031984)) auf demselben Commit ist mit denselben Zahlen grün, kein Test ist gescheitert |
| Zustand in Notifiern (→ Abweichung) | erfüllt als genehmigte Abweichung | [stack-abweichung.md](stack-abweichung.md) |
| App entspricht Figma in Aufbau, Navigation und Zuständen, Abweichungen begründet | erfüllt | [abweichungen.md](abweichungen.md) |
| Bei Teamarbeit individueller Beitrag nachweisbar | teilweise | [beitraege.md](beitraege.md); Figma-Bereiche fehlen |
