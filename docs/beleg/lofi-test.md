# Low-Fidelity-Prototyp und Usability-Test (G2)

Stand: 19.12.2026. Seite **„G2 · Lo-Fi“** in der Figma-Datei „Vestire“ (`z1eEpZCqt8s9ExWdb9g64T`).

**Zur Entstehung:** Die Lo-Fi-Fassung wurde am 18.12.2026 erstellt, also **nach** dem High-Fidelity-Design („Vestire v2“) und der App. Sie ist eine reduzierte Fassung des Kernablaufs „Kleidungsstück anlegen“ mit Graustufen, Platzhalterbildern und wenigen Bausteinen. Mit ihr soll der Ablauf getestet werden, ohne dass Farben und Bilder ablenken. Sie ist kein früher Entwurf, aus dem das Hi-Fi-Design entstanden ist.

## Inhalt der Seite

**Lo-Fi-Komponenten:**
- `LF/Button` (Primär, Sekundär)
- `LF/TabBar` (aktiv: Heute, Kleiderschrank, Entdecken, Profil)
- `LF/Bild`
- `LF/Feld`

**Wireframes des Kernablaufs:**

| Nr. | Bildschirm | Inhalt |
|---|---|---|
| W1 | Heute | Wetter, Outfit des Tages mit Grund-Chips und „Warum“-Link, Anziehen, Andere Outfits |
| W2 | Kleiderschrank | Kategorien, Raster mit vier Teilen, „+“ zum Hinzufügen |
| W3 | Foto aufnehmen | Kamerabild, Hinweis zum Fotografieren, Auslöser, Link zu den Fotos |
| W4 | Vorschau freigestellt | Umschalter Original/Freigestellt, Weiter, Neu aufnehmen |
| W5 | Angaben | Name, Kategorie, Hauptfarbe, weiteres Feld, Speichern |
| W6 | Gespeichert | Kleiderschrank mit dem neuen Teil, Hinweis „Gespeichert“ mit „Rückgängig“ |
| W7 | Teil-Details | Foto, Kategorie, Farbe, „Getragen“, Bearbeiten, Archivieren |
| W8 | Kamera nicht erlaubt | Erklärung, Einstellungen öffnen, Aus Fotos wählen |

**Klickbarer Prototyp** mit zwei Startpunkten im Präsentationsmodus: „Kernablauf: Teil anlegen“ und „Fehlerpfad: Kamera abgelehnt“.

**Aufgabenskript** (Frame „Aufgabenskript“): Einleitung zum Vorlesen, 5 Aufgaben, was je Aufgabe notiert wird, Abschlussfragen. Dauer etwa 15 Minuten, mindestens eine Testperson, nicht aus dem Projektteam.

**Befunde-Vorlage** (Frame „Befunde-Vorlage“): Zeilen U1–U3, Schwere 1 kosmetisch · 2 gering · 3 schwer · 4 blockierend.

## Aufgaben

Die Pfade sind die aus G1 für die Kernfunktion: Happy Path, Alternativpfad, Fehlerpfad und Wiederherstellungspfad.

| Nr. | Aufgabe (Auftrag an die Testperson) | Start → Erfolg | Pfad (G1) |
|---|---|---|---|
| 1 | Teil anlegen: „Sie haben ein neues Leinenhemd gekauft. Nehmen Sie es in Ihren digitalen Kleiderschrank auf.“ | W1 → W6 „Gespeichert“, erwarteter Weg W1 → W2 → W3 → W4 → W5 → W6 | Happy Path |
| 2 | Teil ansehen: „Schauen Sie sich das neue Hemd genauer an und gehen Sie danach zurück zum Kleiderschrank.“ | W6 → W7 und zurück zu W6 | Happy Path (Fortsetzung: Anzeigen nach dem Anlegen) |
| 3 | Foto wiederholen: „Das Foto ist unscharf geworden. Nehmen Sie es neu auf.“ | W4 → „Neu aufnehmen“, zurück zu W3 | Alternativpfad |
| 4 | Ohne Kamera: „Sie haben der App den Kamerazugriff verweigert. Fügen Sie trotzdem ein Teil hinzu.“ | W8 → „Aus Fotos wählen“ oder „Einstellungen öffnen“, weiter zu W4/W3 | Fehlerpfad und Wiederherstellungspfad |
| 5 | Vorschlag verstehen: „Finden Sie heraus, warum die App Ihnen heute dieses Outfit vorschlägt.“ | W1, nicht verdrahtet: beobachten, ob „Warum dieses Outfit?“ oder die Grund-Chips gefunden werden | kein Pfad der Kernfunktion; prüft die Erklärung des Vorschlags auf Heute |

**Je Aufgabe notieren:**
- Erfolg (ja / mit Hilfe / nein)
- Zeit in Sekunden
- Fehlklicks
- Zitate beim lauten Denken
- „Wie leicht war das?“ von 1 (sehr schwer) bis 7 (sehr leicht)

## Befunde und abgeleitete Änderungen

**Noch offen:** Der Test mit mindestens einer Person steht aus (@Phxn-tom, bis 04.01.2027). Die Tabelle wird danach ausgefüllt. Jede Änderung wird in Figma („Vestire v2“) und, falls nötig, im Code umgesetzt und hier verlinkt. Die Befunde dienen auch als Usability-Befunde für V2.

| Nr. | Problem | Beobachtet (Aufgabe, Person, Zitat) | Schwere (1–4) | Änderung | Umgesetzt in |
|---|---|---|---|---|---|
| U1 | | | | | |
| U2 | | | | | |
| U3 | | | | | |
