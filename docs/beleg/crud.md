# Anlegen, Anzeigen, Bearbeiten, Löschen (P2)

Stand: 17.12.2026. Datenobjekt: Kleidungsstück (`ClothingItem`).

| Schritt | Wo in der App | Code |
|---|---|---|
| Anlegen | Kleiderschrank → „Teil hinzufügen“: per Foto oder „Manuell hinzufügen“; rückgängig über „Rückgängig“ direkt danach | `AddItemModel.save` |
| Anzeigen | Kleiderschrank (Suche, Filter), Kleidungsdetail, Outfitdetail, Heute, Entdecken, Statistik | `@Query` je Seite |
| Bearbeiten | Kleidungsdetail → „Bearbeiten“ | `WardrobeStore.update` |
| Archivieren | Kleidungsdetail → „Teil archivieren“, mit Rückfrage und „Rückgängig“ (Entscheidung R1) | `ModelContext.archive` |
| Wiederherstellen | Kleiderschrank → „…“ → Archiv | `WardrobeStore.restore` |
| Löschen | Archiv → „…“ am Teil → „Endgültig löschen“, mit Rückfrage; löscht auch das Foto (Entscheidung R2) | `WardrobeStore.delete` |

Gelöscht wird nur aus dem Archiv. So braucht es immer zwei Schritte, bis ein Teil und sein Foto weg sind.

## Bearbeitbare Felder

| Feld | Bearbeitbar | Prüfung |
|---|---|---|
| Name | ja | Pflicht, Länge |
| Kategorie | ja | Pflicht |
| Hauptfarbe | ja | Auswahl aus Farbfamilien |
| Marke, Größe | ja | optional, Länge |
| Saison | ja | mindestens eine |
| Foto | hinzufügen, ersetzen und entfernen („Foto entfernen“ mit Rückfrage; danach zeigt das Teil seine Farbfläche) | – |

Nicht bearbeitbar sind die Werte, die die App selbst setzt: `id`, `createdAt`, `archivedAt`. Ein entferntes oder ersetztes Foto wird erst beim Speichern von der Festplatte gelöscht; „Abbrechen“ behält es. Die Prüfregeln stehen in `zustaende-und-validierung.md`.

## Wo eine Änderung sichtbar wird

Alle Seiten lesen dieselbe lokale Datenbank über `@Query`. Es gibt keine Kopien, die veralten können.

| Änderung | Kleiderschrank | Kleidungsdetail | Heute | Outfitdetail | Statistik |
|---|---|---|---|---|---|
| Angelegt | neue Kachel, Anzahl | öffnet sich | kann vorgeschlagen werden | – | Gesamtzahl |
| Bearbeitet | Name, Kategorie, Bild | alle Felder | Name in der Outfit-Karte | Name, Kategorie | Name und Bild |
| Archiviert | verschwindet | schließt sich | nicht mehr in neuen Vorschlägen | bleibt in getragenen Outfits | zählt nicht mehr zur Garderobe |
| Wiederhergestellt | wieder da | wieder da | wieder in Vorschlägen | – | zählt wieder |
| Gelöscht | verschwindet | „Dieses Teil gibt es nicht mehr.“ | fehlt auch im heute getragenen Outfit | fehlt | zählt nicht mehr; Trageeinträge bleiben |

## Gefunden und behoben

**Absturz:** War ein Teil auf Heute geöffnet und wurde es gleichzeitig im Archiv endgültig gelöscht, beendete sich die App, weil die offene Seite Werte des gelöschten Teils las. Jetzt prüft die Seite vorher `ClothingItem.isGone` und zeigt „Dieses Teil gibt es nicht mehr.“ Dieselbe Prüfung schützt den Hinweis „Archiviert · Rückgängig“.

## Tests

- `WardrobeUITests.testFullItemCycle`: anlegen → anzeigen → alle Felder samt Foto bearbeiten → im Outfitdetail, auf Heute und in der Statistik prüfen → archivieren → wiederherstellen → endgültig löschen.
- `WardrobeUITests.testDeleteItemThatIsOpenOnHeute`: der behobene Absturz.
- `WardrobeStoreTests`: Speichern, Foto ersetzen und entfernen, Wiederherstellen und Löschen samt Datei.
- `WardrobeUITests.testRemovePhoto`: Foto entfernen, Rückfrage einmal abbrechen, dann bestätigen → Kachel zeigt die Farbfläche.
- `JourneyUITests.testCriticalJourney` bleibt der End-to-End-Test der kritischen Journey; er legt Teile an und löscht am Ende alle Daten.
