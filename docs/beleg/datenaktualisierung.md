# Datenaktualisierung (D3)

Vestire lädt nur das Wetter aus dem Netz (Bright Sky / DWD). Kalender, Kleiderschrank und Farbprofil liegen auf dem Gerät und werden direkt gelesen. Das Outfit wird nie aufgehalten: Es steht sofort und wird angepasst, sobald das Wetter da ist.

Stand: 15.12.2026. Jede Regel ist mit der Stelle im Code angegeben.

## Wetter

### Zustände auf Heute

| Zustand | Wann | Anzeige in der Karte „Dein Tag“ | Code |
|---|---|---|---|
| Laden | Noch kein Wert bekannt, Anfrage läuft | „Wetter folgt“ – „Dein Outfit steht schon – das Wetter kommt gleich dazu.“ | `WeatherStatus.loading`; Text in `Vestire/Features/Heute/WeatherCard.swift` |
| Aktuell | Letzte Anfrage erfolgreich, Wert höchstens 3 Stunden alt | z. B. „18° · Trocken“, „Leichte Schichten reichen · Görlitz“ | `WeatherStatus.current` |
| **Veraltet** | Wert älter als 3 Stunden, **oder** die letzte Anfrage scheiterte, weil das iPhone offline ist | letzter Wert, darunter „Stand: 08:10 Uhr“ (bzw. „gestern, 18:00 Uhr“) und die Marke „veraltet“; nach einer gescheiterten Anfrage zusätzlich „Aktualisieren hat nicht geklappt: keine Verbindung.“ und „Erneut versuchen“ | Regel: `WeatherFreshness.isOutdated` und `WeatherStatus.isOutdated(now:)` in `Packages/VestireServices/Sources/VestireServices/Weather/WeatherFreshness.swift`; Anzeige: `WeatherCard` (`stand`, `VPill("veraltet")`) |
| Fehler | Kein brauchbarer Wert gespeichert und die Anfrage scheiterte | „Wetter nicht verfügbar“ mit Grund, z. B. „Keine Verbindung. Dein Outfit funktioniert trotzdem.“ und „Erneut versuchen“ | `WeatherStatus.unavailable`; Texte in `WeatherError.hint` (`WeatherCard.swift`) |
| Kein Ort | Standort nicht erlaubt oder nicht gefunden | „Standort nicht erlaubt. Im Profil kannst du einen Ort wählen.“ – ohne „Erneut versuchen“, weil ein neuer Versuch nichts ändert | `WeatherStatus.unavailable(.locationDenied / .locationUnavailable)` |
| Aus | Wetter im Profil ausgeschaltet | „Wetter aus“ – „Vorschläge ohne Wetter. Einschalten kannst du es im Profil.“ | `WeatherStatus.off` |

Nach einer gescheiterten Anfrage mit einem Wert jünger als 3 Stunden und einem anderen Grund als „offline“ (z. B. Zeitüberschreitung) zeigt die Karte „Stand: …“ und den Grund, aber nicht „veraltet“.

### Wann geladen wird

| Anlass | Regel | Code |
|---|---|---|
| App-Start | Sofort der gespeicherte Wert (ohne Netz), dann eine Anfrage, weil in dieser Sitzung noch keine erfolgreich war | `WeatherModel.init` → `WeatherService.initialStatus()`; `HeuteView.onAppear` → `WeatherModel.refreshIfNeeded()` |
| Rückkehr in den Vordergrund und erneutes Öffnen von Heute | Neue Anfrage nur, wenn die letzte **erfolgreiche** Anfrage mindestens **30 Minuten** her ist (oder es noch keine gab) | `WeatherFreshness.shouldRefresh(lastSuccess:now:)`; aufgerufen aus `RootTabView` (`scenePhase == .active`) und `HeuteView.onAppear` über `WeatherModel.refreshIfNeeded()` |
| Pull-to-Refresh auf Heute | Immer eine neue Anfrage (lädt auch die heutigen Termine neu) | `.refreshable` in `Vestire/Features/Heute/HeuteView.swift` → `WeatherModel.refresh()` |
| „Erneut versuchen“ | Immer eine neue Anfrage | `WeatherCard(onRetry:)` → `WeatherModel.refresh()` |
| Ort oder Schalter im Profil geändert, Standortfreigabe geändert, „Meinen Alltag verbinden“ | Immer eine neue Anfrage | `WeatherModel.update`, `refreshIfNeeded` (Freigabe geändert), `connect()` |

Läuft bereits eine Anfrage, startet `refreshIfNeeded` keine zweite. Eine Anfrage bricht nach 8 Sekunden ab (`BrightSkyClient`, `timeout: 8`).

### Zwischenspeicher

| Frage | Antwort | Code |
|---|---|---|
| Was | Nur der letzte erfolgreiche Wert: Temperatur, Regen ja/nein, Schnee ja/nein, Beginn des Regens heute, Messzeit, Stationsname, dazu ein Schlüssel für den Ort | `WeatherStore.cache` / `CachedSnapshot` in `Weather/WeatherSettings.swift` |
| Wo | `UserDefaults` der App, Schlüssel `weather.lastSnapshot` | `WeatherStore.cacheKey` |
| Wann verwendet | Nur für denselben Ort und höchstens 24 Stunden nach der Messung; ältere Werte werden nicht gezeigt | `WeatherService.usableCache`, `WeatherService.maxStaleAge` |
| Wann gelöscht | Bei „Alle App-Daten löschen“ (Schlüssel ist in `AppDefaults.allKeys`); eine laufende Anfrage wird vorher beendet, damit danach nichts mehr gespeichert wird | `Privacy/AppDefaults.swift`, `DataEraser`, `WeatherModel.stop()` |

### Tests

- Unit-Tests mit eingesetzter Uhr: `WeatherFreshnessTests` in `Packages/VestireServices/Tests/VestireServicesTests/WeatherTests.swift` (Grenze 3 Stunden, offline, jeder Zustand, Grenze 30 Minuten, Wert von vor 4 Stunden beim Start, Cache in „Alle App-Daten löschen“), dazu die bestehenden `WeatherServiceTests` (Cache je Ort, höchstens 24 Stunden).
- UI-Test: `HeuteUITests.testStaleAndMissingWeather` startet mit einem 4 Stunden alten Wert nach gescheiterter Anfrage (`-uitest-weather-stale`) und ohne Wert (`-uitest-weather-offline`) und prüft Anzeige, „Erneut versuchen“ und dass das Outfit trotzdem erscheint.

## Kalender

Termine werden nicht gespeichert. Heute liest sie bei jedem Öffnen, bei der Rückkehr in den Vordergrund und beim Pull-to-Refresh neu aus den ausgewählten Kalendern (`CalendarModel.refresh()`; Aufrufe in `HeuteView`).

## Tageswechsel

Um Mitternacht (auch bei geöffneter App) und bei der Rückkehr in den Vordergrund setzt Heute den Tag neu, damit ein gestern gewähltes, getragenes oder vorgeschlagenes Outfit nicht stehen bleibt (`TodayModel.refreshDay()`, `.NSCalendarDayChanged` in `HeuteView`).
