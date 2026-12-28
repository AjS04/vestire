# Abweichungen zwischen Design und App

Stand: 28.12.2026. Verglichen wurde jeder Screen der App mit den Exporten in `docs/figma-reference/` (auch `onboarding/` und `remaining/`), in Hell und Dunkel. Die Exporte zeigen Figma vor dem Abgleich vom 25. bis 28.12.2026 (siehe [unten](#abgleich-von-figma-mit-der-app)).

- **Entscheidungs-ID:** D1–D7, O1–O17, R1–R13 und I1 ff. (nach Interview P1) stehen in `docs/design-specs.md`. „neu“ heißt: hier zum ersten Mal festgehalten.
- **Dunkel:** Exporte gibt es nur in Hell. Für Dunkel gelten die Farb-Tokens aus Figma (jeder Token hat einen hellen und einen dunklen Wert). Layout, Texte und Navigation sind in beiden Darstellungen gleich.
- Namen, Termine, Wetter und Fotos in Figma sind Beispielinhalte und keine Abweichung.

## Auf allen Screens

| Bereich | Figma | App | Begründung | ID |
|---|---|---|---|---|
| Schrift | Inter | SF Pro | Systemschrift von iOS mit Dynamic Type, keine Schriftdatei nötig. Manche Zeilen brechen deshalb anders um | neu |
| Zeilenhöhe großer Titel | 38 pt | 41 pt | SF Pro braucht bei 34 pt mindestens 40,04 pt, sonst sind Unterlängen abgeschnitten | neu |
| Tab-Leiste | Eigene Karte, aktiver Tab hellblau, Symbole als Umriss | Native Tab-Leiste von iOS 26, Symbole gefüllt | Bedienungshilfen und Verhalten kommen vom System | D2 |
| Zurück, Schließen, „…“ | Einfache Symbole | Runde Glastasten von iOS 26 | Systemstil wie bei der Tab-Leiste | D2 |
| Statistik | In den ersten Skizzen ein eigener Tab | 4 Tabs, Statistik über Entdecken und Profil | Entspricht Figma v2 | D1, R11 |
| Fotos in der App selbst | Fotos von Kleidung und einer Person | Gezeichnete Illustrationen | Keine Bildrechte nötig, keine fremde Person in der App | neu |
| Teile ohne Foto | Kommen nicht vor | Fläche in der Hauptfarbe mit Symbol | Teile lassen sich ohne Foto anlegen (K-03) | neu |
| Umrisse an Suchfeld, Chips, Farbfeldern | Keine oder sehr helle | Sichtbarer Rand | Kontrast von Bedienelementen (Q-01) | neu |
| Schatten an Karten | Weicher Schatten | Keiner | Flaches Erscheinungsbild, kein Schatten-Token | neu |
| Gedrückte Haupttaste | Dunkler Text auf dunklem Blau | Text bleibt hell | Fehler im Design, Kontrast etwa 1,6 : 1 | D6 |
| Anrede | „Guten Morgen, Lea“ | „Guten Morgen“ ohne Namen | Die App fragt keinen Namen ab (Datensparsamkeit) | D7, O14 |

## Onboarding

| Screen | Abweichung | Art | Begründung | ID |
|---|---|---|---|---|
| 01 Willkommen | „Schon dabei? Anmelden“ fehlt | Navigation | Es gibt keine Konten und kein Backend | O2 |
| 02 Alltag | Marke „Beispiel“ über den Terminen, solange kein Kalender verbunden ist | Zustand | Die Beispieltermine sollen nicht wie echte wirken | O3 |
| 02 Alltag | „Meinen Alltag verbinden“ fragt nacheinander nach Standort und Kalender | Navigation | Beides sind eigene iOS-Freigaben; wer ablehnt, kommt trotzdem weiter | O3 |
| 03 Farben | Zusätzlicher Link „Lieber ohne Selfie? Drei Fragen beantworten“ | Navigation | In Figma führt von hier kein Weg zum Fragebogen. Er soll ohne Umweg über das Selfie erreichbar sein (A-03) | neu |
| nach 03 | Zusätzliches Blatt „Bevor du ein Selfie machst“ | Zustand | Ausdrückliche Einwilligung vor der Verarbeitung (A-01); in Figma fehlt sie | O1 |
| 03a Fragebogen | Nichts ist vorausgewählt, „Weiter“ ist bis dahin inaktiv | Zustand | Figma zeigt den gewählten Zustand; eine Vorauswahl würde das Ergebnis verfälschen | neu |
| 03a Fragebogen | Fragen 2 und 3 | Text | Figma zeigt nur Frage 1 | O6, O8 |
| 04 Selfie | Auslöser grau, solange die Kamera nicht läuft; „Kamera wechseln“ nur, wenn es eine zweite gibt | Zustand | Keine Taste ohne Funktion | neu |
| 04a Kamera aus | Zahnrad statt Sterne vor „In den Einstellungen erlauben“ | Layout | Das Symbol passt zum Ziel | neu |
| 05 Analyse | Erster Schritt heißt „Licht und Bild prüfen“, solange er läuft | Text | Figma nennt ihn schon während der Prüfung „geprüft“ | O17 |
| 05a Unterbrochen | Gezeigt wird der Schritt, der wirklich unterbrochen wurde | Zustand | Figma zeigt nur den Abbruch bei Schritt 2 | O17 |
| 06 Farbprofil | Marke „KI-generiert · illustrativ“ oder „Illustrativ · aus deinen Antworten“ | Text | Kennzeichnung des Ergebnisses je nach Herkunft | O9 |
| 06 Farbprofil | „Farbkarte teilen“ (06, 06b) fehlt | Navigation | Nicht Teil der Anforderungen A-01 bis A-07. In Figma ist die Taste auf 06 und 06.1 seit dem 28.12.2026 ausgeblendet, 06b und 06c sind mit „(nicht in v1)“ markiert | O4 |
| 06 Farbprofil | „Nur auf deinem iPhone“ unten im Bild statt „Beispielfoto …“ oben | Layout | Es ist das eigene Selfie und der Hinweis soll das Gesicht nicht verdecken | neu |
| 06 Farbprofil | Erklärtexte und Paletten für alle vier Farbtypen | Text | Figma enthält nur „Warmer Frühling“ | O5, O8 |

## Heute

| Screen | Abweichung | Art | Begründung | ID |
|---|---|---|---|---|
| 07 Heute | Titel „Leicht durch deinen Tag“ und Gründe kommen aus Regeln | Text | Es wird nur gesagt, was die Daten hergeben (H-01) | neu |
| 07 Heute | Karte „Noch kein Farbprofil“ ganz oben, wenn es keins gibt | Zustand | Weg zum Farbprofil nach übersprungenem Onboarding (H-04) | O12 |
| 07 Heute | Wetter veraltet oder nicht verfügbar mit „Erneut versuchen“ | Zustand | In Figma nicht gezeichnet, im Beleg gefordert (D3) | neu |
| 07b Erststart | Karte zum Farbprofil über „Dein erstes Outfit“ | Layout | Gleiche Stelle wie auf 07 | O12 |
| 08 Andere Outfits | Weitere Outfits heißen nach ihren Teilen | Text | Aussagen wie „Warm in den Abend“ lassen sich aus den Daten nicht belegen | neu |
| 09 Angezogen | Deckt die Tab-Leiste ab | Navigation | Kurze Bestätigung mit einer klaren nächsten Aktion (entschieden am 12.12.2026, `docs/design-qa.md`) | neu |
| 09, 17 | „…“ ist eine Taste „Outfit teilen“ | Navigation | Teilen ist dort die einzige Aktion; ein Menü mit einem Eintrag wäre ein Schritt zu viel | neu |
| 09a Outfit teilen | Im Bild steht „Mein Outfit“ statt des Outfit-Titels; Schalter „Namen der Teile zeigen“ | Text, Zustand | Der Titel kann einen Termin, das Wetter oder Teile nennen. Geteilt wird nur, was man bewusst einschaltet (P-06) | neu |
| 09a Outfit teilen | Großes statt halbhohes Blatt | Layout | Das Bild ist vollständig zu sehen, auch mit Namen und bei großer Schrift | neu |
| 17 Outfitdetail | Wetter und Farben des Profils als eigene Abschnitte unter der Begründung | Layout | Begründung und Datenquelle stehen zusammen (H-05) | neu |

## Kleiderschrank

| Screen | Abweichung | Art | Begründung | ID |
|---|---|---|---|---|
| 10 Kleiderschrank | Kein Herz auf den Kacheln | Zustand | Favoriten gibt es in v1 nicht | R13 |
| 10 Kleiderschrank | Symbole für Hosen und Röcke: gehende Figur, Dreieck | Layout | SF Symbols hat keine Hose und keinen Rock; Figma zeigt auf jedem Chip ein Shirt | neu |
| 10 Kleiderschrank | Chips laufen bis zum Bildschirmrand | Layout | Zeigt, dass die Reihe scrollt | neu |
| 10a Leer | „Vestire lädt deine Fotos nicht hoch.“ statt „Deine Fotos bleiben auf deinem iPhone.“ | Text | Fotos können im iCloud-Backup stecken; der Satz aus Figma wäre nicht immer richtig | R9a |
| 12 Hinzufügen | Kein eigener Bildschirm für „Mehrere Fotos auf einmal“; „Aus Fotos wählen“ nimmt bis zu 20 und führt sie nacheinander durch 13 bis 15 | Navigation | Jedes Teil bekommt dieselben Schritte und Prüfungen wie ein einzelnes | D5, I9 |
| 13–15 | Großes Blatt statt ganzer Bildschirm | Navigation | Übliches iOS-Muster für eine Eingabe, die man abbrechen kann | neu |
| 14 Angaben | Überschrift ist der Name, kein Satz wie „Dein cremefarbener Strick“ | Text | Sätze lassen sich aus Kategorie und Farbe nicht zuverlässig bilden | neu |
| 14 Angaben | Zeilen in einer Gruppe statt einzelner Balken; „Automatisch erkannt“ nur, wenn es stimmt | Layout, Zustand | Figma v2, Komponentenregel; ehrliche Anzeige | D4 |
| 14 Angaben, Teil bearbeiten | Das Namensfeld wächst bei langen Namen auf bis zu 3 Zeilen; in Figma ist es einzeilig | Layout | Bei größter Schrift lief ein langer Name sonst aus dem Feld (Q-01, #110); bei Standardschrift und kurzen Namen sieht es aus wie in Figma | neu |
| 15 Gespeichert | „‚Name‘ ist jetzt dabei.“; keine Tab-Leiste | Text, Navigation | „Dein …“ passt grammatisch nicht zu jedem Namen | neu |
| 16 Detail | Abschnitt „Teil verwalten“ mit „Bearbeiten“ und „Teil archivieren“ | Navigation | Beides ist Kernfunktion (K-08, K-09) und war in den Exporten nur hinter „…“ zu sehen. Figma zeigt den Abschnitt inzwischen auch | neu |
| 16 Detail | Namen unter den Farbfeldern | Layout | Farbe darf nicht die einzige Information sein (Q-01) | neu |
| Teil bearbeiten | „Foto entfernen“ unter „Foto ändern“, mit Bestätigung „Foto entfernen?“ (`VDialog`); danach zeigt das Teil seine Farbfläche | Navigation, Zustand | Ein Foto ließ sich nur ersetzen, nicht entfernen (`bekannte-fehler.md`, K-08). **in Figma nachgezogen (25.12.2026, 28.12.2026):** Screens 14.2 und 14a | neu |
| 16b Archiv | Menü je Zeile mit „Wiederherstellen“ und „Endgültig löschen“ | Navigation | Der Text in Figma nennt das Löschen, zeigt aber keine Taste | R2 |
| 16b Archiv | „… bleiben gespeichert“ statt „… bleiben auf deinem iPhone“ | Text | Backup, wie bei 10a | R9a |

## Entdecken und Statistik

| Screen | Abweichung | Art | Begründung | ID |
|---|---|---|---|---|
| 18 Entdecken | Karte „Dein Stil: entspannt & klar“ fehlt | Layout | Keine verlässliche Grundlage in den Daten | R12 |
| 18 Entdecken | Lesezeichen an den Karten fehlt | Zustand | Es gibt keine Favoriten | R13 |
| 18 Entdecken | Zusätzliche Karte „Deine Statistik“ | Navigation | Ersatz für den früheren Statistik-Tab | R11 |
| 18, 21 | „…“ oben rechts fehlt | Navigation | Es gäbe dort keine Aktion | neu |
| 20 Statistik | Zeitraum ist fest „Letzte 30 Tage“, ohne Auswahlpfeil | Navigation | Die Anforderung E-02 kennt nur diesen Zeitraum | neu |
| 20 Statistik | „Einträge pro Woche“ und „Woche 4 sind die letzten 7 Tage.“ | Text | Macht das Diagramm ohne Rückfrage lesbar | neu |

## Profil

| Screen | Abweichung | Art | Begründung | ID |
|---|---|---|---|---|
| 21 Profil | Kein Foto, kein Name | Layout | Die App kennt beides nicht | R5, O14 |
| 21, 23 | Zeile „Sprache“ fehlt | Navigation | Die App gibt es nur auf Deutsch | R6 |
| 22, 23, 24 | Kein ✕ oben rechts | Navigation | Die Seiten werden vom Profil aus geöffnet; „Zurück“ führt dorthin, ein zweiter Weg hätte dasselbe Ziel | neu |
| 22 Datenschutz | Texte zu Wetter, Backup und Ortssuche sind genauer | Text | Jeder Satz muss zum Code passen | R9, R9a |
| 22 Datenschutz | Beide Löschtasten am Seitenende statt einer festen Taste unten; „Alle App-Daten löschen“ kommt dazu | Layout | Löschen soll nicht die auffälligste Aktion der Seite sein. „Alle App-Daten löschen“ steht inzwischen auch in Figma, die feste Taste unten ist geblieben | neu |
| 23 Erscheinungsbild | Textgröße, Kontrast und Bewegung nur zum Ablesen, mit „iOS-Einstellungen öffnen“ | Zustand | Die App folgt den Einstellungen von iOS | R7 |
| 24 Kalender | Vor der Freigabe steht statt der Kalenderliste ein Hinweis | Zustand | iOS gibt die Namen der Kalender erst nach der Freigabe heraus | neu |

## Abgleich von Figma mit der App

Am 25.12.2026 wurden die Änderungen aus den nächsten beiden Abschnitten in Figma nachgezogen, in Hell und Dunkel. Am 27.12.2026 kam das App-Icon dazu, am 28.12.2026 ein Nachtrag (gespeicherte Version „Abgleich mit der App, Nachtrag (28.12.2026)“). Die Figma-Datei wurde am 27.12.2026 Punkt für Punkt gelesen und mit diesen Abschnitten verglichen, die Punkte des Nachtrags am 28.12.2026.

- **Neue Screens:** 10c, 13.1, 13b, 13c, 14a, 14.1, 15.1, 16c und 17.1; am 28.12.2026 dazu 14.2 „Teil bearbeiten“ und 14.3 „Angaben in der Fotoserie“.
- **Neu in „Components v2“:** `HarmonyCard`, `ItemTile · Accessoire`, `AppIcon` (Hell, Dunkel, Getönt) und der Zustand „Pressed“ für `ClothingCard` und `OutfitCard`.
- **Nicht in v1:** 12.1 bis 12.3 (D5) sowie 06b und 06c („Farbkarte teilen“, O4) sind in Figma mit „(nicht in v1)“ markiert.

**Was in Figma fehlt oder anders ist:**

- Profil → Wetter und das Blatt zur Einwilligung vor dem Selfie haben keinen eigenen Screen.
- „Dein eigener Mix“ gibt es nur als Komponente `HarmonyCard`, auf keinem Screen.
- Das Accessoire ist auf 07, 09, 09a und 17 neu eingezeichnet, auf 08, 18 und 19 nicht.
- Überblenden, Wettersymbol und Haptik stehen als Anmerkungen auf der hellen Seite. Der Prototyp zeigt sie nicht als Animation.
- Im Prototyp führt „Fertig“ auf 14.1 immer zu 14, auch wenn man von 14.2 oder 14.3 kommt. Nach „Foto entfernen“ auf 14a zeigt 14.2 weiter das Foto; die App zeigt die Farbfläche.

## Politur nach dem Gerätetest – in Figma nachgezogen (25.12.2026)

Änderungen aus #115 (Layout, `layout-pruefung.md`) und #116 (Look and Feel). Ausnahmen stehen in der letzten Spalte. Alle nutzen vorhandene Tokens; neue Tokens gibt es nicht.

| Screen | Was sich geändert hat | Token oder Wert | Issue |
|---|---|---|---|
| Kleiderschrank, Entdecken, Profil | Kopfzeile zeigt nur noch „vestire“ (und „…“); die zentrierte Kontextzeile mit dem Seitennamen fällt weg, der Name steht einmal als großer Titel links. Heute behält das Datum in der Mitte. Abweichung von D3 | – | #115 · **in Figma nachgezogen (25.12.2026)** |
| Profil → Wetter | Gruppen „Wetter berücksichtigen“ und „Ort“ am Seitenrand 24 statt 16 | `VSpacing.page` | #115 · **kein eigener Screen in Figma** |
| 07 Heute | Wetterkarte: Innenabstand waagerecht 16 statt 14 (Symbol und Text auf einer Linie mit der Outfitkarte) | `VSpacing.m` | #115 · **in Figma nachgezogen (25.12.2026)** |
| Farbprofil | Erklärungskarte unter den Farben: Innenabstand 16 statt 14 | `VSpacing.m` | #115 · **in Figma nachgezogen (25.12.2026)** |
| Kleiderschrank leer | Karte „So wird dein Foto richtig gut“: Innenabstand 16 statt 14, Abstände im Stapel 16/12 statt 14/10 | `VSpacing.m`, `VSpacing.sm` | #115 · **in Figma nachgezogen (25.12.2026)** |
| Warum dieses Outfit?, Outfit teilen, Teil hinzufügen, Einwilligung (Sheets) | Seitenrand 24 statt 20; Zeilenabstand im Warum-Sheet 12 statt 14, Abstände 16 bzw. 24 statt 14/20 | `VSpacing.page`, `VSpacing.sm`, `VSpacing.m`, `VSpacing.l` | #115 · **in Figma nachgezogen (25.12.2026)** auf 07.1, 09a und 12; für die Einwilligung gibt es **keinen eigenen Screen in Figma** |
| Onboarding Analyse | Abstand zwischen den Schritten 24 statt 20 | `VSpacing.l` | #115 · **in Figma nachgezogen (25.12.2026)** |
| 07 Heute | Neues Outfit (nach „Anderes Outfit“) blendet in der Karte über; Titel und Flat-Lay wechseln an derselben Stelle, nichts darunter springt. 0,3 s, ohne Bewegung bei „Bewegung reduzieren“ | `vAnimation` | #116 · **in Figma nachgezogen (25.12.2026)** als Anmerkung auf 07, nur auf der hellen Seite; keine Animation im Prototyp |
| 07 Heute | Wettersymbol hüpft einmal kurz, wenn die Karte erscheint und wenn neue Wetterdaten da sind; aus bei „Bewegung reduzieren“ | `vSymbolBounce` | #116 · **in Figma nachgezogen (25.12.2026)** als Anmerkung auf 07, nur auf der hellen Seite; keine Animation im Prototyp |
| Heute, Kleiderschrank, Entdecken, Outfitdetail, Kleidungsdetail, Andere Outfits | Antippbare Karten und Kacheln haben einen gedrückten Zustand: 97 % Größe, 80 % Deckkraft; bei „Bewegung reduzieren“ nur die Deckkraft | `VPressableStyle` | #116 · **in Figma nachgezogen (25.12.2026):** Variante „Pressed“ für `ClothingCard` und `OutfitCard`, dazu eine Anmerkung auf 10 |
| 10 Kleiderschrank | Kacheln quadratisch (1 : 1 statt 169 : 168), Radius 24 | `VRadius.card` | #116 · **in Figma nachgezogen (25.12.2026)**, die erste Kachel auf 10, 10c und 12 am 28.12.2026 |
| 17 Outfitdetail | Teile-Vorschau quadratisch statt 88 pt hoch bei variabler Breite, Radius 12; Fotos füllen die Fläche wie in den Kacheln | `VRadius.input` | #116 · **in Figma nachgezogen (25.12.2026)** |
| Statistik | Bilder der Teile einheitlich Radius 12 (vorher 16 bei 88 pt, 12 bei 64 pt) | `VRadius.input` | #116 · **in Figma nachgezogen (25.12.2026)** |
| Anziehen, Teil speichern, Archivieren, Endgültig löschen, Rückgängig | Haptisches Feedback (Erfolg, weicher bzw. kräftiger Stoß, leichter Stoß). Nicht sichtbar, nur zur Vollständigkeit | `VHaptic` | #116 · **in Figma nachgezogen (25.12.2026)** als Anmerkung auf 07, 14, 15 und 16a, nur auf der hellen Seite |

## Nach Interview P1 (24.12.2026) – in Figma nachgezogen (25.12.2026)

Ausnahmen stehen in der letzten Spalte. Alle Änderungen nutzen vorhandene Tokens und Komponenten.

| Screen | Was sich geändert hat | ID | Issue |
|---|---|---|---|
| 06 Farbprofil | Zweites Segment heißt „Andere Farben“ statt „Zum Vergleich“. Der Satz lädt zum Kombinieren ein („Eisblau ist kühl und klar. Trag es, wie du magst – besonders schön mit Waldgrün dazu.“) statt „an dir wirkt es eher härter“ | I1 | #150 · **in Figma nachgezogen (25.12.2026):** 06 und 06.1 |
| 06 Farbprofil | Hinweis endet mit „Alle deine Teile bleiben in den Vorschlägen.“ statt „Dein Stil bleibt frei.“ | I2 | #150 · **in Figma nachgezogen (25.12.2026):** 06 und 06.1 |
| 16 Detail | Teil außerhalb der Palette: Überschrift „So kombinierst du Braun“ und ein Satz mit zwei Farben aus der Palette. Teile in der Palette behalten „Passt zu deinen Farben“ | I1 | #150 · **in Figma nachgezogen (25.12.2026):** Screen 16c, am Beispiel „So kombinierst du Grau“ |
| 17 Outfitdetail | Ohne Palettenfarbe heißt die Farbharmonie „Dein eigener Mix“; der Satz über die Palette fällt weg | I1 | #150 · **in Figma nachgezogen (25.12.2026), nur als Komponente** `HarmonyCard`, auf keinem Screen |
| 14 Angaben | Neue Zeile „Details“ unter „Kategorie“ mit „Optional“ oder z. B. „Pullover · Rollkragen“ | I3 | #151 · **in Figma nachgezogen (25.12.2026)** |
| 14 Angaben, neues Sheet „Details“ | Chip-Gruppen Art, Ausschnitt, Ärmel und Länge, nur was zur Kategorie passt; „Vorgeschlagen“ neben der Überschrift, wenn der Wert aus dem Namen oder Foto kommt | I3, I4 | #151 · **in Figma nachgezogen (25.12.2026):** Screen 14.1 |
| 10 Kleiderschrank | Filter „Art“ vor „Farbe“ und „Saison“, solange eine Kategorie gewählt ist | I3 | #151 · **in Figma nachgezogen (25.12.2026):** Screen 10c; auf 10b am 28.12.2026 |
| 16 Detail | Zeile mit den angegebenen Details unter Marke, Größe und Kategorie | I3 | #151 · **in Figma nachgezogen (25.12.2026)** |
| 07 Heute, 08, 09, 17, 18, 19 | Zum Outfit gehört höchstens ein Accessoire. Im Flat-Lay liegt es unter den Schuhen, mit Jacke und Oberteil unter der Jacke | I6 | #152 · **in Figma nachgezogen (25.12.2026)** auf 07, 09, 09a und 17 (braune Tasche). 08, 18 und 19 sind nicht geändert: Auf 08 und 19 ist im älteren Foto ein Schal zu sehen, auf 18 kein Accessoire |
| 17 Outfitdetail | Neue Textaktion „Ohne Accessoire“ unter den Teilen, danach „Mit Accessoire“ | I7 | #152 · **in Figma nachgezogen (25.12.2026):** 17 und 17.1 |
| 10a Leer | Zusätzlicher Satz „Ab 3 Teilen schlägt Vestire dir Outfits vor.“ (K-06) | – | #153 · **in Figma nachgezogen (25.12.2026)** |
| 13–15 | Bei mehreren Fotos zählt der Titel mit („Freistellen · 2 von 8“); „Überspringen“ als letzte Taste, „Nächstes Foto (2 von 8)“ auf 15, vor dem Schließen „Noch 5 Fotos offen“ | I9 | #153 · **in Figma nachgezogen (25.12.2026):** Screens 13.1, 13c und 15.1; 14.3 am 28.12.2026 |
| Neuer Screen „Das Foto lässt sich nicht laden.“ | Aufbau wie 13a, mit „Nächstes Foto“ und „Erneut versuchen“ | I10 | #153 · **in Figma nachgezogen (25.12.2026):** Screen 13b |
| Tab-Leiste | Reihenfolge Kleiderschrank · Heute · Entdecken · Profil statt Heute · Kleiderschrank · …; die App öffnet mit dem Kleiderschrank, auch nach dem Onboarding | I11 | #153 · **in Figma nachgezogen (25.12.2026)** |

## Beim Vergleich behoben

| Screen | Unbeabsichtigte Abweichung | Jetzt |
|---|---|---|
| 22, 23, 24, Wetter, Farbprofil | Titel der Leiste schwarz und fett, Inhalt schien durch | Kleiner grauer Titel auf deckender Leiste wie in Figma |
| Heute, Kleiderschrank, Entdecken, Profil | Inhalt lief beim Scrollen durch die Uhrzeit | Statusleiste in Seitenfarbe |
| 03 Farben | „… mit den Kleidern, die du schon hast“ | Text aus Figma: „… mit den Kleidungsstücken, die du bereits hast“ |
| 07a ohne Wetter | „Die Vorschläge achten gerade nur auf das Wetter“, obwohl kein Wetter da war | „Damit passen die Vorschläge auch zu deinen Farben.“ |

## Screenshots der App

Übersichten in `docs/screenshots/beleg/screens/`, aufgenommen im Simulator mit Beispielteilen ohne Fotos. „Testporträt verwenden“, „Beispieldaten laden“, „Beispielfoto verwenden“, „Komponenten“ und „Onboarding zeigen (Debug)“ gibt es nur in Entwicklungs-Builds.

| Bereich | Hell | Dunkel |
|---|---|---|
| Onboarding 01–06a | ![Onboarding 01–06a, hell](../screenshots/beleg/screens/onboarding-hell.jpg) | ![Onboarding 01–06a, dunkel](../screenshots/beleg/screens/onboarding-dunkel.jpg) |
| Heute und Kleiderschrank 07–17 | ![Heute und Kleiderschrank 07–17, hell](../screenshots/beleg/screens/heute-kleiderschrank-hell.jpg) | ![Heute und Kleiderschrank 07–17, dunkel](../screenshots/beleg/screens/heute-kleiderschrank-dunkel.jpg) |
| Entdecken, Statistik, Profil 18–24a | ![Entdecken, Statistik, Profil 18–24a, hell](../screenshots/beleg/screens/entdecken-profil-hell.jpg) | ![Entdecken, Statistik, Profil 18–24a, dunkel](../screenshots/beleg/screens/entdecken-profil-dunkel.jpg) |
