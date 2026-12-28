# Barrierefreiheit (V2)

Stand: 17.12.2026, Zahl der Tests vom 28.12.2026. Anforderung Q-01 in `docs/anforderungen.md`.

## Was geprüft wurde

`AccessibilityUITests` ruft auf jedem Hauptscreen `XCUIApplication.performAccessibilityAudit` auf, scrollt bis zum Seitenende und prüft jeden Abschnitt. Geprüft werden Beschriftungen und Rollen, Tippflächen, Kontrast und Dynamic Type; bei größter Schrift nur Beschriftungen, Rollen und Tippflächen (Gründe unter „Bewusste Ausnahmen“).

| Darstellung | Wie | Umfang |
|---|---|---|
| Hell und Dunkel | `AccessibilityUITests` | 11 Tests, jede Seite in beiden Darstellungen |
| Größte Schrift (AX5) | `AccessibilityLargeTextUITests` | dieselben 11 Tests, nur Hell: Farben hängen nicht von der Schriftgröße ab |
| „Kontrast erhöhen“ | `AccessibilityUITests` auf einem Simulator mit `simctl ui … increase_contrast enabled` | 11 Tests, Hell und Dunkel |

Auf GitHub laufen alle drei jede Nacht (`.github/workflows/ui-tests.yml`, Teile `features`, `audit`, `audit-contrast`).

## Befunde

Schweregrad: **hoch** = Inhalt geht verloren oder ist nicht bedienbar, **mittel** = schwer lesbar, **niedrig** = störend.

| Befund | Schweregrad | Status | Beleg |
|---|---|---|---|
| In großen Titeln waren die Unterlängen abgeschnitten („Mehr **g**etra**g**en.“). Die Zeilenhöhe aus Figma (38 pt) ist für 34 pt SF Pro zu klein; nötig sind 40,04 pt | mittel | behoben: 41 pt (große Zahl: 57 statt 56 pt) | `VFont.screenTitle`; Test `TypographyTests.lineFitsTheFont` |
| Namen und Angaben im Kleiderschrank wurden bei größerer Schrift nach einer Zeile abgeschnitten | hoch | behoben: ab der ersten Stufe über „Standard“ ohne Zeilengrenze | `ClothingTile.swift` |
| Werte in Listenzeilen (Profil, Datenschutz) hatten dieselbe Grenze bis zu den Bedienungshilfen-Größen | hoch | behoben | `VListRow.swift` |
| Auf Heute, Kleiderschrank, Entdecken und Profil lief der Inhalt beim Scrollen durch Uhrzeit und Akku | mittel | behoben: Statusleiste in Seitenfarbe | `vHidesNavigationBar`; `heute-2.jpg` |
| Auf Datenschutz, Kalender, Erscheinungsbild, Wetter und Farbprofil schien der Inhalt durch den Titel der Leiste | mittel | behoben: deckende Leiste wie auf den anderen Detailseiten | `vBarTitle`; `erscheinungsbild-2.jpg` |
| Titel, Tasten und Chips wachsen nur bis zu einer Obergrenze | niedrig | bekannt, Absicht: lange deutsche Wörter würden sonst mitten im Wort umbrechen. Lesetexte haben keine Grenze | `TypographyTests.limits`, `readingTextHasNoLimit` |
| Symbole in Hinweisen und Listen bleiben bei großer Schrift klein | niedrig | bekannt. Sie wiederholen nur den Text daneben und sind für VoiceOver ausgeblendet | Screenshots unten |

## Bewusste Ausnahmen im Audit

| Ausnahme | Grund |
|---|---|
| Dynamic Type „partially unsupported“ | Das sind die Obergrenzen aus der Tabelle oben. Texte mit fester Größe werden weiter gemeldet |
| Kontrast: Der Screenshot entscheidet | iOS meldet vereinzelt Texte, die in Ordnung sind. Der Test misst dann Text- und Hintergrundfarbe in den Pixeln und verlangt 4,5 : 1 |
| Kontrast: „Marine Strickpullover“ | Gemessen wird das dunkelblaue Bild des Teils statt seines Namens. Die Farbe gehört zum Kleidungsstück |
| Kontrast hinter Leisten und außerhalb des Bildschirms | Verdeckter Text hat keine messbaren Pixel. Er zählt, sobald er beim Weiterscrollen sichtbar wird |
| `.textClipped` läuft nicht dauerhaft mit | Einmal auf allen Seiten in Hell und Dunkel ausgeführt und jeden Befund angesehen: Die abgeschnittenen Titel und Listenwerte waren echt und sind behoben. Übrig bleiben Texte in halbhohen Sheets (iOS zeichnet sie mit 96 %), Textfelder und einzeilige Texte, die ganz zu sehen sind. Bei größter Schrift bricht die Prüfung mit einer Zeitüberschreitung ab |
| Kontrast bei größter Schrift | Farben hängen nicht von der Schriftgröße ab und sind bei normaler Schrift in Hell, Dunkel und mit erhöhtem Kontrast gemessen. Auf Heute lief die Prüfung bei größter Schrift in 3 von 6 Versuchen in die Zeitgrenze von iOS (15 s) |
| `.dynamicType` bei größter Schrift | Die Prüfung ändert kurz die Schriftgröße; lange Listen verlieren dadurch ihre Position. Bei normaler Schrift läuft sie |

## VoiceOver: kritische Journey

Den Screenreader selbst gibt es im Simulator nicht. Geprüft wurde deshalb, was die App an VoiceOver übergibt: Reihenfolge, Beschriftung, Wert und Zustand aller Elemente, ausgelesen aus dem Baum der Bedienungshilfen (größte Teile der Journey, 14 Seiten).

| Schritt | Ergebnis |
|---|---|
| Onboarding 01–03a | Zuerst Leiste („Zurück“, „Dein Start, Schritt 2 von 6“, „Einführung schließen“), dann Titel, Text und Tasten. „Weiter“ ist inaktiv, bis eine Antwort gewählt ist |
| Leerer Kleiderschrank, Teil hinzufügen, Angaben | Jede Zeile nennt Name und Wert („Hauptfarbe, Grau“). Unter den Angaben steht, was zum Speichern fehlt. Bei mehreren Fotos sagt VoiceOver bei jedem an, welches dran ist („Foto 2 von 8“) |
| Heute | Das Outfit ist ein Element mit allen Teilen („Leicht durch deinen Tag, 3 Teile: …“). Das Datum wird normal gelesen, nicht buchstabiert |
| Warum dieses Outfit? | Jeder Grund ist ein Element mit einem ganzen Satz |
| Angezogen | Titel, Text, Outfit, Trageverlauf, dann „Zurück zu Heute“ und „Eintrag rückgängig machen“ |
| Kleiderschrank, Kleidungsdetail | Teile mit Kategorie und Trageanzahl. Farben haben Namen |
| Profil, Datenschutz | Einstellungen mit aktuellem Wert; beide Löschtasten sind eindeutig benannt |

Kein Bedienelement ohne Beschriftung, keine falsche Reihenfolge gefunden.

**Noch offen:** der Durchgang mit eingeschaltetem VoiceOver auf einem iPhone. Er steht in der Geräteliste in `docs/status.md`.

## Screenshots bei größter Schrift

In `docs/screenshots/beleg/a11y/`, aufgenommen im Simulator. Es wird gescrollt statt gekürzt; die Zahl am Ende des Dateinamens ist der Abschnitt der Seite.

| | | |
|---|---|---|
| ![angezogen-1](../screenshots/beleg/a11y/angezogen-1.jpg) | ![archivieren-1](../screenshots/beleg/a11y/archivieren-1.jpg) | ![datenschutz-2](../screenshots/beleg/a11y/datenschutz-2.jpg) |
| ![detail-1](../screenshots/beleg/a11y/detail-1.jpg) | ![entdecken-1](../screenshots/beleg/a11y/entdecken-1.jpg) | ![erscheinungsbild-2](../screenshots/beleg/a11y/erscheinungsbild-2.jpg) |
| ![erststart-1](../screenshots/beleg/a11y/erststart-1.jpg) | ![farbprofil-2](../screenshots/beleg/a11y/farbprofil-2.jpg) | ![fragebogen-1](../screenshots/beleg/a11y/fragebogen-1.jpg) |
| ![heute-1](../screenshots/beleg/a11y/heute-1.jpg) | ![heute-2](../screenshots/beleg/a11y/heute-2.jpg) | ![hinzufuegen-1](../screenshots/beleg/a11y/hinzufuegen-1.jpg) |
| ![kalender-2](../screenshots/beleg/a11y/kalender-2.jpg) | ![kleiderschrank-1](../screenshots/beleg/a11y/kleiderschrank-1.jpg) | ![kleiderschrank-2](../screenshots/beleg/a11y/kleiderschrank-2.jpg) |
| ![profil-1](../screenshots/beleg/a11y/profil-1.jpg) | ![statistik-2](../screenshots/beleg/a11y/statistik-2.jpg) | ![warum-1](../screenshots/beleg/a11y/warum-1.jpg) |
| ![willkommen-1](../screenshots/beleg/a11y/willkommen-1.jpg) | | |
