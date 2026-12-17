import Testing
@testable import VestireCore

@Suite("Shared outfit (P-06)")
struct OutfitShareContentTests {
    @Test("The shared picture names no items unless the user switches it on")
    func namesAreOptIn() {
        let names = ["Geschenk von Lea", "Dunkle Jeans"]
        let content = OutfitShareContent(itemNames: names)
        #expect(content.itemNames.isEmpty)
        #expect(content.allTexts == ["Mein Outfit", "vestire"])

        let withNames = OutfitShareContent(itemNames: names, showsNames: true)
        #expect(withNames.itemNames == names)
        #expect(withNames.allTexts == ["Mein Outfit", "Geschenk von Lea", "Dunkle Jeans", "vestire"])
    }
}
