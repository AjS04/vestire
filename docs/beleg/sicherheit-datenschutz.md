# Sicherheit und Datenschutz (V2)

Stand: 17.12.2026. Jeder Punkt ist am Code geprüft; die Belege sind Dateien oder automatische Tests. Was je Gerätefunktion erhoben wird, steht in `datenerhebung.md`.

## Speicherung

| Prüfpunkt | Ergebnis | Beleg |
|---|---|---|
| Fotos der Kleidung sind geschützt | Erfüllt. Jede Datei wird mit `completeFileProtection` geschrieben, der strengsten Stufe: lesbar nur, solange das iPhone entsperrt ist | `ImageStore.save`; Test „Photos can only be read while the iPhone is unlocked“ |
| Die Datenbank ist geschützt | Erfüllt. `default.store` und die Nebendateien `-wal` und `-shm` bekommen ausdrücklich `completeUntilFirstUserAuthentication`: lesbar erst, nachdem das iPhone nach dem Einschalten einmal entsperrt wurde. Vorher verließ sich die App auf den Standard von iOS | `StorageLocations.protectStore`, aufgerufen in `AppData.makeContainer`; Test „The database and its side files are protected until the first unlock“ |
| Selfies werden nicht gespeichert | Erfüllt. Der Selfie-Code schreibt keine Datei | Test „The selfie code never writes a file“ |
| Fotos enthalten keinen Aufnahmeort | Erfüllt. Das Bild wird aus den Pixeln neu erzeugt | `CutoutService.encode`; Test `CutoutServiceTests.dropsLocation` |
| Einstellungen | Farbprofil, gelernte Kategorien, das Outfit und das Accessoire des Tages (Datum und IDs der Teile), Wetter-, Kalender- und Anzeigeeinstellungen liegen in den `UserDefaults` der App. Für diese Datei setzt die App keine eigene Schutzstufe | `AppDefaults.allKeys` |
| iOS-Backup | Die App schließt Kleiderschrank, Fotos und Farbprofil nicht vom Backup aus; das steht so in der App unter Datenschutz (Entscheidung R9a) | `PrivacyCopy.retention` |

## Löschen

| Prüfpunkt | Ergebnis | Beleg |
|---|---|---|
| „Alle App-Daten löschen“ entfernt alles | Erfüllt: Datenbank, Fotos, Caches, temporäre Dateien, Einstellungen und die Vorschaubilder, die iOS für den App-Umschalter anlegt | `DataEraser.eraseAll`; Test „folders are empty, defaults are cleared“, `PrivacyUITests.testDeleteAllData` |
| Nichts wird vergessen | Erfüllt. Ein Test liest den Quellcode und schlägt fehl, sobald ein neuer Schlüssel oder ein neuer Speicherort nicht beim Löschen angemeldet ist | `StorageRegistryTests` |
| Einzelnes Teil samt Foto löschen | Erfüllt | `WardrobeStore.delete`; `WardrobeStoreTests` |

## Protokolle

| Prüfpunkt | Ergebnis | Beleg |
|---|---|---|
| Keine persönlichen Daten in Logs | Erfüllt. Im Code gibt es keine einzige Protokollausgabe (`print`, `Logger`, `os_log`, `NSLog`, `dump`) | Test „Nothing is logged at all“ |
| **Behoben** | In Debug-Builds schrieb die Farbanalyse den ermittelten Farbtyp ins Protokoll. Die Zeile ist entfernt. Release-Builds waren nicht betroffen (`#if DEBUG`) | `OnboardingModel.swift` |

## Netzwerk

| Prüfpunkt | Ergebnis | Beleg |
|---|---|---|
| Nur der Wetterdienst wird angesprochen | Erfüllt. Einzige Adresse im Code ist `https://api.brightsky.dev` | Test „Only Bright Sky is called over the network“ |
| Was gesendet wird | Nur die auf eine Nachkommastelle gerundete Koordinate und der Zeitraum | Test „The weather request contains the rounded position and the time, nothing else“ |
| Ortssuche | Wer selbst nach einer Stadt sucht, schickt den Suchbegriff über die Kartendienste von iOS an Apple; das steht in der App | `LocationProvider.swift`; Test „Apple gets the search text of the city search …“ |
| Nur verschlüsselte Verbindungen | Erfüllt. Die Adresse beginnt mit `https`, App Transport Security ist nicht abgeschwächt (keine Ausnahmen in `project.yml`) | derselbe Test wie oben |
| Keine Cookies, kein Cache auf der Festplatte | Die Wetterabfrage nutzt `URLSessionConfiguration.ephemeral` | `BrightSkyClient.swift` |
| Keine Fremdbibliotheken, keine Analyse-Werkzeuge | Erfüllt (Entscheidung R10) | Test „No third-party packages (R10)“ |

## Datenschutz-Manifest

`Vestire/Resources/PrivacyInfo.xcprivacy` ist neu und im Release-Build enthalten. Der Test „The privacy manifest names exactly the APIs the code uses, and no tracking“ vergleicht es mit dem Code.

| Angabe | Wert | Grund |
|---|---|---|
| Tracking | nein, keine Tracking-Domains | Es gibt keinen Code dafür |
| API mit Begründungspflicht | `UserDefaults`, Grund CA92.1 | Nur die App selbst liest und schreibt diese Werte. Andere begründungspflichtige APIs nutzt der Code nicht |
| Erhobene Daten | ungefährer Standort, für die App-Funktion, nicht mit einer Person verknüpft, kein Tracking | Die gerundete Koordinate geht an Bright Sky. Wie lange der Dienst Anfragen aufbewahrt, ist uns nicht bekannt; deshalb ist sie vorsichtshalber als erhoben angegeben |

## Berechtigungen

Kamera, Standort und Kalender werden erst gefragt, nachdem die App den Zweck erklärt hat, und jede lässt sich ablehnen, ohne dass die App unbrauchbar wird. Einzelheiten und Tests: `datenerhebung.md`.

Der Kalender wird nur gelesen: Test „Only CalendarService uses EventKit, and it never writes“.

## Repository

| Prüfpunkt | Ergebnis | Beleg |
|---|---|---|
| Keine Geheimnisse in der Historie | Erfüllt. Die gesamte Git-Historie (alle Branches) wurde am 17.12.2026 nach Schlüsseln, Tokens, Passwörtern, privaten Schlüsseln und Zertifikatsdateien durchsucht: kein Treffer | Suche über `git log --all -p` |
| Persönliche Signatur-Daten | Nicht im Repository; `Config/Local.xcconfig` ist ausgeschlossen. `ABCDE12345` in `Base.xcconfig` ist ein Platzhalter | `.gitignore` |
| Zugangsdaten | Die App braucht keine: Bright Sky verlangt in unseren Anfragen keinen Schlüssel | `BrightSkyClient.swift` |

## Nicht geprüft

- Die Schutzstufen liest ein Test auf einem echten Mac zurück. Auf den virtuellen Macs von GitHub und im Simulator geht das nicht; dort prüft `PrivacyAuditTests.fileProtection` nur, dass der Code sie setzt. Ein Test auf einem gesperrten iPhone steht noch aus (Gerätetest).
- Ein externer Sicherheitstest hat nicht stattgefunden.
