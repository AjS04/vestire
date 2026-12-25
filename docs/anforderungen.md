# Vestire – Anforderungen (Issues)


## Muss (21)

### [A-01] Onboarding mit Einwilligung

**User Story**

Als neue Nutzerin möchte ich beim ersten Start verstehen, was Vestire macht und welche Daten genutzt werden, damit ich bewusst zustimmen kann.

**Akzeptanzkriterien**

- [ ] Ablauf Willkommen → Dein Alltag → Deine Farben (6 Schritte, Fortschritt sichtbar)
- [ ] Wetter und Kalender sind optional und lassen sich überspringen
- [ ] Vor dem ersten Selfie wird eine ausdrückliche Einwilligung eingeholt; ohne Zustimmung kein Kamerazugriff
- [ ] Jeder Schritt hat einen Weg zurück oder zum Überspringen – keine Sackgasse
- [ ] Danach und bei jedem weiteren Start öffnet die App mit dem Kleiderschrank

**Priorität:** Muss  
**Modul:** Einstieg & Farbanalyse  
**Figma:** Flow-01, 02, 03  
**Anforderungs-ID:** A-01

### [A-02] Farbanalyse per Selfie auf dem Gerät

**User Story**

Als Nutzerin möchte ich per Selfie meinen Farbtyp ermitteln, damit Outfits zu mir passen.

**Akzeptanzkriterien**

- [ ] Die Analyse läuft vollständig auf dem iPhone, kein Upload
- [ ] Ergebnis ist genau einer von 4 Farbtypen (Frühling, Sommer, Herbst, Winter) mit Unterton
- [ ] Ergebnis ist als KI-generiert und illustrativ gekennzeichnet (EU AI Act Art. 50)
- [ ] Es werden keine Rückschlüsse auf Ethnie oder andere sensible Merkmale gezogen (Art. 5)
- [ ] Das Selfie wird nach der Analyse nicht dauerhaft gespeichert und ist vom iCloud-Backup ausgeschlossen

**Priorität:** Muss  
**Modul:** Einstieg & Farbanalyse  
**Figma:** Flow-04, 05  
**Anforderungs-ID:** A-02

### [A-03] Fragebogen statt Selfie

**User Story**

Als Nutzerin ohne Selfie möchte ich meinen Farbtyp über wenige Fragen bestimmen, damit ich die App trotzdem voll nutzen kann.

**Akzeptanzkriterien**

- [ ] 3 Fragen mit Einfachauswahl, Fortschritt 1/3 bis 3/3
- [ ] Ergebnis nutzt dieselben 4 Farbtypen wie die Selfie-Analyse
- [ ] Erreichbar von „Deine Farben“, „Kamera nicht erlaubt“ und „Analyse unterbrochen“
- [ ] Hinweis: Einschätzung ist illustrativ

**Priorität:** Muss  
**Modul:** Einstieg & Farbanalyse  
**Figma:** Flow-03a  
**Anforderungs-ID:** A-03

### [A-04] Kamera nicht erlaubt abfangen

**User Story**

Als Nutzerin, die den Kamerazugriff abgelehnt hat, möchte ich verstehen, wie es weitergeht, damit ich nicht festhänge.

**Akzeptanzkriterien**

- [ ] Bei verweigertem Zugriff erscheint ein eigener Screen statt einer leeren Kamera
- [ ] Button öffnet die iOS-Einstellungen der App
- [ ] Alternative „Fragebogen statt Selfie“ ist direkt erreichbar

**Priorität:** Muss  
**Modul:** Einstieg & Farbanalyse  
**Figma:** Flow-04a  
**Anforderungs-ID:** A-04

### [A-06] Farbprofil anzeigen

**User Story**

Als Nutzerin möchte ich mein Farbprofil mit Beispielfarben sehen, damit ich die Empfehlungen nachvollziehen kann.

**Akzeptanzkriterien**

- [ ] Zeigt Farbtyp (z. B. „Warmer Frühling“), 5 Alltagsfarben und eine kurze Erklärung
- [ ] Hinweis „illustrativ, nicht wissenschaftlich validiert“ ist sichtbar
- [ ] Jederzeit über Profil → Farbprofil erreichbar
- [ ] „Andere Farben“ zeigt, womit man sie kombiniert. Kein Text sagt, dass eine Farbe jemandem nicht steht

**Priorität:** Muss  
**Modul:** Einstieg & Farbanalyse  
**Figma:** Flow-06  
**Anforderungs-ID:** A-06

### [H-01] Tagesoutfit vorschlagen (regelbasiert)

**User Story**

Als Nutzerin möchte ich morgens ein Outfit aus meinem eigenen Schrank sehen, damit ich weniger grübeln muss.

**Akzeptanzkriterien**

- [ ] Zeigt genau ein Outfit aus vorhandenen, nicht archivierten Teilen
- [ ] Regeln berücksichtigen Temperatur/Regen, Termine (falls verbunden) und Farbtyp
- [ ] Ein Begründungssatz erklärt die Auswahl (z. B. „Für 17° und dein Meeting …“)
- [ ] Ab 3 Teilen im Schrank; darunter Hinweis mit Link zum Hinzufügen
- [ ] Kein LLM in v1 – Regeln/Templates, deterministisch testbar
- [ ] Jedes Kleidungsstück kommt dran: Bei täglichem „Anziehen“ ist jedes, das zum Wetter passt, in 28 Tagen mindestens einmal Teil des Vorschlags, in der Palette oder nicht
- [ ] Angegebene Details zählen mit: Unter 12 °C sind luftige Teile seltener dabei, über 20 °C Rollkragen. Ausgeschlossen wird nichts, und Teile ohne Details werden bewertet wie bisher
- [ ] Höchstens ein Accessoire kommt dazu, passend zum Wetter, zu den Kleidungsstücken (Krawatte nur zu Hemd oder Hemdkragen, Gürtel nie zu Leggings, Jogginghose oder Jumpsuit) und zu den Farben: Es bleibt bei einer Akzentfarbe, eine zweite gibt es nur für ein lange nicht getragenes. Passt keins, gibt es keins. Es ändert nie, welche Kleidungsstücke vorgeschlagen werden, bleibt den ganzen Tag dasselbe, und auch jedes passende Accessoire kommt in 28 Tagen dran

**Priorität:** Muss  
**Modul:** Heute  
**Figma:** Flow-07  
**Anforderungs-ID:** H-01

### [H-02] Andere Outfits

**User Story**

Als Nutzerin möchte ich Alternativen sehen, wenn mir der Vorschlag nicht gefällt.

**Akzeptanzkriterien**

- [ ] Mindestens 2 alternative Outfits mit kurzer Begründung, die sich in den Kleidungsstücken unterscheiden, nicht nur im Accessoire
- [ ] „Dieses Outfit wählen“ ersetzt den Vorschlag auf Heute
- [ ] Erreichbar über „Anderes Outfit“ auf Heute und Outfitdetail

**Priorität:** Muss  
**Modul:** Heute  
**Figma:** Flow-08  
**Anforderungs-ID:** H-02

### [H-03] Outfit als getragen markieren mit Rückgängig

**User Story**

Als Nutzerin möchte ich festhalten, was ich trage, damit Statistik und Vorschläge besser werden.

**Akzeptanzkriterien**

- [ ] „Anziehen“/„Angezogen“ erhöht die Trageanzahl jedes Teils um 1 und speichert das Datum
- [ ] Bestätigungsscreen „Gut angezogen.“
- [ ] „Eintrag rückgängig machen“ stellt alle Zähler exakt wieder her
- [ ] Pro Tag höchstens ein Eintrag je Outfit; ein anderes Accessoire macht daraus kein neues
- [ ] Gezählt wird nur, was wirklich getragen wird: nach „Ohne Accessoire“ also nur die Kleidungsstücke

**Priorität:** Muss  
**Modul:** Heute  
**Figma:** Flow-09  
**Anforderungs-ID:** H-03

### [H-04] Heute ohne Farbprofil

**User Story**

Als Nutzerin ohne Farbprofil möchte ich trotzdem einen Vorschlag bekommen, damit die App sofort nützlich ist.

**Akzeptanzkriterien**

- [ ] Hinweiskarte „Noch kein Farbprofil“ oben auf Heute
- [ ] Vorschlag basiert nur auf Wetter und Terminen; die Begründung erwähnt keine Palette
- [ ] Link „Farbprofil erstellen“ führt in die Analyse

**Priorität:** Muss  
**Modul:** Heute  
**Figma:** Flow-07a  
**Anforderungs-ID:** H-04

### [K-01] Teil per Foto hinzufügen mit Freistellung

**User Story**

Als Nutzerin möchte ich ein Kleidungsstück fotografieren und automatisch freistellen lassen, damit mein Schrank aufgeräumt aussieht.

**Akzeptanzkriterien**

- [ ] Kamera oder Mediathek als Quelle
- [ ] Freistellung mit Vision (VNGenerateForegroundInstanceMaskRequest) auf dem Gerät
- [ ] Vergleich Original / Freigestellt; „Erneut fotografieren“ möglich
- [ ] Bis zu 20 Fotos auf einmal aus der Mediathek: nacheinander mit denselben Schritten, jedes lässt sich überspringen, und vor dem vorzeitigen Schließen fragt die App nach
- [ ] Lässt sich ein Foto nicht laden, sagt die App das und bietet das nächste an

**Priorität:** Muss  
**Modul:** Kleiderschrank  
**Figma:** Flow-12, 13  
**Anforderungs-ID:** K-01

### [K-02] Freistellen fehlgeschlagen

**User Story**

Als Nutzerin möchte ich bei einer misslungenen Freistellung wissen, was ich tun kann.

**Akzeptanzkriterien**

- [ ] Eigener Screen mit Original und 3 Tipps (Licht, Hintergrund, Lage)
- [ ] „Erneut fotografieren“ und „Ohne Freistellen speichern“

**Priorität:** Muss  
**Modul:** Kleiderschrank  
**Figma:** Flow-13a  
**Anforderungs-ID:** K-02

### [K-03] Angaben vorschlagen und bearbeiten

**User Story**

Als Nutzerin möchte ich, dass Kategorie, Farbe und Saison vorgeschlagen werden, damit das Erfassen schnell geht.

**Akzeptanzkriterien**

- [ ] Kategorie, Hauptfarbe und Saison sind vorausgefüllt und änderbar
- [ ] Name ist Pflicht; Marke und Größe optional
- [ ] Eine Zeile „Details“ für Art, Ausschnitt, Ärmel und Länge: nur was zur Kategorie passt, alles freiwillig, Speichern geht immer ohne
- [ ] Details und eine fehlende Kategorie werden aus dem Namen vorgeschlagen, die Art auch aus dem Foto; sie sind als „Vorgeschlagen“ markiert und überschreiben nie eine eigene Wahl
- [ ] Kein Preisfeld (keine Preise in v1)

**Priorität:** Muss  
**Modul:** Kleiderschrank  
**Figma:** Flow-14  
**Anforderungs-ID:** K-03

### [K-05] Kleiderschrank durchsuchen und filtern

**User Story**

Als Nutzerin möchte ich Teile schnell finden.

**Akzeptanzkriterien**

- [ ] Suchfeld, Kategorie-Chips, Filter Farbe und Saison
- [ ] Die Suche findet auch die Details („Rollkragen“); bei gewählter Kategorie gibt es den Filter „Art“
- [ ] Trefferzahl wird angezeigt
- [ ] Bei 0 Treffern: Screen „Keine Teile gefunden“ mit „Filter zurücksetzen“

**Priorität:** Muss  
**Modul:** Kleiderschrank  
**Figma:** Flow-10, 10b  
**Anforderungs-ID:** K-05

### [K-06] Leerer Kleiderschrank

**User Story**

Als neue Nutzerin möchte ich wissen, wie ich anfange, wenn mein Schrank noch leer ist.

**Akzeptanzkriterien**

- [ ] Leerzustand mit Erklärung und Button „Erstes Teil hinzufügen“
- [ ] Hinweis, dass Vorschläge ab 3 Teilen erscheinen

**Priorität:** Muss  
**Modul:** Kleiderschrank  
**Figma:** Flow-10a  
**Anforderungs-ID:** K-06

### [K-07] Kleidungsdetail

**User Story**

Als Nutzerin möchte ich zu jedem Teil sehen, wie oft und womit ich es trage.

**Akzeptanzkriterien**

- [ ] Trageanzahl, Anzahl passender Outfits, passende Farben, letzte Tragedaten
- [ ] Zeigt die angegebenen Details, z. B. „Pullover · Rollkragen · Langarm“
- [ ] Teil außerhalb der Palette: „So kombinierst du <Farbe>“ mit zwei passenden Farben aus der Palette, keine Wertung
- [ ] Keine Preise oder Kosten pro Tragen
- [ ] Auch ein Accessoire hat passende Outfits; passt es heute nicht zum Wetter oder fehlt zur Krawatte ein Hemd, steht da, wann Vestire es vorschlägt
- [ ] „Als getragen markieren“

**Priorität:** Muss  
**Modul:** Kleiderschrank  
**Figma:** Flow-16  
**Anforderungs-ID:** K-07

### [K-08] Teil bearbeiten

**User Story**

Als Nutzerin möchte ich Angaben zu einem Teil nachträglich ändern.

**Akzeptanzkriterien**

- [ ] „Bearbeiten“ im Kleidungsdetail öffnet die Angaben mit aktuellen Werten
- [ ] Eine andere Kategorie entfernt nur die Details, die es dort nicht gibt
- [ ] Änderungen sind sofort in Schrank und Vorschlägen sichtbar

**Priorität:** Muss  
**Modul:** Kleiderschrank  
**Figma:** Flow-16  
**Anforderungs-ID:** K-08

### [K-09] Teil archivieren und wiederherstellen

**User Story**

Als Nutzerin möchte ich Teile, die ich gerade nicht trage, ausblenden, ohne ihren Verlauf zu verlieren.

**Akzeptanzkriterien**

- [ ] „Teil archivieren“ fragt per Dialog nach Bestätigung
- [ ] Archivierte Teile erscheinen nicht in Schrank und Vorschlägen; Trageverlauf bleibt
- [ ] Archiv unter Kleiderschrank → Archiv mit „Wiederherstellen“ je Teil

**Priorität:** Muss  
**Modul:** Kleiderschrank  
**Figma:** Flow-16, 16a, 16b  
**Anforderungs-ID:** K-09

### [P-01] Daten löschen

**User Story**

Als Nutzerin möchte ich meine Daten vollständig löschen können, damit ich die Kontrolle behalte (DSGVO).

**Akzeptanzkriterien**

- [ ] „Selfies und Farbprofil löschen“ und „Alle App-Daten löschen“
- [ ] Beide Aktionen mit Bestätigungsdialog
- [ ] Aufbewahrungsfrist ist auf dem Datenschutz-Screen genannt
- [ ] Nach dem Löschen enthält die App keine Reste (auch nicht im App-Container)

**Priorität:** Muss  
**Modul:** Profil & Datenschutz  
**Figma:** Flow-22  
**Anforderungs-ID:** P-01

### [P-02] Ehrliche Datenschutz-Übersicht

**User Story**

Als Nutzerin möchte ich, dass jede Datenschutzaussage in der App stimmt.

**Akzeptanzkriterien**

- [ ] „Deine Selfies bleiben auf deinem iPhone“ stimmt technisch (Backup-Ausschluss)
- [ ] Status von Kalender und Standort ist auf Profil, Datenschutz und Heute identisch
- [ ] Keine Daten an Dritte außer der Wetterabfrage bei Bright Sky (auf ca. 10 km gerundeter Standort) und – nur bei der Ortssuche – dem Suchtext an Apple; beides wird in der App genannt.

**Hinweis:** iCloud-Backup: Kleiderschrank, Fotos und Farbprofil sind Teil des iOS-Backups, damit sie auf ein neues iPhone umziehen; Selfies werden nie gespeichert. In der App genannt (R9a).

**Priorität:** Muss  
**Modul:** Profil & Datenschutz  
**Figma:** Flow-21, 22  
**Anforderungs-ID:** P-02

### [Q-01] Barrierefreiheit

**User Story**

Als Nutzerin mit Einschränkungen möchte ich die App vollständig bedienen können.

**Akzeptanzkriterien**

- [ ] Textkontrast mindestens WCAG AA (4,5:1)
- [ ] Touch-Ziele mindestens 44 × 44 pt
- [ ] VoiceOver-Labels für alle Bedienelemente und Bilder

**Priorität:** Muss  
**Modul:** Querschnitt  
**Figma:** alle  
**Anforderungs-ID:** Q-01

### [Q-02] Lokale Datenhaltung

**User Story**

Als Nutzerin möchte ich, dass meine Daten auf dem iPhone bleiben.

**Akzeptanzkriterien**

- [ ] SwiftData lokal, kein eigenes Backend, kein Login in v1
- [ ] Daten bleiben nach Neustart und Update erhalten

**Priorität:** Muss  
**Modul:** Querschnitt  
**Figma:** –  
**Anforderungs-ID:** Q-02


## Soll (11)

### [A-05] Unterbrochene Analyse

**User Story**

Als Nutzerin, deren Analyse abgebrochen wurde, möchte ich neu starten oder ausweichen können, damit kein halbes Ergebnis entsteht.

**Akzeptanzkriterien**

- [ ] Wird die App während der Analyse geschlossen, startet sie beim nächsten Öffnen mit dem Screen „Analyse unterbrochen“
- [ ] Es wird nichts gespeichert; das Selfie wird verworfen
- [ ] Optionen: „Analyse neu starten“ oder „Fragebogen nutzen“

**Priorität:** Soll  
**Modul:** Einstieg & Farbanalyse  
**Figma:** Flow-05a  
**Anforderungs-ID:** A-05

### [A-07] Farbprofil bestätigen („Passt das zu dir?“)

**User Story**

Als Nutzerin möchte ich das Ergebnis korrigieren können, damit Vorschläge zu meinem Gefühl passen.

**Akzeptanzkriterien**

- [ ] Auswahl: passt / eher kühler / eher kräftiger / unsicher
- [ ] Die Antwort wird gespeichert und fließt in die Outfitregeln ein
- [ ] „Analyse wiederholen“ ist möglich

**Priorität:** Soll  
**Modul:** Einstieg & Farbanalyse  
**Figma:** Flow-06a  
**Anforderungs-ID:** A-07

### [H-05] Outfitdetail mit Erklärung

**User Story**

Als Nutzerin möchte ich sehen, aus welchen Teilen ein Outfit besteht und warum die Farben harmonieren.

**Akzeptanzkriterien**

- [ ] Liste aller Teile mit Bild
- [ ] Erklärung der Farbharmonie bezogen auf den Farbtyp, ohne Wertung („Dein eigener Mix“, wenn keine Palettenfarbe dabei ist)
- [ ] Aktionen „Anderes Outfit“ und „Angezogen“
- [ ] „Ohne Accessoire“ lässt es für heute weg, auf allen Seiten; „Mit Accessoire“ holt es zurück

**Priorität:** Soll  
**Modul:** Heute  
**Figma:** Flow-17  
**Anforderungs-ID:** H-05

### [K-04] Gespeichert mit Rückgängig

**User Story**

Als Nutzerin möchte ich ein versehentlich gespeichertes Teil sofort zurücknehmen können.

**Akzeptanzkriterien**

- [ ] Bestätigung „Ein Liebling mehr.“ mit Rückgängig-Aktion
- [ ] „Noch ein Teil hinzufügen“ und „Zum Kleiderschrank“

**Priorität:** Soll  
**Modul:** Kleiderschrank  
**Figma:** Flow-15  
**Anforderungs-ID:** K-04

### [E-01] Entdecken: Kombinationen aus dem eigenen Schrank

**User Story**

Als Nutzerin möchte ich neue Kombinationen aus vorhandenen Teilen entdecken.

**Akzeptanzkriterien**

- [ ] Zeigt Farbtyp-Karte und Kombinationen nur aus eigenen Teilen
- [ ] Farbkombination mit Erklärung und „Diese Kombination anziehen“
- [ ] Keine Kauf- oder Shoppingvorschläge

**Priorität:** Soll  
**Modul:** Entdecken & Statistik  
**Figma:** Flow-18, 19  
**Anforderungs-ID:** E-01

### [E-02] Statistik der letzten 30 Tage

**User Story**

Als Nutzerin möchte ich sehen, wie viel von meinem Schrank ich wirklich trage.

**Akzeptanzkriterien**

- [ ] Anteil getragener Teile, Trageeinträge, Verlauf je Woche, meist- und selten getragene Teile
- [ ] Keine Preise, kein Vergleich mit anderen Personen

**Priorität:** Soll  
**Modul:** Entdecken & Statistik  
**Figma:** Flow-20  
**Anforderungs-ID:** E-02

### [E-03] Leere Statistik

**User Story**

Als neue Nutzerin möchte ich verstehen, warum die Statistik noch leer ist.

**Akzeptanzkriterien**

- [ ] Leerzustand mit Fortschritt „0 von 3 Einträgen“
- [ ] Button „Zum heutigen Outfit“

**Priorität:** Soll  
**Modul:** Entdecken & Statistik  
**Figma:** Flow-20a  
**Anforderungs-ID:** E-03

### [P-03] Wetter einbinden

**User Story**

Als Nutzerin möchte ich, dass das Wetter in den Vorschlag einfließt.

**Akzeptanzkriterien**

- [ ] Daten von Bright Sky (DWD), Standort manuell oder ungefähr
- [ ] Offline/Fehler: letzter bekannter Stand mit Hinweis, Vorschlag funktioniert weiter
- [ ] Wetter ist abschaltbar

**Priorität:** Soll  
**Modul:** Profil & Datenschutz  
**Figma:** Flow-07, 22  
**Anforderungs-ID:** P-03

### [P-04] Kalender optional verbinden

**User Story**

Als Nutzerin möchte ich Termine berücksichtigen lassen, ohne dass Vestire etwas verändert.

**Akzeptanzkriterien**

- [ ] Nur Lesezugriff über EventKit; Auswahl einzelner Kalender
- [ ] Verweigerter Zugriff führt zu „Kein Kalenderzugriff“ mit Weg zu den Einstellungen
- [ ] Ohne Kalender funktioniert Heute weiterhin

**Priorität:** Soll  
**Modul:** Profil & Datenschutz  
**Figma:** Flow-24, 24a  
**Anforderungs-ID:** P-04

### [P-05] Erscheinungsbild und Lesbarkeit

**User Story**

Als Nutzerin möchte ich Hell/Dunkel wählen und die Systemtextgröße nutzen.

**Akzeptanzkriterien**

- [ ] System / Hell / Dunkel umschaltbar
- [ ] Dynamic Type, erhöhter Kontrast und reduzierte Bewegung werden unterstützt

**Priorität:** Soll  
**Modul:** Profil & Datenschutz  
**Figma:** Flow-23  
**Anforderungs-ID:** P-05

### [Q-03] Automatisierte Tests für Outfitlogik

**User Story**

Als Team wollen wir die Outfitregeln automatisch prüfen, damit Änderungen nichts kaputt machen.

**Akzeptanzkriterien**

- [ ] XCTest-Fälle für Regen, Kälte, Termin, ohne Farbprofil, < 3 Teile, nur archivierte Teile
- [ ] UI-Test für den Hauptpfad Onboarding → Heute → Angezogen

**Priorität:** Soll  
**Modul:** Querschnitt  
**Figma:** –  
**Anforderungs-ID:** Q-03


## Kann (2)

### [P-06] Outfit teilen

**User Story**

Als Nutzerin möchte ich ein Outfit als Bild teilen.

**Akzeptanzkriterien**

- [ ] Share-Sheet mit Outfitbild und App-Namen
- [ ] Geteilt wird nur das Bild – kein Selfie, kein Farbprofil, kein Standort

**Priorität:** Kann  
**Modul:** Profil & Datenschutz  
**Figma:** Flow-09a  
**Anforderungs-ID:** P-06

### [P-07] Widget mit Tagesoutfit

**User Story**

Als Nutzerin möchte ich mein Tagesoutfit auf dem Homescreen sehen.

**Akzeptanzkriterien**

- [ ] Kleines und mittleres Widget mit Outfitbild und Wetter
- [ ] Tippen öffnet Heute

**Priorität:** Kann  
**Modul:** Heute  
**Figma:** –  
**Anforderungs-ID:** P-07

---

## Nicht-Ziele in v1

Diese Punkte sind bewusst nicht Teil der Abgabe.

| Punkt | Grund |
|---|---|
| Widget mit Tagesoutfit (P-07, #31) | Kann-Anforderung. Ein Widget läuft als eigenes Programm und bräuchte einen gemeinsamen Speicher mit der App, also einen Umzug von Datenbank und Fotos. Das Risiko kurz vor der Abgabe steht in keinem Verhältnis zum Nutzen |
| Konto, Anmeldung, eigener Server, Abgleich zwischen Geräten | Alle Daten bleiben auf dem iPhone (O2) |
| Analyse-Werkzeuge | Keine Daten an Dritte außer Wetter und Ortssuche (R10) |
| Kaufpreis und Kosten pro Tragen | Absichtlich aus dem Design entfernt |
| Eigener Bildschirm für viele Fotos auf einmal (Figma 12.1 bis 12.3) | Mehrere Fotos laufen nacheinander durch den vorhandenen Ablauf (K-01, D5) |
| Favoriten | Kein Teil der Anforderungen (R13) |
| Farbkarte teilen | Nicht in A-01 bis A-07 (O4) |
| Andere Sprachen als Deutsch | (R6) |

---

## Änderungen

| Datum | Anforderung | Änderung | Grund |
|---|---|---|---|
| 25.12.2026 | H-01, K-07 (#152) | Kriterium zum Accessoire genauer: Es passt auch zu den Kleidungsstücken, und zwei Akzentfarben sind die Ausnahme. Gemessen in `docs/beleg/engine-analyse.md`: 70 statt 239 von 420 Tagen | Review von PR #156 |
| 25.12.2026 | K-01 (#153) | Zwei neue Kriterien: bis zu 20 Fotos auf einmal und eine Meldung, wenn sich ein Foto nicht laden lässt. Der Punkt steht nicht mehr unter „Nicht-Ziele“ | Interview P1, 24.12.2026 |
| 25.12.2026 | K-06 (#153) | Kriterium unverändert, aber erst jetzt ganz erfüllt: Der Hinweis auf 3 Teile fehlte im leeren Kleiderschrank | Beim Umsetzen von #153 gefunden |
| 25.12.2026 | A-01 (#153) | Neues Kriterium: Die App öffnet mit dem Kleiderschrank, er ist der erste Tab, Heute der zweite (D1) | Interview P1, 24.12.2026 |
| 24.12.2026 | H-01, H-02, H-03, H-05, K-07 (#152) | Je ein Kriterium: Accessoires gehören zum Outfit, höchstens eins, für heute abwählbar. Verglichen werden Outfits ohne sie. Regeln und Messung in `docs/beleg/engine-analyse.md` | Interview P1, 24.12.2026 |
| 24.12.2026 | K-03, K-05, K-07, K-08 (#151) | Vier freiwillige Details je Teil: Art, Ausschnitt, Ärmel und Länge. Vorgeschlagen aus dem Namen und dem Foto, zu sehen auf Kleidungsdetail, zu finden über Suche und Filter „Art“ | Interview P1, 24.12.2026 |
| 24.12.2026 | H-01 (#151) | Neues Kriterium: Die Details zählen beim Wetter mit. Dafür eine neue Regel in der Bewertung (V8), gemessen in `docs/beleg/engine-analyse.md` | Interview P1, 24.12.2026 |
| 24.12.2026 | A-06, K-07, H-05 (#150) | Je ein Kriterium: Texte über Farben sagen, womit man etwas kombiniert, und werten nichts ab. Geprüft von `NoJudgingTests` | Interview P1, 24.12.2026 |
| 24.12.2026 | H-01 (#150) | Neues Kriterium: Jedes Kleidungsstück kommt dran, auch außerhalb der Palette. Dafür eine neue Regel in der Bewertung (V7), gemessen in `docs/beleg/engine-analyse.md` | Interview P1, 24.12.2026 |
| 17.12.2026 | P-07 (#31) | Gestrichen („Won't“), siehe Nicht-Ziele | Aufwand und Risiko kurz vor der Abgabe |
| 14.12.2026 | P-02 (#26) | Drittes Kriterium: statt „nur Stadt“ stehen dort der auf ca. 10 km gerundete Standort an Bright Sky und der Suchtext der Ortssuche an Apple. Neuer Hinweis zum iCloud-Backup | Die Prüfung in #59 zeigte, dass die Ortssuche Apple nutzt und dass Kleiderschrank, Fotos und Farbprofil im iOS-Backup liegen. Beides bleibt so und wird in der App genannt (R9, R9a in `docs/design-specs.md`) |
