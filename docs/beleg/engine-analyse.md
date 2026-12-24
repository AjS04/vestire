# Analyse der Outfit-Vorschläge (#117)

Stand: 20.12.2026, `OutfitEngine` wie in `v1.0.0-rc2`. Anlass ist die Rückmeldung aus dem Gerätetest ([geraetetest.md](geraetetest.md)), die Vorschläge überzeugten nicht ganz. Bei der Analyse wurde die Bewertung nicht geändert. **Seit dem 22.12.2026 sind V1 bis V5 und zusätzlich V6 umgesetzt**, siehe „Umsetzung“; ausgeliefert werden sie mit `v1.0.0-rc5` (rc4 wurde übersprungen). Die Abschnitte „Aufbau“ bis „Rohdaten“ beschreiben den Stand davor.

## Umsetzung (H-01, #129)

Entschieden am 22.12.2026, auf Grundlage der Vorschläge unten.

| Regel | Umgesetzt als |
|---|---|
| V1 Jahreszeit als Vorliebe | +1 je Teil der aktuellen Jahreszeit. Unter 12 °C nur Teile für Herbst oder Winter, über 20 °C nur Teile für Frühling oder Sommer. Ohne Wetter bleibt der Filter nach Jahreszeit. Bleibt nichts übrig, zählen alle Teile |
| V2 Denim ist neutral | Nur in der Farbregel: Hosen der Farbfamilie Blau mit Helligkeit unter 35 % und Sättigung unter 45 % (HSL). In der Palette bleiben sie Blau |
| V3 Schuhe zum Wetter | +2 für Schuhe, die für Herbst oder Winter, aber nicht für Sommer markiert sind, wenn es regnet oder unter 12 °C ist. Für später am Tag angesagter Regen zählt mit, wie bei der Jacke; sonst würde das Outfit wechseln, sobald der Regen anfängt |
| V4 Ganzes Outfit nicht wiederholen | −4, wenn genau diese Kombination in den letzten 7 Tagen getragen wurde, zusätzlich zu −3 je Teil der letzten 3 Tage |
| V5 Palettenpunkte gedeckelt | Höchstens 2 Teile geben Punkte: +4, mit „unsicher“ +2 |
| V6 Fast gleich gute Outfits wechseln sich ab | Alle Outfits bis 2 Punkte unter dem besten gelten als gleich gut; ihre Reihenfolge bestimmt der Hash des Tages. Die übrigen folgen nach Punkten |

### Vorher und nachher

Gleicher Test, gleiche Teile, 14 Tage ab 8 Uhr. Vorher = Bewertung aus rc2, nachher **fett**.

| Wetterlage | Profil | Verschiedene Outfits | Häufigstes Outfit | Tage mit Teil vom Vortag (von 13) | Wiederholte Teile | Nie „Anziehen“: verschiedene Outfits | 2 Akzentfarben | Nie vorgeschlagen (Teile) |
|---|---|---|---|---|---|---|---|---|
| Kalt + Regen (6 °C), Winter | ohne | 2 → **9** | 8× → **3×** | 13 → **13** | 40 → **26** | 2 → **2** | 0 → **3** | 7 → **4** |
| Kalt + Regen (6 °C), Winter | Klarer Winter | 2 → **6** | 10× → **4×** | 13 → **13** | 45 → **28** | 1 → **2** | 0 → **3** | 7 → **4** |
| Mild + trocken (15 °C), Frühling | ohne | 4 → **11** | 5× → **2×** | 13 → **9** | 15 → **10** | 5 → **8** | 0 → **0** | 5 → **3** |
| Mild + trocken (15 °C), Frühling | Klarer Winter | 4 → **12** | 4× → **2×** | 13 → **7** | 16 → **8** | 1 → **8** | 0 → **0** | 5 → **3** |
| Warm (25 °C), Sommer | ohne | 2 → **7** | 10× → **4×** | 13 → **13** | 19 → **17** | 2 → **5** | 0 → **1** | 8 → **5** |
| Warm (25 °C), Sommer | Klarer Winter | 3 → **7** | 7× → **4×** | 13 → **13** | 22 → **17** | 1 → **4** | 3 → **1** | 7 → **5** |

„Vorher“ weicht an wenigen Stellen um 1 von der Übersicht unten ab: Damals lief der Test um 0 Uhr, und die Tageszahl wechselte da noch nicht (siehe „Behobener Fehler“).

### Ziele

| Ziel | Ergebnis |
|---|---|
| Täglich „Anziehen“: mindestens 6 verschiedene Outfits in 14 Tagen | erreicht, 6 bis 12 |
| Täglich „Anziehen“: keines öfter als 4-mal | erreicht, 2- bis 4-mal |
| Mit Profil, nie „Anziehen“: Winter mindestens 2 | erreicht, 2 |
| Mit Profil, nie „Anziehen“: Frühling mindestens 5 | erreicht, 8 |
| Mit Profil, nie „Anziehen“: Sommer mindestens 5 | **verfehlt, 4** |

Zum Sommer mit Profil: Dort liegen genau 5 Outfits höchstens 2 Punkte unter dem besten. 5 in 14 Tagen klappt also nur, wenn der Hash jedes davon mindestens einmal nach vorn bringt. In 42 verschobenen 14-Tage-Fenstern sind es immer 4 oder 5. Die Gewichte wurden deshalb nicht nachgestellt.

### Was sich sonst zeigt

- **2 Punkte entscheiden allein nicht mehr.** Durch V6 sind eine Palettenfarbe mehr oder eine Akzentfarbe weniger nur noch ein Gleichstand. 3 oder mehr Akzentfarben kommen in den Läufen nicht vor. Mit einem Schrank ohne ruhige Kombination wären sie möglich.
- **Das Wetter wirkt stärker als vorher, deshalb bleibt das Outfit des Tages stehen.** Überschreitet die Temperatur am Tag 12 °C oder 20 °C, würden die neuen Regeln oft das ganze Outfit wechseln. Gemessen an je 28 Tagen ohne Tragen, mit Profil (Wechsel außer der Jacke, vorher → nur mit V1–V6): Frühling 9 → 15 °C 0 → 28 Tage, Herbst 10 → 16 °C 0 → 28, Winter 9 → 13 °C 0 → 25, Sommer 18 → 25 °C 0 → 6. Ohne Profil waren es schon vorher im Frühling 23 und im Herbst 22 Tage. Heute merkt sich deshalb den ersten Vorschlag des Tages, sobald die Wetterabfrage beendet ist; danach kommt nur die Jacke dazu oder fällt weg (`OutfitEngine.suggestion(keeping:)`, `TodayStore.firstSuggestion`). Damit sind es in allen Fällen **0 Tage** (`KeptOutfitTests`). Die Tabelle oben ändert sich dadurch nicht, weil das Wetter dort den ganzen Tag gleich bleibt.
- **Behobener Fehler:** Der Tages-Hash wechselte um 1 Uhr (Sommerzeit: 2 Uhr) statt um Mitternacht, weil Foundation die Tage in GMT zählt. Jetzt gilt der Kalendertag des iPhones.

## Aufbau

- **Werkzeug:** `EngineAnalysisTests` in VestireCore (Swift Testing).
  - Es ruft `OutfitEngine.suggestions` genau so auf wie die App (`OutfitRequest.today`).
  - Mit `ENGINE_ANALYSIS_OUT=<Datei> swift test --package-path Packages/VestireCore --filter EngineAnalysis` schreibt es die Tabellen unten.
  - Im normalen Testlauf prüft es nur, dass jeder Tag ein Outfit bekommt und dass der Lauf reproduzierbar ist.
- **Kleiderschrank:** die 12 Beispielteile (`ClothingItem.makeSamples`), wie in den UI-Tests. Sie haben feste IDs, weil die Engine Gleichstände pro Tag über einen Hash der IDs entscheidet; mit anderen IDs ändert sich bei Gleichstand die Reihenfolge, nicht die Punkte.
- **14 Tage in Folge, 3 Wetterlagen.** Die Jahreszeit kommt in der App aus dem Datum, deshalb hat jede Wetterlage einen passenden Starttag:
  - Kalt + Regen: 6 °C, Regen, Winter ab 21.12.2026.
  - Mild + trocken: 15 °C, Frühling ab 05.04.2027.
  - Warm: 25 °C, trocken, Sommer ab 05.07.2027.
- **Mit und ohne Farbprofil.** Das Profil ist „Klarer Winter“ wie in den UI-Tests, Gewicht +2 je Teil.
- **„Anziehen“:** Jeden Tag wird die Top-Empfehlung angezogen. Wie in der App zählen Teile der letzten 3 Tage als kürzlich getragen (−3 Punkte je Teil). Zum Vergleich steht für jeden Tag die Top-Empfehlung ohne vorheriges Anziehen.
- **Farbregeln der Engine:**
  - Höchstens 1 nicht-neutrale Farbfamilie: +2.
  - Genau 2: 0.
  - 3 oder mehr: −2. Das zählt hier als „beißt sich“.
  - Neutral sind Schwarz, Weiß, Grau, Beige und Braun.
- **In der App ändert „Anziehen“ den Vorschlag des laufenden Tages nie.** Die Einträge von heute werden bewusst nicht gezählt. Gemessen wird deshalb, wie oft die Top-Empfehlung **von einem Tag zum nächsten** wechselt, einmal mit täglichem „Anziehen“ und einmal ohne.

## Ergebnisse

1. **Wiederholung im Winter (stärkster Befund).**
   - Bei Kälte und Regen gibt es im Winter genau **eine** Grundkombination: Marine Strickpullover und Dunkle Jeans sind das einzige Oberteil und die einzige Hose mit „Winter“.
   - An 14 von 14 Tagen werden Pullover, Jeans und Wollmantel vorgeschlagen; nur die Schuhe wechseln. Es gibt also 2 verschiedene Outfits, eines davon bis zu 10-mal.
   - Der Abzug für kürzlich Getragenes ändert nichts, weil jede Möglichkeit ihn bekommt; die Punkte fallen nur von +2 auf −10.
   - Die Regenjacke kommt nie: Sie ist nur für Frühling und Herbst markiert, und die Jahreszeit ist ein harter Filter.
2. **Schuhe ohne Wetter.** Mit Profil schlägt die Engine bei 6 °C und Regen an 10 von 14 Tagen die Weißen Sneaker vor, weil Weiß zur Palette „Klarer Winter“ gehört und die braunen Lederstiefel nicht. Ob ein Schuh zu Regen passt, weiß die Engine nicht.
3. **Teile, die nie vorkommen:**
   - Seidenschal (Accessoires schlägt die Engine nie vor, so geplant).
   - Regenjacke (siehe 1).
   - Im Sommer ohne Profil das Salbeigrüne T-Shirt, obwohl es ein Sommerteil ist. Mit Dunkle Jeans (Blau) hat es 2 nicht-neutrale Farben und bekommt 0 statt +2. Es verliert deshalb gegen jede andere Möglichkeit, auch nach dem Abzug fürs Tragen.
4. **Dieselben Schuhe jeden Tag.** Im Frühling und Sommer sind die Weißen Sneaker das einzige passende Paar und an 14 von 14 Tagen dabei. Das liegt am Beispielschrank, nicht an der Bewertung; die Punkte sinken dadurch aber jeden Tag um 3.
5. **Farben:**
   - In keinem Lauf beißen sich die Farben (0 Outfits mit 3 oder mehr Akzentfarben).
   - 2 Akzentfarben gibt es nur im Sommer mit Profil (3 Tage, T-Shirt grün + Jeans blau).
   - Mit Profil hat jede Empfehlung mindestens eine Palettenfarbe. Das Terracotta-Kleid (Orange, nicht in „Klarer Winter“) kommt trotzdem, weil Kleid und Weiße Sneaker nur eine Akzentfarbe haben (+2) und die Sneaker zur Palette gehören (+2).
6. **Wechsel der Top-Empfehlung:**
   - Ohne Profil wechselt sie fast täglich, auch ohne „Anziehen“ (12 von 13 im Frühling). Das kommt vom Gleichstand-Hash pro Tag, also vom Zufall, nicht vom Tragen.
   - Mit Profil ist ohne „Anziehen“ **jeden Tag dasselbe Outfit** oben (0 von 13 Wechseln in allen drei Lagen), weil die Palettenpunkte (+2 je Teil) einen klaren Sieger machen. Abwechslung entsteht dann nur durch das Antippen von „Anziehen“ (7 bis 13 Wechsel).
   - Wer die App nur ansieht und nichts markiert, bekommt also mit Profil jeden Tag dasselbe.

## Vorschläge für die Bewertung (Stand 20.12.2026)

Jeder Vorschlag wäre eine Änderung der Bewertung und braucht eine Entscheidung. Die erwartete Wirkung bezieht sich auf die Läufe oben und lässt sich mit demselben Test nachmessen.

| Nr. | Vorschlag | Erwartete Wirkung |
|---|---|---|
| V1 | **Jahreszeit als Vorliebe statt Filter.** +2 für Teile der aktuellen Jahreszeit, Teile anderer Jahreszeiten bleiben möglich, wenn die Temperatur passt (z. B. kein Leinenhemd unter 10 °C). | Winter/Regen: statt 1 Grundkombination mehrere (z. B. Camel Chino, Regenjacke bei Regen); „Verschiedene Outfits“ steigt von 2 auf etwa 5–6. Größter Hebel gegen die Wiederholung. |
| V2 | **Dunkle Jeans als neutral zählen.** Eine Hose der Farbfamilie Blau mit geringer Helligkeit (Denim) zählt in der Farbregel wie Schwarz oder Grau. | Sommer ohne Profil: das Salbeigrüne T-Shirt mit Jeans bekommt +2 statt 0 und kommt in die Abwechslung; „Nie vorgeschlagen“ wird kürzer. Die 3 Tage mit 2 Akzentfarben im Sommer verschwinden. |
| V3 | **Schuhe passend zum Wetter.** Bei Regen oder unter 12 °C +2 für Schuhe, die für Herbst oder Winter markiert sind (ohne neues Feld, nur aus den Jahreszeiten). | Winter/Regen mit Profil: Lederstiefel statt Weiße Sneaker an den meisten Tagen; die Empfehlung wirkt bei Regen glaubwürdiger. |
| V4 | **Ganzes Outfit nicht wiederholen.** −4, wenn genau diese Kombination in den letzten 7 Tagen getragen wurde, zusätzlich zum Abzug je Teil. | „Häufigstes Outfit“ sinkt überall dort, wo es Alternativen gibt (Frühling, Sommer), z. B. von 10× auf höchstens 4–5× im Sommer. Im Winter hilft es erst zusammen mit V1. |
| V5 | **Palettenpunkte deckeln.** Statt +2 je Teil höchstens +4 pro Outfit, oder +2, wenn mindestens die Hälfte der Teile in der Palette liegt. | Mit Profil, ohne „Anziehen“: Der Gleichstand-Hash wirkt wieder, die Top-Empfehlung wechselt von Tag zu Tag (heute 0 von 13). Das Profil bleibt sichtbar, dominiert aber nicht mehr. |

Nicht vorgeschlagen: Accessoires in Outfits aufnehmen. Der Seidenschal fehlt bewusst, weil die Engine keine Regel kennt, wann ein Accessoire passt.

**Grenze dieser Analyse:** 12 Beispielteile sind wenig, und im Winter gibt es darunter nur ein Oberteil. Ein Teil der Wiederholung kommt vom Beispielschrank. V1 bis V5 helfen aber auch bei größeren Schränken, weil sie Regeln betreffen und keine einzelnen Teile.

## Rohdaten

Ausgabe von `EngineAnalysisTests` (20.12.2026). „Kandidaten“ ist die Zahl der Outfits, die die Engine an diesem Tag bewertet: für jede Grundkombination nur der beste Mantel und das beste Paar Schuhe.

## Übersicht

| Szenario | Profil | Verschiedene Outfits (von 14) | Häufigstes Outfit | Tage mit Teil vom Vortag (von 13) | Wiederholte Teile insgesamt | Wechsel der Top-Empfehlung mit „Anziehen“ / ohne (von 13) | ≥ 3 Akzentfarben | 2 Akzentfarben | Ohne Palettenfarbe | Nie vorgeschlagen |
|---|---|---|---|---|---|---|---|---|---|---|
| Kalt + Regen (6 °C), Winter ab 21.12.2026 | ohne | 2 | 7× | 13 | 40 | 12 / 12 | 0 | 0 | – | Weißes Leinenhemd, Salbeigrünes T-Shirt, Camel Chino, Plisseerock, Terracotta-Kleid, Regenjacke, Seidenschal |
| Kalt + Regen (6 °C), Winter ab 21.12.2026 | Klarer Winter | 2 | 10× | 13 | 45 | 7 / 0 | 0 | 0 | 0 | Weißes Leinenhemd, Salbeigrünes T-Shirt, Camel Chino, Plisseerock, Terracotta-Kleid, Regenjacke, Seidenschal |
| Mild + trocken (15 °C), Frühling ab 05.04.2027 | ohne | 4 | 6× | 13 | 15 | 12 / 12 | 0 | 0 | – | Marine Strickpullover, Wollmantel, Regenjacke, Lederstiefel, Seidenschal |
| Mild + trocken (15 °C), Frühling ab 05.04.2027 | Klarer Winter | 4 | 4× | 13 | 16 | 13 / 0 | 0 | 0 | 0 | Marine Strickpullover, Wollmantel, Regenjacke, Lederstiefel, Seidenschal |
| Warm (25 °C), Sommer ab 05.07.2027 | ohne | 2 | 10× | 13 | 19 | 7 / 7 | 0 | 0 | – | Marine Strickpullover, Salbeigrünes T-Shirt, Camel Chino, Plisseerock, Wollmantel, Regenjacke, Lederstiefel, Seidenschal |
| Warm (25 °C), Sommer ab 05.07.2027 | Klarer Winter | 3 | 7× | 13 | 22 | 10 / 0 | 0 | 3 | 0 | Marine Strickpullover, Camel Chino, Plisseerock, Wollmantel, Regenjacke, Lederstiefel, Seidenschal |

## Kalt + Regen (6 °C), Winter ab 21.12.2026 · Profil: ohne

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 21.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | 2 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Di. 22.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -7 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Mi. 23.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Do. 24.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Fr. 25.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Sa. 26.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| So. 27.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Mo. 28.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Di. 29.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Mi. 30.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Do. 31.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Fr. 01.01. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Sa. 02.01. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| So. 03.01. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -10 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |

## Kalt + Regen (6 °C), Winter ab 21.12.2026 · Profil: Klarer Winter

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 21.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | 8 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Di. 22.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -3 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Mi. 23.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -4 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Do. 24.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -4 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Fr. 25.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -4 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Sa. 26.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -3 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| So. 27.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -4 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Mo. 28.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -4 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Di. 29.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -4 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Mi. 30.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -3 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Do. 31.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -4 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Fr. 01.01. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -4 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| Sa. 02.01. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -4 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |
| So. 03.01. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -3 | 1 | 1 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker |

## Mild + trocken (15 °C), Frühling ab 05.04.2027 · Profil: ohne

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 05.04. | Terracotta-Kleid, Weiße Sneaker | 2 | 0 | 7 | Terracotta-Kleid, Weiße Sneaker |
| Di. 06.04. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | -1 | 1 | 7 | Weißes Leinenhemd, Plisseerock, Weiße Sneaker |
| Mi. 07.04. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | -1 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Do. 08.04. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 7 | Weißes Leinenhemd, Plisseerock, Weiße Sneaker |
| Fr. 09.04. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 7 | Weißes Leinenhemd, Camel Chino, Weiße Sneaker |
| Sa. 10.04. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 7 | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker |
| So. 11.04. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | -1 | 1 | 7 | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker |
| Mo. 12.04. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Di. 13.04. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | -4 | 1 | 7 | Weißes Leinenhemd, Plisseerock, Weiße Sneaker |
| Mi. 14.04. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 7 | Terracotta-Kleid, Weiße Sneaker |
| Do. 15.04. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | -1 | 1 | 7 | Weißes Leinenhemd, Plisseerock, Weiße Sneaker |
| Fr. 16.04. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 7 | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker |
| Sa. 17.04. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 7 | Terracotta-Kleid, Weiße Sneaker |
| So. 18.04. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | -4 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |

## Mild + trocken (15 °C), Frühling ab 05.04.2027 · Profil: Klarer Winter

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 05.04. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | 8 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Di. 06.04. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | 3 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mi. 07.04. | Terracotta-Kleid, Weiße Sneaker | 1 | 0 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Do. 08.04. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | 0 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Fr. 09.04. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | 2 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Sa. 10.04. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | 3 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| So. 11.04. | Terracotta-Kleid, Weiße Sneaker | 1 | 0 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mo. 12.04. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | 0 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Di. 13.04. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | 2 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mi. 14.04. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | 3 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Do. 15.04. | Terracotta-Kleid, Weiße Sneaker | 1 | 0 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Fr. 16.04. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | 0 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Sa. 17.04. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | 2 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| So. 18.04. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | 3 | 1 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |

## Warm (25 °C), Sommer ab 05.07.2027 · Profil: ohne

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 05.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | 2 | 1 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Di. 06.07. | Terracotta-Kleid, Weiße Sneaker | -1 | 0 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mi. 07.07. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 3 | Terracotta-Kleid, Weiße Sneaker |
| Do. 08.07. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Fr. 09.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Sa. 10.07. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 3 | Terracotta-Kleid, Weiße Sneaker |
| So. 11.07. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 3 | Terracotta-Kleid, Weiße Sneaker |
| Mo. 12.07. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 3 | Terracotta-Kleid, Weiße Sneaker |
| Di. 13.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mi. 14.07. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 3 | Terracotta-Kleid, Weiße Sneaker |
| Do. 15.07. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 3 | Terracotta-Kleid, Weiße Sneaker |
| Fr. 16.07. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Sa. 17.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 3 | Terracotta-Kleid, Weiße Sneaker |
| So. 18.07. | Terracotta-Kleid, Weiße Sneaker | -4 | 0 | 3 | Terracotta-Kleid, Weiße Sneaker |

## Warm (25 °C), Sommer ab 05.07.2027 · Profil: Klarer Winter

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 05.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | 8 | 1 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Di. 06.07. | Terracotta-Kleid, Weiße Sneaker | 1 | 0 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mi. 07.07. | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker | 0 | 2 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Do. 08.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Fr. 09.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Sa. 10.07. | Terracotta-Kleid, Weiße Sneaker | 1 | 0 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| So. 11.07. | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker | 0 | 2 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mo. 12.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Di. 13.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mi. 14.07. | Terracotta-Kleid, Weiße Sneaker | 1 | 0 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Do. 15.07. | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker | 0 | 2 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Fr. 16.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Sa. 17.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 1 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| So. 18.07. | Terracotta-Kleid, Weiße Sneaker | 1 | 0 | 3 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |

## Rohdaten nach der Umsetzung

Ausgabe von `EngineAnalysisTests` am 22.12.2026.

### Kalt + Regen (6 °C), Winter ab 21.12.2026 · Profil: ohne

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 21.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | 8 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Di. 22.12. | Marine Strickpullover, Camel Chino, Regenjacke, Weiße Sneaker | 1 | 1 | 3 | Marine Strickpullover, Camel Chino, Wollmantel, Lederstiefel |
| Mi. 23.12. | Marine Strickpullover, Camel Chino, Wollmantel, Lederstiefel | -5 | 1 | 3 | Marine Strickpullover, Camel Chino, Wollmantel, Lederstiefel |
| Do. 24.12. | Marine Strickpullover, Plisseerock, Wollmantel, Lederstiefel | -4 | 2 | 3 | Marine Strickpullover, Camel Chino, Wollmantel, Lederstiefel |
| Fr. 25.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -3 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Sa. 26.12. | Marine Strickpullover, Dunkle Jeans, Regenjacke, Lederstiefel | -2 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| So. 27.12. | Marine Strickpullover, Camel Chino, Wollmantel, Weiße Sneaker | -4 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Mo. 28.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -8 | 1 | 3 | Marine Strickpullover, Camel Chino, Wollmantel, Lederstiefel |
| Di. 29.12. | Marine Strickpullover, Plisseerock, Wollmantel, Weiße Sneaker | -6 | 2 | 3 | Marine Strickpullover, Camel Chino, Wollmantel, Lederstiefel |
| Mi. 30.12. | Marine Strickpullover, Dunkle Jeans, Regenjacke, Weiße Sneaker | -4 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Do. 31.12. | Marine Strickpullover, Camel Chino, Wollmantel, Lederstiefel | -2 | 1 | 3 | Marine Strickpullover, Camel Chino, Wollmantel, Lederstiefel |
| Fr. 01.01. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -8 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Sa. 02.01. | Marine Strickpullover, Plisseerock, Wollmantel, Lederstiefel | -4 | 2 | 3 | Marine Strickpullover, Camel Chino, Wollmantel, Lederstiefel |
| So. 03.01. | Marine Strickpullover, Dunkle Jeans, Regenjacke, Lederstiefel | -2 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |

### Kalt + Regen (6 °C), Winter ab 21.12.2026 · Profil: Klarer Winter

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 21.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | 12 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Di. 22.12. | Marine Strickpullover, Camel Chino, Regenjacke, Weiße Sneaker | 5 | 1 | 3 | Marine Strickpullover, Camel Chino, Regenjacke, Lederstiefel |
| Mi. 23.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -2 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Do. 24.12. | Marine Strickpullover, Camel Chino, Regenjacke, Lederstiefel | -2 | 1 | 3 | Marine Strickpullover, Camel Chino, Regenjacke, Lederstiefel |
| Fr. 25.12. | Marine Strickpullover, Plisseerock, Regenjacke, Lederstiefel | -1 | 2 | 3 | Marine Strickpullover, Camel Chino, Regenjacke, Lederstiefel |
| Sa. 26.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -4 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| So. 27.12. | Marine Strickpullover, Camel Chino, Regenjacke, Weiße Sneaker | -5 | 1 | 3 | Marine Strickpullover, Camel Chino, Regenjacke, Lederstiefel |
| Mo. 28.12. | Marine Strickpullover, Plisseerock, Regenjacke, Weiße Sneaker | -6 | 2 | 3 | Marine Strickpullover, Camel Chino, Regenjacke, Lederstiefel |
| Di. 29.12. | Marine Strickpullover, Camel Chino, Regenjacke, Lederstiefel | -6 | 1 | 3 | Marine Strickpullover, Camel Chino, Regenjacke, Lederstiefel |
| Mi. 30.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | 2 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Do. 31.12. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Weiße Sneaker | -2 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Fr. 01.01. | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel | -4 | 1 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| Sa. 02.01. | Marine Strickpullover, Plisseerock, Regenjacke, Lederstiefel | 2 | 2 | 3 | Marine Strickpullover, Dunkle Jeans, Wollmantel, Lederstiefel |
| So. 03.01. | Marine Strickpullover, Camel Chino, Regenjacke, Lederstiefel | -3 | 1 | 3 | Marine Strickpullover, Camel Chino, Regenjacke, Lederstiefel |

### Mild + trocken (15 °C), Frühling ab 05.04.2027 · Profil: ohne

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 05.04. | Marine Strickpullover, Camel Chino, Weiße Sneaker | 4 | 1 | 10 | Marine Strickpullover, Camel Chino, Weiße Sneaker |
| Di. 06.04. | Weißes Leinenhemd, Dunkle Jeans, Lederstiefel | 4 | 0 | 10 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mi. 07.04. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | -1 | 1 | 10 | Weißes Leinenhemd, Plisseerock, Weiße Sneaker |
| Do. 08.04. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | -1 | 1 | 10 | Weißes Leinenhemd, Camel Chino, Weiße Sneaker |
| Fr. 09.04. | Terracotta-Kleid, Weiße Sneaker | 1 | 0 | 10 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Sa. 10.04. | Marine Strickpullover, Dunkle Jeans, Lederstiefel | 3 | 1 | 10 | Salbeigrünes T-Shirt, Plisseerock, Weiße Sneaker |
| So. 11.04. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 0 | 10 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mo. 12.04. | Weißes Leinenhemd, Camel Chino, Weiße Sneaker | -1 | 0 | 10 | Marine Strickpullover, Dunkle Jeans, Weiße Sneaker |
| Di. 13.04. | Terracotta-Kleid, Lederstiefel | 0 | 0 | 10 | Terracotta-Kleid, Weiße Sneaker |
| Mi. 14.04. | Weißes Leinenhemd, Plisseerock, Lederstiefel | -2 | 1 | 10 | Weißes Leinenhemd, Plisseerock, Weiße Sneaker |
| Do. 15.04. | Marine Strickpullover, Dunkle Jeans, Weiße Sneaker | 1 | 1 | 10 | Salbeigrünes T-Shirt, Plisseerock, Weiße Sneaker |
| Fr. 16.04. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | 2 | 1 | 10 | Terracotta-Kleid, Weiße Sneaker |
| Sa. 17.04. | Terracotta-Kleid, Weiße Sneaker | 1 | 0 | 10 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| So. 18.04. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | 2 | 1 | 10 | Terracotta-Kleid, Weiße Sneaker |

### Mild + trocken (15 °C), Frühling ab 05.04.2027 · Profil: Klarer Winter

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 05.04. | Marine Strickpullover, Camel Chino, Weiße Sneaker | 8 | 1 | 10 | Marine Strickpullover, Camel Chino, Weiße Sneaker |
| Di. 06.04. | Weißes Leinenhemd, Dunkle Jeans, Lederstiefel | 8 | 0 | 10 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mi. 07.04. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | 3 | 1 | 10 | Weißes Leinenhemd, Plisseerock, Weiße Sneaker |
| Do. 08.04. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | 3 | 1 | 10 | Weißes Leinenhemd, Camel Chino, Weiße Sneaker |
| Fr. 09.04. | Terracotta-Kleid, Weiße Sneaker | 3 | 0 | 10 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Sa. 10.04. | Marine Strickpullover, Dunkle Jeans, Lederstiefel | 7 | 1 | 10 | Salbeigrünes T-Shirt, Plisseerock, Weiße Sneaker |
| So. 11.04. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | 3 | 0 | 10 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Mo. 12.04. | Weißes Leinenhemd, Camel Chino, Weiße Sneaker | 3 | 0 | 10 | Marine Strickpullover, Dunkle Jeans, Weiße Sneaker |
| Di. 13.04. | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker | 3 | 1 | 10 | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker |
| Mi. 14.04. | Weißes Leinenhemd, Plisseerock, Lederstiefel | 3 | 1 | 10 | Weißes Leinenhemd, Plisseerock, Weiße Sneaker |
| Do. 15.04. | Marine Strickpullover, Camel Chino, Weiße Sneaker | 2 | 1 | 10 | Salbeigrünes T-Shirt, Plisseerock, Weiße Sneaker |
| Fr. 16.04. | Terracotta-Kleid, Lederstiefel | 0 | 0 | 10 | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker |
| Sa. 17.04. | Salbeigrünes T-Shirt, Dunkle Jeans, Lederstiefel | 5 | 1 | 10 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| So. 18.04. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | 6 | 1 | 10 | Weißes Leinenhemd, Plisseerock, Weiße Sneaker |

### Warm (25 °C), Sommer ab 05.07.2027 · Profil: ohne

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 05.07. | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker | 5 | 1 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Di. 06.07. | Terracotta-Kleid, Weiße Sneaker | 1 | 0 | 7 | Terracotta-Kleid, Weiße Sneaker |
| Mi. 07.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -1 | 0 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Do. 08.07. | Salbeigrünes T-Shirt, Plisseerock, Weiße Sneaker | -4 | 2 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Fr. 09.07. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | -2 | 1 | 7 | Terracotta-Kleid, Weiße Sneaker |
| Sa. 10.07. | Terracotta-Kleid, Weiße Sneaker | -3 | 0 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| So. 11.07. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | -2 | 1 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Mo. 12.07. | Weißes Leinenhemd, Camel Chino, Weiße Sneaker | -5 | 0 | 7 | Weißes Leinenhemd, Camel Chino, Weiße Sneaker |
| Di. 13.07. | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker | 2 | 1 | 7 | Weißes Leinenhemd, Camel Chino, Weiße Sneaker |
| Mi. 14.07. | Terracotta-Kleid, Weiße Sneaker | -3 | 0 | 7 | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker |
| Do. 15.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | -4 | 0 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Fr. 16.07. | Weißes Leinenhemd, Camel Chino, Weiße Sneaker | -6 | 0 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Sa. 17.07. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | -2 | 1 | 7 | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker |
| So. 18.07. | Terracotta-Kleid, Weiße Sneaker | -3 | 0 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |

### Warm (25 °C), Sommer ab 05.07.2027 · Profil: Klarer Winter

| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |
|---|---|---|---|---|---|
| Mo. 05.07. | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker | 9 | 1 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Di. 06.07. | Terracotta-Kleid, Weiße Sneaker | 3 | 0 | 7 | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker |
| Mi. 07.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | 3 | 0 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Do. 08.07. | Salbeigrünes T-Shirt, Plisseerock, Weiße Sneaker | 0 | 2 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Fr. 09.07. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | 2 | 1 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Sa. 10.07. | Terracotta-Kleid, Weiße Sneaker | -1 | 0 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| So. 11.07. | Weißes Leinenhemd, Plisseerock, Weiße Sneaker | 2 | 1 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Mo. 12.07. | Weißes Leinenhemd, Camel Chino, Weiße Sneaker | -1 | 0 | 7 | Weißes Leinenhemd, Camel Chino, Weiße Sneaker |
| Di. 13.07. | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker | 6 | 1 | 7 | Weißes Leinenhemd, Camel Chino, Weiße Sneaker |
| Mi. 14.07. | Terracotta-Kleid, Weiße Sneaker | -1 | 0 | 7 | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker |
| Do. 15.07. | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker | 0 | 0 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
| Fr. 16.07. | Weißes Leinenhemd, Camel Chino, Weiße Sneaker | -2 | 0 | 7 | Salbeigrünes T-Shirt, Dunkle Jeans, Weiße Sneaker |
| Sa. 17.07. | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker | 2 | 1 | 7 | Salbeigrünes T-Shirt, Camel Chino, Weiße Sneaker |
| So. 18.07. | Terracotta-Kleid, Weiße Sneaker | -1 | 0 | 7 | Weißes Leinenhemd, Dunkle Jeans, Weiße Sneaker |
