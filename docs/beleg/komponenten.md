# Komponenten und ihre Zustände (G3, P9)

Stand: 18.12.2026. Die Namen sind die Typnamen im Code; die Spalte „Figma“ nennt das Komponenten-Set auf der Seite **Components v2** der Figma-Datei (`z1eEpZCqt8s9ExWdb9g64T`).

Alle Komponenten in allen Zuständen zeigt die Seite **Profil → Komponenten** (`Vestire/Features/Profil/KomponentenView.swift`). Sie steht in `#if DEBUG` und ist in Release-Builds nicht enthalten. Jede Komponente hat außerdem eine `#Preview` in Hell und Dunkel in ihrer Datei.

Screenshots: `docs/screenshots/beleg/komponenten/zustaende-{hell,dunkel}.jpg` und `weitere-{hell,dunkel}.jpg`.

Dateien ohne Pfad liegen in `Packages/DesignSystem/Sources/DesignSystem/Components/`.

## Komponenten mit Standard, Laden, Fehler und Deaktiviert

| Komponente | Figma | Standard | Laden | Fehler | Deaktiviert | Datei | Verwendet in |
|---|---|---|---|---|---|---|---|
| `VButton` | `Vestire/Button` | Primary, Secondary, Tertiary | `isLoading`: Ladeanzeige neben dem Text, keine Taps, VoiceOver „Wird geladen“ | – (siehe unten) | `.disabled`: Fläche `surface/track`, Text `text/secondary` | `VButton.swift` | fast alle Seiten; Laden: „Wird verbunden …“ in Dein Alltag und Kalender, „Teil speichern“ in Angaben |
| `VFormInput` | `Vestire/FormInput` | Rahmen `border/control`, im Fokus `action/primary` | `isLoading`: Ladeanzeige im Feld, Tippen bleibt möglich | Symbol ⓘ und Meldung unter dem Feld | `.disabled`: Fläche `surface/track` | `VFormInput.swift` | Angaben und Teil bearbeiten (Name, Marke, Größe); Laden: solange das Foto erkannt wird; Deaktiviert: während des Speicherns |
| `VListRow` | `Vestire/ListRow` | Text, Wert, Pfeil; ein langer Wert nutzt den freien Platz oder bricht um | `isLoading`: Ladeanzeige hinter dem Wert | `hasError`: Symbol ⓘ vor dem Wert, der das Problem nennt | `.disabled`: `text/secondary`, kein Pfeil | `VListRow.swift` | Profil, Datenschutz, Angaben, Farbprofil, Erscheinungsbild, Analyse, Kamera nicht erlaubt; Laden: Kategorie, Hauptfarbe und Saison während der Erkennung, Wetter im Profil; Fehler: „Nicht erlaubt“ bei Wetter und Kalender |
| `ClothingTile` | `Vestire/ClothingCard` | Foto oder Farbfläche mit Symbol | leere Fläche, nach 0,3 s Ladeanzeige | „Foto fehlt“ auf der Farbfläche, wenn die Fotodatei nicht lesbar ist | `.disabled`: Bild blasser, `text/secondary` (nur in der Komponentenseite) | `Vestire/Features/Kleiderschrank/ClothingTile.swift` | Kleiderschrank |
| `WeatherCard` | `Vestire/WeatherCard` | Temperatur, Hinweis, Ort, Termine | „Wetter folgt“ | „Wetter nicht verfügbar“ mit Grund und „Erneut versuchen“ | „Wetter aus“ | `Vestire/Features/Heute/WeatherCard.swift` | Heute |

`WeatherCard` hat zusätzlich den Zustand **Veraltet** („Stand: HH:MM Uhr“ und „veraltet“, siehe `datenaktualisierung.md`).

## In Figma (Components v2)

Die fünf Sets oben haben in Figma dieselben Zustände wie im Code (vom Team am 18.12.2026 ergänzt):

- `Vestire/Button`: neu „Laden“.
- `Vestire/FormInput`: neu „Laden“ und „Deaktiviert“.
- `Vestire/ListRow`: neues Set mit Standard, Laden, Fehler und Deaktiviert.
- `Vestire/ClothingCard`: neu „Laden“, „Fehler“ und „Deaktiviert“.
- `Vestire/WeatherCard`: neu „Laden“, „Fehler“, „Deaktiviert“ und „Veraltet“.

Dafür kamen die Variablen `surface/track` und `border/control` dazu; sie heißen wie die Farbrollen im Code (`VColor`).

`VButton` hat bewusst keinen eigenen Fehlerzustand: Ein Button meldet nicht selbst, was schiefging. Die Meldung steht daneben, als Alert („Speichern fehlgeschlagen“) oder als `VHintCard`.

## Weitere Komponenten

| Komponente | Zustände | Datei | Verwendet in |
|---|---|---|---|
| `VIconButton` | Standard, hervorgehoben, gedrückt, Deaktiviert | `VIconButton.swift` | Kleiderschrank |
| `VIconMenu` | Standard | `VIconButton.swift` | Heute, Kleiderschrank |
| `VTextButton` | Standard, Deaktiviert | `VTextButton.swift` | Archiv, Angaben, Wetterkarte, Selfie |
| `CategoryChip` | Standard, Ausgewählt | `CategoryChip.swift` | Kleiderschrank, Angaben, Erscheinungsbild |
| `FilterChip` | Standard, Ausgewählt | `FilterChip.swift` | Kleiderschrank |
| `ReasonChip` | Standard, Ausgewählt | `ReasonChip.swift` | derzeit nur in der Komponentenseite |
| `ReasonChipGroup` | Standard, Ausgewählt (mit Erklärung) | `ReasonChipGroup.swift` | Outfit-Karte auf Heute |
| `VSegmentedControl` | zwei Optionen, eine ausgewählt | `VSegmentedControl.swift` | Farbprofil |
| `VChoiceList` | Standard, Ausgewählt | `VChoiceList.swift` | Fragebogen, „Passt das zu dir?“ |
| `VChecklistRow` | Erledigt, Als Nächstes, Offen | `VChecklistRow.swift` | Heute beim Erststart |
| `VPageHeader` | Wortmarke, Titel | `VPageHeader.swift` | Heute, Kleiderschrank, Entdecken, Profil |
| `VCard` | Standard, mit Rand | `VCard.swift` | Heute, Entdecken, Farbkombination, Statistik, Angezogen |
| `VListGroup` | Standard, mit Rand | `VListRow.swift` | alle Seiten mit `VListRow` |
| `VHintCard` | Standard | `VHint.swift` | Datenschutz, Kalender, Kamera nicht erlaubt, Selfie, Analyse, Andere Outfits, „Daten nicht lesbar“ |
| `VPrivacyLine` | Standard | `VHint.swift` | Dein Alltag, Deine Farben, Selfie, Datenschutz |
| `VPill` | Standard | `VHint.swift` | Willkommen, Dein Alltag, Farbprofil, Wetterkarte, Entdecken, Farbkombination, Kachel ohne Fotodatei |
| `VToast` | Standard, mit Rückgängig | `VToast.swift` | Gespeichert, Archivieren, Datenschutz |
| `VDialog` | offen | `VDialog.swift` | Archivieren, Löschen im Archiv, Datenschutz, „Daten nicht lesbar“, Teil hinzufügen mit offenen Fotos |
| `VEmptyState` | mit und ohne Aktion | `VEmptyState.swift` | Heute, Archiv, Farbprofil, Andere Outfits, „Daten nicht lesbar“ |
| `VActionBar` | untereinander, nebeneinander | `VActionBar.swift` | alle Seiten mit fester Aktionsleiste |
| `OutfitCard` | Standard; ohne Outfit zeigt Heute `VEmptyState` oder `StarterView` | `Vestire/Features/Heute/OutfitCard.swift` | Heute |

## Tests

- `KomponentenUITests.testStatesAreSpokenAndBlockTaps`: Laden und Deaktiviert nehmen keine Taps an, VoiceOver bekommt „Wird geladen“, Fehler und Standard haben den richtigen Wert.
- `ContrastTests`: die Farbpaare der Zustände, auch `text/secondary` auf `surface/track` (Deaktiviert).
