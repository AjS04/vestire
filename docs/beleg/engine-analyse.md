# Analyse der Outfit-Vorschläge (#117)

Stand: 20.12.2026, `OutfitEngine` wie in `v1.0.0-rc2`. Anlass ist die Rückmeldung aus dem Gerätetest ([geraetetest.md](geraetetest.md)), die Vorschläge überzeugten nicht ganz. Bei der Analyse wurde die Bewertung nicht geändert. **Seit dem 22.12.2026 sind V1 bis V5 und zusätzlich V6 umgesetzt**, siehe „Umsetzung“; seit dem 24.12.2026 kommen V7 dazu, siehe „Jedes Teil kommt dran“, V8, siehe „Details zählen beim Wetter mit“, und Accessoires, siehe „Ein Accessoire kommt dazu“. Ausgeliefert werden V1 bis V6 mit `v1.0.0-rc5` (rc4 wurde übersprungen), alles vom 24.12.2026 mit `v1.0.0-rc6`. Die Abschnitte „Aufbau“ bis „Rohdaten“ beschreiben den Stand davor.

## Jedes Teil kommt dran (H-01, #150)

Stand: 24.12.2026. Quelle: Interview P1, 24.12.2026. Unter jedem Farbtext steht jetzt „Alle deine Teile bleiben in den Vorschlägen.“ Dieser Satz muss stimmen, deshalb misst `EngineAnalysisTests` ihn.

**Aufbau:** wie unten (drei Wetterlagen, gleiche Starttage), aber 28 Tage, ohne Profil und mit allen vier Farbtypen, einmal mit täglichem „Anziehen“ und einmal ganz ohne. Dazu ein zweiter Schrank mit 30 Teilen in vielen Farben. „Passend“ heißt: Das Teil ist für das Wetter markiert (unter 12 °C Herbst oder Winter, über 20 °C Frühling oder Sommer, dazwischen alles); Jacken zählen nur, wenn eine nötig ist. Accessoires: siehe „Ein Accessoire kommt dazu“ (#152).

**Ziel:** Bei täglichem „Anziehen“ ist jedes passende Teil in 28 Tagen mindestens einmal in der Top-Empfehlung.

| Schrank | Vorher | Nachher |
|---|---|---|
| 12 Beispielteile | erreicht, jedes Teil mindestens 3-mal | erreicht, jedes Teil mindestens 4-mal |
| 30 Teile | **verfehlt:** 36 Lücken in 13 von 15 Läufen, meist Kleider und Teile außerhalb der Palette | **erreicht, 0 Lücken** |
| 6 zufällig erzeugte Schränke mit 20 bis 40 Teilen (einmalig gemessen, nicht Teil der Tests) | **verfehlt:** 316 Lücken in 84 von 90 Läufen | **erreicht, 0 Lücken** |

Mit den Beispielteilen allein hätte die Bewertung bleiben können: 12 Teile sind so wenige, dass der Abzug für die letzten 3 Tage schon jedes nach vorn bringt. In einem echten Schrank gibt es genug gleich gute Teile in der Palette, und die anderen kämen nie dran.

### Regel V7

- **+3, einmal je Outfit,** wenn ein Teil darin 28 Tage nicht getragen wurde. Nicht bei drei oder mehr Akzentfarben. Ohne Trageeinträge gibt es den Bonus nicht.
- **Reihenfolge bei fast gleich guten Outfits (V6):** zuerst die mit einem solchen Teil, davon zuerst die mit Schuhen für das Wetter, dann die mit höchstens einer Akzentfarbe. Erst danach entscheidet der Hash des Tages.
- Das Gewicht der Palette bleibt gleich.

Kleinere Varianten reichten nicht: Mit +2 oder ohne die Reihenfolge blieben Lücken. Zählte der Bonus nur bei höchstens einer Akzentfarbe, blieben Teile übrig, für die es im Schrank nichts Ruhiges gibt.

### Nebenwirkungen

Wetter und Farbharmonie sollen dafür nicht schlechter werden. Summe über alle Läufe, vorher → **nachher**:

| Schrank | Tage | 3 oder mehr Akzentfarben | 2 Akzentfarben | Kälte ohne Herbst- oder Winterschuhe |
|---|---|---|---|---|
| 12 Beispielteile | 420, davon 140 kalt | 0 → **0** | 52 → **60** | 53 → **54** |
| 30 Teile | 420, davon 140 kalt | 3 → **2** | 77 → **54** | 68 → **66** |
| 6 zufällige | 2520, davon 840 kalt | 124 → **54** | 984 → **853** | 442 → **435** |

Zwei Akzentfarben sind erlaubt (0 Punkte). Die Ziele aus #129 gelten weiter: mindestens 6 verschiedene Outfits in 14 Tagen, keines öfter als 4-mal.

**Rechenzeit** für einen Vorschlag mit 300 Teilen (optimierter Build, Mac, je 6 Messungen im Wechsel, Median): 6 °C mit Regen 384 → 396 ms, 15 °C 510 → 519 ms.

### Wer nie „Anziehen“ tippt

Dann weiß die App nicht, was lange nicht getragen wurde, und V7 wirkt nicht. Die Top-Empfehlung wechselt trotzdem von Tag zu Tag, aber manche Teile stehen in 28 Tagen nie darin (letzte Spalte unten): bei 12 Teilen 0 bis 3, bei 30 Teilen 2 bis 10. Aus den Vorschlägen fallen sie nicht: Das Farbprofil filtert nichts, es ordnet nur. Jedes Oberteil, Kleid, jede Hose und jeder Rock bleibt in der Liste aller Outfits des Tages (`ScoringRulesTests`, „The colour profile only orders …“).

### Alle Läufe

Vorher = ohne V7. „Seltenstes Teil“ nennt, wie oft das am seltensten vorgeschlagene passende Teil in 28 Tagen drankam.

**12 Beispielteile**

| Wetterlage | Profil | Passende Kleidungsstücke | Täglich „Anziehen“, nie vorgeschlagen: vorher | nachher | Seltenstes Teil nachher | Verschiedene Outfits: vorher → nachher | ≥ 3 Akzentfarben | 2 Akzentfarben | Kälte: ohne Herbst-/Winterschuhe | Nie „Anziehen“, nie vorgeschlagen |
|---|---|---|---|---|---|---|---|---|---|---|
| Kalt + Regen (6 °C) | ohne | 8 | – | – | Plisseerock (7×) | 10 → 10 | 0 → 0 | 6 → 7 | 12 → 12 | 3: Plisseerock, Regenjacke, Weiße Sneaker |
| Kalt + Regen (6 °C) | Warmer Frühling | 8 | – | – | Plisseerock (5×) | 10 → 9 | 0 → 0 | 5 → 5 | 8 → 8 | 3: Plisseerock, Regenjacke, Weiße Sneaker |
| Kalt + Regen (6 °C) | Kühler Sommer | 8 | – | – | Plisseerock (7×) | 9 → 7 | 0 → 0 | 7 → 7 | 10 → 10 | 2: Plisseerock, Weiße Sneaker |
| Kalt + Regen (6 °C) | Warmer Herbst | 8 | – | – | Plisseerock (7×) | 10 → 10 | 0 → 0 | 6 → 7 | 12 → 12 | 3: Plisseerock, Regenjacke, Weiße Sneaker |
| Kalt + Regen (6 °C) | Klarer Winter | 8 | – | – | Plisseerock (6×) | 6 → 8 | 0 → 0 | 6 → 6 | 11 → 12 | 2: Plisseerock, Weiße Sneaker |
| Mild + trocken (15 °C) | ohne | 9 | – | – | Marine Strickpullover (6×) | 15 → 15 | 0 → 0 | 3 → 3 | – | 1: Lederstiefel |
| Mild + trocken (15 °C) | Warmer Frühling | 9 | – | – | Plisseerock (4×) | 15 → 17 | 0 → 0 | 2 → 2 | – | 1: Plisseerock |
| Mild + trocken (15 °C) | Kühler Sommer | 9 | – | – | Terracotta-Kleid (5×) | 16 → 15 | 0 → 0 | 2 → 4 | – | 2: Terracotta-Kleid, Lederstiefel |
| Mild + trocken (15 °C) | Warmer Herbst | 9 | – | – | Plisseerock (5×) | 16 → 15 | 0 → 0 | 2 → 2 | – | 1: Plisseerock |
| Mild + trocken (15 °C) | Klarer Winter | 9 | – | – | Plisseerock (5×) | 15 → 15 | 0 → 0 | 2 → 2 | – | 2: Terracotta-Kleid, Lederstiefel |
| Warm (25 °C) | ohne | 7 | – | – | Plisseerock (6×) | 7 → 7 | 0 → 0 | 3 → 3 | – | – |
| Warm (25 °C) | Warmer Frühling | 7 | – | – | Plisseerock (6×) | 7 → 7 | 0 → 0 | 2 → 3 | – | 1: Plisseerock |
| Warm (25 °C) | Kühler Sommer | 7 | – | – | Plisseerock (6×) | 7 → 7 | 0 → 0 | 2 → 3 | – | 2: Camel Chino, Terracotta-Kleid |
| Warm (25 °C) | Warmer Herbst | 7 | – | – | Plisseerock (5×) | 7 → 7 | 0 → 0 | 2 → 3 | – | 2: Plisseerock, Terracotta-Kleid |
| Warm (25 °C) | Klarer Winter | 7 | – | – | Terracotta-Kleid (6×) | 7 → 7 | 0 → 0 | 2 → 3 | – | 1: Terracotta-Kleid |

**30 Teile**

| Wetterlage | Profil | Passende Kleidungsstücke | Täglich „Anziehen“, nie vorgeschlagen: vorher | nachher | Seltenstes Teil nachher | Verschiedene Outfits: vorher → nachher | ≥ 3 Akzentfarben | 2 Akzentfarben | Kälte: ohne Herbst-/Winterschuhe | Nie „Anziehen“, nie vorgeschlagen |
|---|---|---|---|---|---|---|---|---|---|---|
| Kalt + Regen (6 °C) | ohne | 22 | – | – | Lila Cardigan (1×) | 28 → 27 | 0 → 0 | 6 → 3 | 17 → 15 | 6: Rosa Bluse, Strickkleid, Regenjacke, Weiße Sneaker, Schwarze Ballerinas, Rote Pumps |
| Kalt + Regen (6 °C) | Warmer Frühling | 22 | 1: Rote Pumps | – | Rote Pumps (1×) | 27 → 25 | 0 → 0 | 3 → 3 | 6 → 6 | 5: Regenjacke, Rote Daunenjacke, Weiße Sneaker, Schwarze Ballerinas, Rote Pumps |
| Kalt + Regen (6 °C) | Kühler Sommer | 22 | 1: Strickkleid | – | Plisseerock (1×) | 23 → 27 | 1 → 0 | 6 → 5 | 15 → 15 | 5: Schwarzer Rollkragen, Strickkleid, Weiße Sneaker, Schwarze Ballerinas, Rote Pumps |
| Kalt + Regen (6 °C) | Warmer Herbst | 22 | – | – | Rosa Bluse (1×) | 28 → 28 | 0 → 1 | 4 → 4 | 11 → 12 | 5: Regenjacke, Rote Daunenjacke, Weiße Sneaker, Schwarze Ballerinas, Rote Pumps |
| Kalt + Regen (6 °C) | Klarer Winter | 22 | 1: Plisseerock | – | Orange Pullover (1×) | 27 → 26 | 0 → 1 | 7 → 4 | 19 → 18 | 4: Plisseerock, Strickkleid, Schwarze Ballerinas, Rote Pumps |
| Mild + trocken (15 °C) | ohne | 27 | 2: Terracotta-Kleid, Gelbes Sommerkleid | – | Marine Strickpullover (1×) | 28 → 26 | 0 → 0 | 6 → 1 | – | 4: Rote Cordhose, Terracotta-Kleid, Strickkleid, Lederstiefel |
| Mild + trocken (15 °C) | Warmer Frühling | 27 | 5: Marine Strickpullover, Orange Pullover, Terracotta-Kleid, Gelbes Sommerkleid, Strickkleid | – | Schwarzer Rollkragen (1×) | 26 → 27 | 0 → 0 | 1 → 1 | – | 10: Schwarze Stoffhose, Rote Cordhose, Plisseerock, Jeansrock, Terracotta-Kleid, Gelbes Sommerkleid, Strickkleid, Weiße Sneaker, Schwarze Ballerinas, Rote Pumps |
| Mild + trocken (15 °C) | Kühler Sommer | 27 | 6: Gelbe Bluse, Orange Pullover, Rote Cordhose, Terracotta-Kleid, Gelbes Sommerkleid, Strickkleid | – | Schwarzer Rollkragen (1×) | 27 → 27 | 0 → 0 | 3 → 0 | – | 9: Schwarzer Rollkragen, Gelbe Bluse, Orange Pullover, Rote Cordhose, Grüner Midirock, Terracotta-Kleid, Gelbes Sommerkleid, Strickkleid, Lederstiefel |
| Mild + trocken (15 °C) | Warmer Herbst | 27 | 5: Graues Sweatshirt, Plisseerock, Terracotta-Kleid, Gelbes Sommerkleid, Strickkleid | – | Marine Strickpullover (1×) | 26 → 27 | 0 → 0 | 5 → 2 | – | 7: Rosa Bluse, Weißes T-Shirt, Rote Cordhose, Plisseerock, Terracotta-Kleid, Strickkleid, Rote Pumps |
| Mild + trocken (15 °C) | Klarer Winter | 27 | 6: Lila Cardigan, Orange Pullover, Plisseerock, Terracotta-Kleid, Gelbes Sommerkleid, Strickkleid | – | Rotes Top (1×) | 26 → 28 | 0 → 0 | 7 → 3 | – | 5: Rote Cordhose, Terracotta-Kleid, Gelbes Sommerkleid, Strickkleid, Lederstiefel |
| Warm (25 °C) | ohne | 19 | 1: Gelbes Sommerkleid | – | Plisseerock (1×) | 26 → 26 | 0 → 0 | 7 → 6 | – | 2: Plisseerock, Gelbes Sommerkleid |
| Warm (25 °C) | Warmer Frühling | 19 | 2: Plisseerock, Gelbes Sommerkleid | – | Rosa Bluse (1×) | 28 → 25 | 0 → 0 | 5 → 1 | – | 9: Rotes Top, Gelbe Bluse, Rosa Bluse, Blaue Bluse, Plisseerock, Jeansrock, Terracotta-Kleid, Gelbes Sommerkleid, Rote Pumps |
| Warm (25 °C) | Kühler Sommer | 19 | 1: Gelbes Sommerkleid | – | Camel Chino (1×) | 27 → 25 | 1 → 0 | 5 → 7 | – | 5: Camel Chino, Plisseerock, Grüner Midirock, Terracotta-Kleid, Gelbes Sommerkleid |
| Warm (25 °C) | Warmer Herbst | 19 | 2: Plisseerock, Gelbes Sommerkleid | – | Plisseerock (1×) | 25 → 24 | 1 → 0 | 5 → 6 | – | 3: Plisseerock, Terracotta-Kleid, Gelbes Sommerkleid |
| Warm (25 °C) | Klarer Winter | 19 | 3: Plisseerock, Terracotta-Kleid, Gelbes Sommerkleid | – | Terracotta-Kleid (1×) | 28 → 26 | 0 → 0 | 7 → 8 | – | 3: Plisseerock, Terracotta-Kleid, Gelbes Sommerkleid |

## Details zählen beim Wetter mit (H-01, #151)

Stand: 24.12.2026. Quelle: Interview P1, 24.12.2026. Ein Teil kann jetzt vier freiwillige Details haben: Art, Ausschnitt, Ärmel und Länge. Die Jahreszeiten sagen nur grob, wann man es trägt: Ein ärmelloses Oberteil „für alle Jahreszeiten“ kam bisher auch bei 6 °C.

### Regel V8

- **−3 je Teil,** höchstens einmal je Teil:
  - unter 12 °C für luftige Teile: Ärmellos, Träger, Neckholder, Schulterfrei, Trägerlos, Cropped, Shorts, kurze Hosen, Mini
  - über 20 °C für Rollkragen
- Eine Bewertung, kein Filter: Das Teil steht weiter in der Liste aller Outfits und kann vorn sein, wenn alles andere dafür spricht.
- An einem Tag, an dem ein Teil so nicht zum Wetter passt, zählt es nicht als „lange nicht getragen“ (V7). Es kommt bei passendem Wetter dran.
- Teile ohne Details werden bewertet wie bisher.

### Vorher und nachher

**Aufbau:** wie bei V7 (28 Tage, täglich „Anziehen“, 30 Teile, ohne Profil und mit allen vier Farbtypen). Zehn Teile haben Details, drei davon sind für alle Jahreszeiten markiert: eine ärmellose Bluse, ein T-Shirt „Cropped“ und eine Bluse mit Rollkragen. Vorher = dieselben Teile ohne Details. Summe über je 5 Läufe, zusammen 140 Tage je Wetterlage:

| Wetterlage | Tage mit zu luftigem oder zu warmem Teil | 3 oder mehr Akzentfarben | 2 Akzentfarben | Kälte ohne Herbst- oder Winterschuhe |
|---|---|---|---|---|
| Kalt + Regen (6 °C) | 33 → 3 | 2 → 1 | 19 → 21 | 66 → 65 |
| Mild + trocken (15 °C) | 0 → 0 | 0 → 0 | 7 → 7 | – |
| Warm (25 °C) | 19 → 2 | 0 → 0 | 28 → 22 | – |

Insgesamt werden Wetter und Farbharmonie dafür nicht schlechter: 2 Akzentfarben gab es an 54 → 50 Tagen, bei Kälte allein an 19 → 21. Das Ziel aus #150 gilt weiter: Jedes passende Teil war in jedem Lauf mindestens einmal in der Top-Empfehlung. Ganz verschwinden unpassende Teile nicht, weil −3 eine Vorliebe ist.

| Wetterlage | Profil | Tage mit zu luftigem oder zu warmem Teil | Passende Teile, nie vorgeschlagen | Verschiedene Outfits | ≥ 3 Akzentfarben | 2 Akzentfarben | Kälte: ohne Herbst-/Winterschuhe |
|---|---|---|---|---|---|---|---|
| Kalt + Regen (6 °C) | ohne | 8 → 0 | 0 | 27 → 27 | 0 → 0 | 3 → 5 | 15 → 15 |
| Kalt + Regen (6 °C) | Warmer Frühling | 6 → 0 | 0 | 25 → 27 | 0 → 0 | 3 → 1 | 6 → 7 |
| Kalt + Regen (6 °C) | Kühler Sommer | 6 → 0 | 0 | 27 → 24 | 0 → 0 | 5 → 5 | 15 → 16 |
| Kalt + Regen (6 °C) | Warmer Herbst | 6 → 0 | 0 | 28 → 27 | 1 → 1 | 4 → 5 | 12 → 11 |
| Kalt + Regen (6 °C) | Klarer Winter | 7 → 3 | 0 | 26 → 27 | 1 → 0 | 4 → 5 | 18 → 16 |
| Mild + trocken (15 °C) | ohne | 0 → 0 | 0 | 26 → 26 | 0 → 0 | 1 → 1 | – |
| Mild + trocken (15 °C) | Warmer Frühling | 0 → 0 | 0 | 27 → 27 | 0 → 0 | 1 → 1 | – |
| Mild + trocken (15 °C) | Kühler Sommer | 0 → 0 | 0 | 27 → 27 | 0 → 0 | 0 → 0 | – |
| Mild + trocken (15 °C) | Warmer Herbst | 0 → 0 | 0 | 27 → 27 | 0 → 0 | 2 → 2 | – |
| Mild + trocken (15 °C) | Klarer Winter | 0 → 0 | 0 | 28 → 28 | 0 → 0 | 3 → 3 | – |
| Warm (25 °C) | ohne | 3 → 0 | 0 | 26 → 24 | 0 → 0 | 6 → 6 | – |
| Warm (25 °C) | Warmer Frühling | 3 → 0 | 0 | 25 → 22 | 0 → 0 | 1 → 2 | – |
| Warm (25 °C) | Kühler Sommer | 5 → 2 | 0 | 25 → 24 | 0 → 0 | 7 → 5 | – |
| Warm (25 °C) | Warmer Herbst | 4 → 0 | 0 | 24 → 26 | 0 → 0 | 6 → 3 | – |
| Warm (25 °C) | Klarer Winter | 4 → 0 | 0 | 26 → 26 | 0 → 0 | 8 → 6 | – |

## Ein Accessoire kommt dazu (H-01, #152)

Stand: 25.12.2026. Quelle: Interview P1, 24.12.2026. Accessoires ließen sich eintragen, kamen aber in keinem Outfit vor.

### Regeln

- **Erst die Kleidungsstücke, dann höchstens ein Accessoire.** Es bekommt keine Punkte und ändert deshalb nie, welche Kleidungsstücke gewinnen.
- **Wetter:**
  - unter 12 °C: Schal, Mütze, Handschuhe
  - über 20 °C, wenn es heute nicht regnet: Sonnenbrille, Hut
  - bei jedem Wetter: Tasche, Gürtel, Schmuck, Uhr, Tuch, Krawatte
  - Ohne Art entscheiden die markierten Jahreszeiten, ohne Wetterdaten auch bei den ersten beiden Gruppen.
- **Kleidungsstücke (seit 25.12.2026):**
  - Krawatte nur zu einem Oberteil mit der Art Hemd oder dem Ausschnitt Hemdkragen, nie zu einem Kleid
  - Gürtel nie zu Leggings, Jogginghose oder Jumpsuit
- **Farben (seit 25.12.2026):** Mit dem Accessoire bleibt es bei einer Akzentfarbe, oder es wiederholt eine, die schon da ist. Eine zweite bringt es nur mit, wenn es 28 Tage nicht getragen wurde und kein ruhigeres so lange liegt. Eine dritte nie.
- **Lieber keins als eins, das nicht passt.**
- **Reihenfolge:** zuerst was 28 Tage nicht getragen wurde, davon zuerst was nur zu wenigen Outfits passt (Krawatten, dann Accessoires in einer Akzentfarbe, dann neutrale). Danach was in den letzten 3 Tagen nicht getragen wurde, sonst entscheidet der Hash des Tages.
- **Den ganzen Tag dasselbe,** solange es zum Wetter, zu den Kleidungsstücken und zu den Farben passt. „Ohne Accessoire“ gilt für den ganzen Tag.
- **Verglichen werden nur die Kleidungsstücke.** Mit einem anderen Schal ist es dasselbe Outfit: für V4, „Neu kombiniert“, „Andere Outfits“ und den einen Eintrag pro Tag.

### Gemessen

**Aufbau:** wie bei V8 (28 Tage, täglich „Anziehen“, 30 Teile mit Details, ohne Profil und mit allen vier Farbtypen), dazu 14 Accessoires: jede Art, zwei Schals, zwei Taschen und ein Haarband ohne Art, die Hälfte in einer Akzentfarbe. Zusammen 420 Tage.

**Ziele vom 25.12.2026:** höchstens 120 von 420 Tagen mit zwei Akzentfarben, jedes passende Accessoire mindestens einmal in 28 Tagen, die Kleidungsstücke an keinem Tag anders.

| | Ohne Accessoires | Erste Fassung (24.12.) | **Jetzt (25.12.)** |
|---|---|---|---|
| Tage mit zwei Akzentfarben | 50 | 239 | **70** |
| Tage mit drei oder mehr | 1 | 1 | **1** |
| Passende Accessoires, die nie kamen | – | 0 | **0** |
| Tage mit anderen Kleidungsstücken | – | 0 | **0** |
| Tage mit einem Accessoire | – | 420 | **420** |

Beide Ziele sind erreicht. Je Wetterlage (je 5 Läufe, zusammen 140 Tage), ohne Accessoires → jetzt:

| Wetterlage | Passende Accessoires | Davon nie vorgeschlagen | Seltenstes in 28 Tagen | Tage mit anderen Kleidungsstücken | 3 oder mehr Akzentfarben | 2 Akzentfarben |
|---|---|---|---|---|---|---|
| Kalt + Regen (6 °C) | 11 | 0 | 1-mal | 0 | 1 → 1 | 21 → 29 |
| Mild + trocken (15 °C) | 8 | 0 | 1-mal | 0 | 0 → 0 | 7 → 17 |
| Warm (25 °C) | 10 | 0 | 1-mal | 0 | 0 → 0 | 22 → 24 |

- **Die Krawatte zählt bei 6 °C nicht als passend:** Das einzige Hemd in diesem Schrank ist für Frühling und Sommer. In der ersten Fassung kam sie dort trotzdem dran, zu Pullovern und Kleidern.
- **Die Reihenfolge ist nötig.** Ohne „zuerst was nur zu wenigen Outfits passt“ kam die Krawatte in einem Lauf nie dran, und zwei Akzentfarben gab es an 86 statt 70 Tagen.
- **Andere Farben im Schrank** (einmalig gemessen, nicht Teil der Tests): dieselben Teile mit achtmal zufällig vertauschten Farben. Accessoires brachten dort im Schnitt 13 von 420 Tagen mit zwei Akzentfarben dazu, höchstens 23, und nie eine dritte. Nur die Krawatte kam in 13 von 120 Läufen nicht dran: Zu einem Hemd in einer anderen Akzentfarbe hat ein ruhigeres Accessoire Vorrang.
- **Auf Kleidungsdetail** eines Accessoires stehen die Outfits mit ruhigen Farben. Nur wenn es keins davon gibt, kommen die mit zwei Akzentfarben. Sonst stünde dort, es fehlten passende Teile.

**Rechenzeit** mit 300 Teilen wie bei V7 (je 6 Messungen im Wechsel, Median), Stand #150 → #151 → #152. Gemessen am 25.12.2026 im Akkubetrieb, deshalb sind die Werte etwa doppelt so hoch wie dort:

- Ein Vorschlag: 6 °C mit Regen 748 → 760 → 742 ms, 15 °C 1012 → 1012 → 974 ms. V8 und das Accessoire kosten also keine spürbare Zeit.
- „Passende Outfits“ eines Accessoires: 2932 → 2938 → 748 ms und 1952 → 1917 → 1006 ms. Bisher wurden dafür alle Outfits zweimal durchsucht, ohne eins zu finden.

| Wetterlage | Profil | Passende Accessoires | Nie vorgeschlagen | Seltenstes | Häufigstes | Tage mit Accessoire | ≥ 3 Akzentfarben | 2 Akzentfarben | Andere Kleidungsstücke |
|---|---|---|---|---|---|---|---|---|---|
| Kalt + Regen (6 °C) | ohne | 11 | 0 | Grüne Tasche (1×) | Uhr (5×) | 28 | 0 → 0 | 5 → 7 | 0 |
| Kalt + Regen (6 °C) | Warmer Frühling | 11 | 0 | Roter Schal (1×) | Uhr (5×) | 28 | 0 → 0 | 1 → 2 | 0 |
| Kalt + Regen (6 °C) | Kühler Sommer | 11 | 0 | Goldkette (1×) | Uhr (6×) | 28 | 0 → 0 | 5 → 7 | 0 |
| Kalt + Regen (6 °C) | Warmer Herbst | 11 | 0 | Blaue Mütze (1×) | Uhr (5×) | 28 | 1 → 1 | 5 → 6 | 0 |
| Kalt + Regen (6 °C) | Klarer Winter | 11 | 0 | Grüne Tasche (1×) | Uhr (6×) | 28 | 0 → 0 | 5 → 7 | 0 |
| Mild + trocken (15 °C) | ohne | 8 | 0 | Krawatte (1×) | Gürtel (6×) | 28 | 0 → 0 | 1 → 2 | 0 |
| Mild + trocken (15 °C) | Warmer Frühling | 8 | 0 | Rosa Haarband (1×) | Gürtel (6×) | 28 | 0 → 0 | 1 → 3 | 0 |
| Mild + trocken (15 °C) | Kühler Sommer | 8 | 0 | Rosa Haarband (1×) | Braune Tasche (6×) | 28 | 0 → 0 | 0 → 2 | 0 |
| Mild + trocken (15 °C) | Warmer Herbst | 8 | 0 | Rosa Haarband (1×) | Braune Tasche (7×) | 28 | 0 → 0 | 2 → 4 | 0 |
| Mild + trocken (15 °C) | Klarer Winter | 8 | 0 | Krawatte (1×) | Braune Tasche (7×) | 28 | 0 → 0 | 3 → 6 | 0 |
| Warm (25 °C) | ohne | 10 | 0 | Lila Tuch (1×) | Sonnenbrille (4×) | 28 | 0 → 0 | 6 → 6 | 0 |
| Warm (25 °C) | Warmer Frühling | 10 | 0 | Lila Tuch (1×) | Gürtel (5×) | 28 | 0 → 0 | 2 → 3 | 0 |
| Warm (25 °C) | Kühler Sommer | 10 | 0 | Lila Tuch (1×) | Uhr (5×) | 28 | 0 → 0 | 5 → 6 | 0 |
| Warm (25 °C) | Warmer Herbst | 10 | 0 | Lila Tuch (1×) | Uhr (5×) | 28 | 0 → 0 | 3 → 3 | 0 |
| Warm (25 °C) | Klarer Winter | 10 | 0 | Krawatte (1×) | Sonnenbrille (4×) | 28 | 0 → 0 | 6 → 6 | 0 |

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
  - Im normalen Testlauf prüft es, dass jeder Tag ein Outfit bekommt, dass der Lauf reproduzierbar ist, und die Ziele aus #129, #150 und #151.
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
   - Seidenschal (Accessoires schlug die Engine damals nie vor, so geplant).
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

Nicht vorgeschlagen: Accessoires in Outfits aufnehmen. Der Seidenschal fehlt bewusst, weil die Engine keine Regel kennt, wann ein Accessoire passt. (Seit dem 24.12.2026 gibt es sie, siehe „Ein Accessoire kommt dazu“.)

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
