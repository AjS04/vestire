import XCTest

/// Statistik (E-02, E-03).
@MainActor
final class StatistikUITests: XCTestCase {
    private let vestire = VestireApp()

    override func setUp() async throws {
        continueAfterFailure = false
        vestire.allowSecondTap(in: name)
    }

    /// The empty state counts the entries; after the third one the statistics appear.
    func testEmptyStateThenStatistics() {
        vestire.launch(.reset, .samples)
        vestire.skipOnboarding()
        openFromProfil()
        vestire.see("Noch keine Statistik.")
        vestire.see("0 von 3 Einträgen")

        // 1: today's outfit
        vestire.tap("Zum heutigen Outfit", inContent: true)
        vestire.tap("Anziehen")
        vestire.see("Gut angezogen.")
        vestire.tap("Zurück zu Heute")
        vestire.tap("Profil")
        vestire.see("1 von 3 Einträgen")

        // 2 and 3: single items that are never part of today's outfit: no jackets at 18 °C
        vestire.tap("Kleiderschrank")
        wearSingle("Wollmantel, Jacke")
        vestire.tap("Profil")
        vestire.see("2 von 3 Einträgen")
        vestire.tap("Kleiderschrank")
        wearSingle("Regenjacke, Jacke")
        vestire.tap("Profil")
        vestire.see("deiner Garderobe getragen")
        vestire.dontSee("Noch keine Statistik.")
        vestire.see("3, Trageeinträge")
    }

    /// Entdecken → Statistik → "Neu kombinieren" → an outfit with that item on Heute.
    func testStatisticsAndCombineAgain() {
        vestire.launch(.reset, .samples, .month)
        vestire.skipOnboarding()
        vestire.tap("Entdecken")
        vestire.tap("Deine Statistik", inContent: true)
        vestire.see("58")
        vestire.see("7 von 12 Teilen")
        vestire.see("Dein meistgetragenes Teil")
        let chart = vestire.element("Getragen im Verlauf")
        XCTAssertEqual(
            chart.value as? String,
            "Woche 1: 3 Einträge, Woche 2: 4 Einträge, Woche 3: 3 Einträge, Woche 4, die letzten 7 Tage: 4 Einträge"
        )

        vestire.tap("Neu kombinieren", inContent: true)
        vestire.see("Neu kombiniert mit: ")
        let item = vestire.element("Neu kombiniert mit: ").label.replacingOccurrences(of: "Neu kombiniert mit: ", with: "")
        vestire.tap("Dieses Outfit wählen")
        vestire.see("Darum passt es heute")
        XCTAssertTrue(vestire.outfitCard.label.contains(item), "\(item) is missing: \(vestire.outfitCard.label)")
    }

    /// Heute keeps an outfit that was already worn, so "Neu kombinieren" offers to wear the new one.
    func testCombineAgainAfterWearing() {
        vestire.launch(.reset, .samples, .month)
        vestire.skipOnboardingToHeute()
        vestire.tap("Anziehen")
        vestire.see("Gut angezogen.")
        vestire.tap("Zurück zu Heute")
        openFromProfil()
        vestire.see("15, Trageeinträge")
        vestire.tap("Neu kombinieren", inContent: true)
        vestire.see("Neu kombiniert mit: ")
        vestire.dontSee("Dieses Outfit wählen")
        vestire.tap("Anziehen")
        vestire.tap("Profil")
        vestire.see("16, Trageeinträge")
    }

    /// No prices and nothing about buying (#23).
    func testNoPricesOrShopping() {
        vestire.launch(.reset, .samples, .month)
        vestire.skipOnboarding()
        openFromProfil()
        // The card for "Lust auf ein Wiedersehen?" can show an accessory (#152). iOS calls its symbol
        // "Einkaufstasche". Tests see this name, but VoiceOver reads the card as one element without it.
        let isBagSymbol = "elementType == \(XCUIElement.ElementType.image.rawValue) AND identifier == 'bag'"
        for word in ["kauf", "€", "shop", "preis"] {
            let match = vestire.app.descendants(matching: .any)
                .matching(NSPredicate(format: "label CONTAINS[c] %@ AND NOT (\(isBagSymbol))", word)).firstMatch
            XCTAssertFalse(match.exists, "\"\(word)\" on Statistik")
        }
    }

    private func openFromProfil() {
        vestire.tap("Profil")
        vestire.tap("Deine Statistik", inContent: true)
        vestire.see("Mehr getragen.")
    }

    private func wearSingle(_ label: String) {
        vestire.openItem(label)
        vestire.tap("Als getragen markieren")
        vestire.see("Heute getragen")
        vestire.goBack()
        vestire.app.swipeDown(velocity: .fast)
    }
}
