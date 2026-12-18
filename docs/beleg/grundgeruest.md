# Grundgerüst (D2)

Stand: 18.12.2026, Commit `45afe62` (Tag `v1.0.0-rc1`). Zeilenangaben beziehen sich auf diesen Stand.

## Projektstruktur

```text
vestire/
├── Vestire/                    App-Target: nur Screens und ihre Modelle
│   ├── App/                    Start, Datenbank öffnen, Tabs, Fehlerscreens beim Öffnen und Löschen
│   ├── Features/               je Bereich ein Ordner: Onboarding, Heute, Kleiderschrank, Entdecken, Profil, Shared
│   └── Resources/              Assets, Datenschutz-Manifest (PrivacyInfo.xcprivacy), Beispieldaten nur für DEBUG
├── Packages/
│   ├── DesignSystem/           Tokens (Farben, Schrift, Abstände) und Komponenten wie VButton, VCard, VShareCard
│   ├── VestireCore/            SwiftData-Modelle, OutfitEngine, Regeln, Validierung; importiert kein anderes Paket
│   └── VestireServices/        Gerät und Netz: Stores, Bilder, Vision, Wetter, Kalender, Löschen
├── VestireUITests/             XCUITests je Bereich, Bedienungshilfen-Prüfungen, Support/ mit Testhelfern
├── docs/
│   ├── beleg/                  Nachweise für den Beleg (dieses Dokument und die übrigen)
│   ├── figma-reference/        exportierte Figma-Screens zum Vergleich
│   ├── screenshots/            Bildschirmfotos je Issue und für den Beleg
│   └── *.md                    Anforderungen, Design-Spezifikation, Design-QA, Status, Zeitplan
├── scripts/                    bootstrap.sh (Projekt erzeugen), testmatrix.py, Issue- und Testbild-Skripte
├── Config/                     Base.xcconfig; Local.xcconfig mit der eigenen Team-ID (nicht eingecheckt)
├── .github/                    Workflows ci.yml und ui-tests.yml, PR- und Issue-Vorlagen, CODEOWNERS
└── project.yml                 XcodeGen-Beschreibung; daraus entsteht Vestire.xcodeproj (nicht eingecheckt)
```

Die Pakete sind lokale Swift Packages (`project.yml`, `packages:`). Abhängigkeiten zwischen ihnen: [architektur.md](architektur.md).

## Navigation

- **Start:** `VestireApp` öffnet die Datenbank über `AppSession`; scheitert das, erscheint `StoreFailedView` (`Vestire/App/VestireApp.swift:28`).
- **Erster Start:** `RootView` zeigt das Onboarding, bis es abgeschlossen oder geschlossen ist (`@AppStorage(AppDefaults.onboardingKey)`, `Vestire/App/RootView.swift:8`, `:25`), danach die Tabs.
- **Tabs:** `RootTabView` mit Heute, Kleiderschrank, Entdecken, Profil (`Vestire/App/RootTabView.swift:17–27`). Jeder Tab hat seinen eigenen `NavigationStack`.
- **Gemeinsame Ziele:** Kleidungsdetail, Outfitdetail, Andere Outfits und Archiv sind in `DetailRoute` zusammengefasst und von Heute, Kleiderschrank und Entdecken aus erreichbar (`Vestire/Features/Shared/DetailRoute.swift:6–32`).
- **Abläufe als Sheet oder Vollbild:** Teil hinzufügen (Sheet), Farbanalyse (Vollbild), „Gut angezogen.“ (Vollbild), „Warum dieses Outfit?“ und „Outfit teilen“ (Sheet).

Alle Screens und Übergänge: Navigationskarte unter P1 in [pflichtanforderungen.md](pflichtanforderungen.md).

## Durchstich: Kleidungsstück anlegen

Der Weg eines neuen Teils von der Taste bis in die Datenbank, hier „Manuell hinzufügen“; mit Foto kommen Freistellen und Bilddatei dazu.

| Schicht | Was passiert | Datei:Zeile |
|---|---|---|
| View (Einstieg) | „Teil hinzufügen“ setzt `addStart`, das Sheet zeigt `AddItemFlowView` | `Vestire/Features/Kleiderschrank/KleiderschrankView.swift:55`, `:73–74` |
| View-Modell anlegen | `AddItemFlowView` erzeugt ein `AddItemModel` (`@Observable`) | `Vestire/Features/Kleiderschrank/AddItem/AddItemFlowView.swift:26`, `AddItemModel.swift:14–15` |
| View (Formular) | Nach der Auswahl öffnet sich das Formular „Fast im Schrank.“ | `AddItemFlowView.swift:81–82` |
| Validierung | `canSave` und `invalidFields` fragen die Regeln in VestireCore; „Teil speichern“ ist bis dahin deaktiviert | `AddItemModel.swift:308–313`, `AddItemDetailsView.swift:78`; Regeln in `Packages/VestireCore/Sources/VestireCore/Wardrobe/ItemValidation.swift:25–63` |
| Speichern auslösen | „Teil speichern“ ruft `model.save(in: modelContext)` | `AddItemDetailsView.swift:69–74` |
| View-Modell speichert | Foto (falls vorhanden) über `ImageStore`, dann `ClothingItem` anlegen, `context.insert`, `context.save()`; bei Fehler wird das Foto wieder gelöscht | `AddItemModel.swift:340–390` |
| Bilddatei | `ImageStore.save` schreibt die Datei mit `completeFileProtection`; SwiftData speichert nur den Dateinamen | `Packages/VestireServices/Sources/VestireServices/ImageStore.swift:25–29` |
| Modell | `@Model ClothingItem` mit Name, Kategorie, Farbe, Saisons, Dateiname | `Packages/VestireCore/Sources/VestireCore/Models/ClothingItem.swift:6–25` |
| Datenbank | Ein `ModelContainer` für `VestireSchema.models`, an die Views übergeben | `Vestire/App/AppSession.swift:25–30`, `Vestire/App/VestireApp.swift:18` |
| Anzeige | `@Query` im Kleiderschrank zeigt das neue Teil sofort | `KleiderschrankView.swift:15` |
| Ändern und Löschen | über `WardrobeStore` (Services): neue Datei schreiben, speichern, alte Datei löschen | `Packages/VestireServices/Sources/VestireServices/WardrobeStore.swift:59–103` |

**Tests dieses Durchstichs**

- Unit: `ItemValidationTests` (5 Tests zu Name, Kategorie, Saisons, Marke und Größe, Zusammenfassung), `ImageStoreTests` „Saves and loads the same bytes“, `PersistenceTests` „Items, outfits and wear logs are still there after recreating the container“, `WardrobeStoreTests` (Ändern, Foto ersetzen, Wiederherstellen, Löschen).
- UI: `WardrobeUITests.testAddItemManually` (`VestireUITests/WardrobeUITests.swift:10–37`): Speichern ist ohne Name und Kategorie deaktiviert, nach dem Speichern steht das Teil im Kleiderschrank und ist nach einem Neustart noch da. `WardrobeUITests.testFullItemCycle` geht den ganzen Weg bis zum Löschen ([crud.md](crud.md)).
