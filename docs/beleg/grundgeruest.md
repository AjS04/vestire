# Grundgerüst (D2)

Stand: 24.12.2026, Commit `10a6e5f`. Zeilenangaben beziehen sich auf diesen Stand.

## Projektstruktur

```text
vestire/
├── Vestire/                    App-Target: nur Screens und ihre View-Models
│   ├── App/                    Start, Datenbank öffnen, Tabs, Fehlerscreens beim Öffnen und Löschen
│   ├── Features/               je Bereich ein Ordner: Onboarding, Heute, Kleiderschrank, Entdecken, Profil, Shared
│   └── Resources/              Assets, Datenschutz-Manifest (PrivacyInfo.xcprivacy), Beispieldaten nur für DEBUG
├── Packages/
│   ├── DesignSystem/           Tokens (Farben, Schrift, Abstände) und Komponenten wie VButton, VCard, VShareCard
│   ├── VestireCore/            SwiftData-Modelle, OutfitEngine, Regeln, Validierung; importiert kein anderes Paket
│   └── VestireServices/        Repository, Gerät und Netz: Stores, Bilder, Vision, Wetter, Kalender, Löschen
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

- **Start:** `VestireApp` öffnet die Datenbank über `AppSession`; scheitert das, erscheint `StoreFailedView` (`Vestire/App/VestireApp.swift:23`).
- **Erster Start:** `RootView` zeigt das Onboarding, bis es abgeschlossen oder geschlossen ist (`@AppStorage(AppDefaults.onboardingKey)`, `Vestire/App/RootView.swift:8`, `:25`), danach die Tabs.
- **Tabs:** `RootTabView` mit Kleiderschrank, Heute, Entdecken, Profil (`Vestire/App/RootTabView.swift:18–29`). Jeder Tab hat seinen eigenen `NavigationStack`.
- **Gemeinsame Ziele:** Kleidungsdetail, Outfitdetail, Andere Outfits und Archiv sind in `DetailRoute` zusammengefasst und von Heute, Kleiderschrank und Entdecken aus erreichbar (`Vestire/Features/Shared/DetailRoute.swift:6–34`).
- **Abläufe als Sheet oder Vollbild:** Teil hinzufügen (Sheet), Farbanalyse (Vollbild), „Gut angezogen.“ (Vollbild), „Warum dieses Outfit?“ und „Outfit teilen“ (Sheet).

Alle Screens und Übergänge: Navigationskarte unter P1 in [pflichtanforderungen.md](pflichtanforderungen.md).

## Durchstich: Kleidungsstück anlegen

Der Weg eines neuen Teils von der Taste bis in die Datenbank, hier „Manuell hinzufügen“; mit Foto kommen Freistellen und Bilddatei dazu.

| Schicht | Was passiert | Datei:Zeile |
|---|---|---|
| View (Einstieg) | „Teil hinzufügen“ setzt `addStart`, das Sheet zeigt `AddItemFlowView` und reicht das Repository weiter | `Vestire/Features/Kleiderschrank/KleiderschrankView.swift:39`, `:58–59` |
| View-Model anlegen | `AddItemFlowView` erzeugt ein `AddItemModel` (`@Observable`) mit dem `WardrobeRepository` | `Vestire/Features/Kleiderschrank/AddItem/AddItemFlowView.swift:27–29`, `AddItemModel.swift:13–14`, `:80` |
| View (Formular) | Nach der Auswahl öffnet sich das Formular „Fast im Schrank.“ | `AddItemFlowView.swift:86–87`, manuell `:46` |
| Validierung | `canSave` und `invalidFields` fragen die Regeln in VestireCore; „Teil speichern“ ist bis dahin deaktiviert | `AddItemModel.swift:329–335`, `AddItemDetailsView.swift:79`; Regeln in `Packages/VestireCore/Sources/VestireCore/Wardrobe/ItemValidation.swift:25–63` |
| Speichern auslösen | „Teil speichern“ ruft `model.save()` | `AddItemDetailsView.swift:70–78` |
| View-Model | bereitet das Foto vor, ruft `wardrobe.add(details, photo:)` und übersetzt Fehler in Meldungen | `AddItemModel.swift:375–415` |
| Repository | `LiveWardrobeRepository.add` legt das Teil über `WardrobeStore` an und liest danach die Listen neu | `Packages/VestireServices/Sources/VestireServices/LiveWardrobeRepository.swift:38–42` |
| Store | `WardrobeStore.add` schreibt erst die Bilddatei, dann das `ClothingItem`; schlägt das Speichern fehl, wird beides zurückgenommen | `Packages/VestireServices/Sources/VestireServices/WardrobeStore.swift:59–83` |
| Bilddatei | `ImageStore.save` schreibt die Datei mit `completeFileProtection`; SwiftData speichert nur den Dateinamen | `Packages/VestireServices/Sources/VestireServices/ImageStore.swift:25–29` |
| Modell | `@Model ClothingItem` mit Name, Kategorie, Farbe, Saisons, Dateiname | `Packages/VestireCore/Sources/VestireCore/Models/ClothingItem.swift:6–25` |
| Datenbank | Ein `ModelContainer` für `VestireSchema.models`; nur das Repository bekommt ihn | `Vestire/App/AppSession.swift:16–33` |
| Anzeige | `KleiderschrankModel.items` liest `wardrobe.activeItems`; das neue Teil erscheint sofort | `Vestire/Features/Kleiderschrank/KleiderschrankModel.swift:26`, `KleiderschrankView.swift:174` |
| Ändern und Löschen | gleicher Weg: `wardrobe.update` und `wardrobe.delete`, dahinter `WardrobeStore`: neue Datei schreiben, speichern, alte Datei löschen | `LiveWardrobeRepository.swift:45–66`, `WardrobeStore.swift:88–161` |

**Tests dieses Durchstichs**

- Unit: `ItemValidationTests` (5 Tests zu Name, Kategorie, Saisons, Marke und Größe, Zusammenfassung), `ImageStoreTests` „Saves and loads the same bytes“, `PersistenceTests` „Items, outfits and wear logs are still there after recreating the container“, `WardrobeStoreTests` (Ändern, Foto ersetzen, Wiederherstellen, Löschen), `WardrobeRepositoryTests` (jede Operation in beiden Versionen, Neustart, fehlgeschlagenes Speichern), `ArchitectureTests` (kein Bildschirm greift direkt auf die Datenbank zu).
- UI: `WardrobeUITests.testAddItemManually` (`VestireUITests/WardrobeUITests.swift:10–37`): Speichern ist ohne Name und Kategorie deaktiviert, nach dem Speichern steht das Teil im Kleiderschrank und ist nach einem Neustart noch da. `WardrobeUITests.testFullItemCycle` geht den ganzen Weg bis zum Löschen ([crud.md](crud.md)).
