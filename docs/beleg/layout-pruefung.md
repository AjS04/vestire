# Layout-Prüfung (#115)

Stand: 20.12.2026. Anlass ist eine Rückmeldung aus dem Gerätetest ([geraetetest.md](geraetetest.md)): Seitentitel wie „Profil“ und „Kleiderschrank“ stehen zusätzlich zentriert oben, und einige Abschnitte sind nicht sauber ausgerichtet.

**Vorgehen:**
- `LayoutScreenshotUITests` fotografiert jeden Tab und die Hauptseiten samt der Sheets (Hell, Standardschrift, Beispieldaten mit Farbprofil) und speichert dazu die Rahmen aller Texte, Tasten und Bilder.
- Ausgewertet wurde die linke Kante jedes Elements in Punkten, vor und nach den Änderungen.
- Der Test läuft nur auf Wunsch (`TEST_RUNNER_VESTIRE_LAYOUT_SHOTS=1`), nicht in CI.
- Vorher-/Nachher-Bilder liegen in [`docs/screenshots/beleg/polish/`](../screenshots/beleg/polish/).

**Maßstab:**
- Seitenrand `VSpacing.page` = 24 pt; Inhalt in Karten und Gruppen beginnt bei 24 + 16 = 40 pt (`VCard`, `VListRow`).
- Abstände kommen aus `VSpacing` (4, 8, 12, 16, 24, 32).
- Abstände von 2 pt zwischen Titel und Unterzeile sind Typografie und bleiben.

## (a) Titel nur einmal (D3)

Auf den Tab-Seiten zeigt iOS **keinen** Titel in der Navigationsleiste. Die Leiste ist dort ausgeblendet (`vHidesNavigationBar`). Der zentrierte Text kam aus der Kopfzeile selbst: „vestire“ links, der Seitenname als Kontextzeile in der Mitte, wie in D3 und Figma. Auf Kleiderschrank stand derselbe Name direkt darunter noch einmal als großer Titel.

**Entscheidung (20.12.2026, Auftraggeber):** Kleiderschrank, Entdecken und Profil zeigen oben nur noch „vestire“ (und „…“). Der Seitenname steht einmal, als großer Titel. Heute behält das Datum in der Mitte. Das weicht von D3 ab und ist in `abweichungen.md` eingetragen (#118); in Figma nachgezogen am 25.12.2026.

Detailseiten behalten den kleinen grauen Titel in der Navigationsleiste (`vBarTitle`); das ist der Standard von iOS und Figma.

## (b) Ausrichtung und Abstände

| Seite | Element | Vorher | Soll | Abweichung | Behoben durch |
|---|---|---|---|---|---|
| Kleiderschrank, Entdecken, Profil | Seitenname in der Kopfzeile | zentriert, zusätzlich zum großen Titel | einmal, links | doppelt | Kontextzeile entfernt (`VPageHeader` ohne `subtitle`) |
| Profil → Wetter | Gruppen „Wetter berücksichtigen“, „Ort“ | x = 16 | 24 | −8 pt | Systemformular bekommt `contentMargins(.horizontal, VSpacing.page)` |
| Profil → Wetter | Text in den Gruppen | x = 32 | 40 | −8 pt | dasselbe |
| Heute | Wetterkarte: Symbol | x = 39 | 40 (wie Outfitkarte) | −1 pt | Innenabstand 14 → `VSpacing.m` |
| Heute | Wetterkarte: Text | x = 78 | 80 (wie Hinweis in der Outfitkarte) | −2 pt | dasselbe |
| Farbprofil | Erklärungskarte unter den Farben | x = 38 | 40 | −2 pt | Innenabstand 14 → `VSpacing.m` |
| Kleiderschrank leer | Karte „So wird dein Foto richtig gut“ | Innenabstand 14 | 16 | −2 pt | `VSpacing.m`; Abstände 14/10 im Stapel → `VSpacing.m`/`VSpacing.sm` |
| Warum dieses Outfit? (Sheet) | Seitenrand | x = 20 | 24 | −4 pt | `VSpacing.page`; Zeilenabstand 14 → `VSpacing.sm` |
| Outfit teilen (Sheet) | Seitenrand | x = 20 | 24 | −4 pt | `VSpacing.page` |
| Teil hinzufügen (Sheet) | Seitenrand | 20 pt vom Sheet-Rand | 24 | −4 pt | `VSpacing.page`; Abstand 14 → `VSpacing.m` |
| Einwilligung (Sheet, Onboarding) | Seitenrand, Abstand 20 | 20 | 24 | −4 pt | `VSpacing.page`, `VSpacing.l` |
| Analyse (Onboarding) | Abstand zwischen den Schritten | 20 | 24 | nicht auf der Skala | `VSpacing.l` |

**Nach den Änderungen** beginnen auf allen fotografierten Seiten Überschriften, Karten, Gruppen und Abschnittstitel bei x = 24. Inhalt in Karten und Gruppen beginnt bei x = 40. Teil hinzufügen schwebt als Sheet 7 pt vom Bildschirmrand; sein Inhalt steht 24 pt vom Sheet-Rand.

## Geprüft und bewusst nicht geändert

| Seite | Befund | Grund |
|---|---|---|
| Andere Outfits | Das ausgewählte Outfit hat einen Rahmen mit 12 pt Innenabstand (Text bei x = 36), die anderen stehen ohne Karte bei x = 24 | So in Figma (Spezifikation 6.5): der Rahmen zeigt die Auswahl |
| Entdecken | Karte „Deine Farbrichtung“ mit 24 pt Innenabstand (Text bei x = 48) statt 16 | So in Figma (Palette-Karte, Spezifikation „padding 24“) |
| Erscheinungsbild | Vorschaukarten Hell/Dunkel mit 12 pt Innenabstand | Verkleinerte Vorschau der App, keine Inhaltskarte |
| Kleidungsdetail | Farbnamen unter den Farbfeldern zentriert (x = 32,7) | Zentriert unter dem jeweiligen Feld |
| Datenschutz | Schild-Symbol bei x = 42,7 | Innenrand des SF Symbols; die Karte selbst beginnt bei 24, ihr Inhalt bei 40 |
| Heute | Grund-Chips bei x = 41 | 1 pt Rahmenlinie des Chips |
