# Aufgabenstellung: Übersicht und Nachweise

Stand: 18.12.2026. Checkliste der Punkte aus der Aufgabenstellung des Belegs (Mobile Anwendungen, Abgabe 03.02.2027) mit Stand und Nachweis. Die Aufgabenstellung selbst liegt nicht im Repository.

- **Wortlaut:** P1–P9 stehen im Original. Bei den übrigen Punkten ist nur das Thema aus der bisherigen Arbeit bekannt; wo auch das fehlt, steht „Wortlaut fehlt“ und kein Stand.
- **Stand:** ☑ erledigt, ◐ teilweise, ☐ offen, – unbekannt.

## A – Wortlaut fehlt

| Punkt | Inhalt | Stand | Nachweis |
|---|---|---|---|
| A1 | Wortlaut fehlt | – | – |
| A2 | Wortlaut fehlt | – | – |
| A3 | Wortlaut fehlt | – | – |

## G – Gestaltung

| Punkt | Inhalt | Stand | Nachweis |
|---|---|---|---|
| G1 | Wortlaut fehlt | – | – |
| G2 | Wortlaut fehlt | – | – |
| G3 | Komponenten mit den Zuständen Standard, Laden, Fehler, Deaktiviert (Thema, nicht Wortlaut) | ◐ im Code erledigt; Spiegelung in Figma offen (@AjS04) | [komponenten.md](komponenten.md), `docs/screenshots/beleg/komponenten/` |

## D – Dokumentation (Thema, nicht Wortlaut)

| Punkt | Inhalt | Stand | Nachweis |
|---|---|---|---|
| D1 | Architektur: Komponenten, Entscheidungen, Risiken, Rückverfolgung Backlog → Test | ☑ | [architektur.md](architektur.md), [stack-abweichung.md](stack-abweichung.md) |
| D2 | Grundgerüst: Projektstruktur, Navigation, ein Durchstich | ☑ | [grundgeruest.md](grundgeruest.md) |
| D3 | Datenaktualisierung: Zustand „veraltet“, erneuter Versuch, Regeln zum Neuladen | ☑ | [datenaktualisierung.md](datenaktualisierung.md) |
| D4 | Datenerhebung je Gerätefunktion | ☑ | [datenerhebung.md](datenerhebung.md) |

## V – Version (Thema, nicht Wortlaut)

| Punkt | Inhalt | Stand | Nachweis |
|---|---|---|---|
| V1 | Release Candidate | ☑ Tag `v1.0.0-rc1` | [release-kandidat.md](release-kandidat.md), [bekannte-fehler.md](bekannte-fehler.md) |
| V2 | Sicherheit und Datenschutz, Barrierefreiheit, Tests | ◐ Prüfungen im Simulator und im Code erledigt; Gerätetests (VoiceOver, Dateischutz bei gesperrtem iPhone) offen | [sicherheit-datenschutz.md](sicherheit-datenschutz.md), [barrierefreiheit.md](barrierefreiheit.md), [testmatrix.md](testmatrix.md) |

## P – Pflichtanforderungen (Wortlaut)

| Punkt | Wortlaut | Stand | Nachweis |
|---|---|---|---|
| P1 | Alle Bildschirme der Kernfunktion sind mit Navigation verbunden. | ☑ | [pflichtanforderungen.md](pflichtanforderungen.md#p1-alle-bildschirme-der-kernfunktion-sind-mit-navigation-verbunden) (Navigationskarte) |
| P2 | Die Kernfunktion ist vollständig nutzbar: Daten können angelegt, angezeigt, geändert und gelöscht werden. | ☑ | [crud.md](crud.md), [grundgeruest.md](grundgeruest.md) |
| P3 | Der Zustand wird mit Riverpod verwaltet. Die Logik liegt in Notifiern bzw. AsyncNotifiern. Widgets lesen den Zustand über ref.watch. | ☑ als genehmigte Abweichung | [stack-abweichung.md](stack-abweichung.md) |
| P4 | Die Oberfläche greift über ein Repository auf die Daten zu. | ☑ | [stack-abweichung.md](stack-abweichung.md), [pflichtanforderungen.md](pflichtanforderungen.md) |
| P5 | Lade-, Fehler- und Leerzustände sind sichtbar. Fehler werden verständlich angezeigt. | ☑ | [zustaende-und-validierung.md](zustaende-und-validierung.md), [datenaktualisierung.md](datenaktualisierung.md) |
| P6 | Eingaben werden geprüft. Ungültige Eingaben erhalten eine klare Meldung. | ☑ | [zustaende-und-validierung.md](zustaende-und-validierung.md) |
| P7 | Tests: mindestens drei Unit-Tests für die Logik und ein Widget-Test für einen Bildschirm. | ☑ 369 Unit-Tests, 62 UI-Tests | [testmatrix.md](testmatrix.md) |
| P8 | Git: ein Repository mit Feature-Branches, aussagekräftigen Commits und mindestens einem Merge. | ☑ 47 zusammengeführte PRs | [pflichtanforderungen.md](pflichtanforderungen.md#p8-git-workflow-in-zahlen), [beitraege.md](beitraege.md) |
| P9 | Die App entspricht dem Figma-Design. | ☑ mit begründeten Abweichungen | [abweichungen.md](abweichungen.md), `docs/screenshots/beleg/screens/` |

## Abgaben 1–6 – Wortlaut fehlt

| Abgabe | Inhalt | Stand | Nachweis |
|---|---|---|---|
| 1 | Wortlaut fehlt | – | – |
| 2 | Wortlaut fehlt | – | – |
| 3 | Wortlaut fehlt | – | – |
| 4 | Wortlaut fehlt | – | – |
| 5 | Wortlaut fehlt | – | – |
| 6 | Wortlaut fehlt | – | – |

Für die Abgabe vorbereitete Dokumente, noch keiner Abgabe-Nummer zugeordnet:

- **README „App starten“:** [README.md](../../README.md#app-starten)
- **Quellen und KI-Werkzeuge:** [quellen-und-ki.md](quellen-und-ki.md); die Kurzbeschreibung ist noch offen.
- **Beiträge je Person:** [beitraege.md](beitraege.md); kurz vor der Abgabe neu erzeugen.

## Punkteverteilung

Wortlaut fehlt.
