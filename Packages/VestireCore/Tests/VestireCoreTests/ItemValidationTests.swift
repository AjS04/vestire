import Testing
@testable import VestireCore

@Suite("Item input rules (Beleg P6)")
struct ItemValidationTests {
    @Test("Name: required, spaces don't count, at most 40 characters")
    func name() {
        #expect(ItemValidation.nameError("") == "Gib dem Teil einen Namen.")
        #expect(ItemValidation.nameError("   \n") == "Gib dem Teil einen Namen.")
        #expect(ItemValidation.nameError("Blaues T-Shirt") == nil)
        #expect(ItemValidation.nameError(String(repeating: "a", count: 40)) == nil)
        #expect(ItemValidation.nameError("  " + String(repeating: "a", count: 40) + "  ") == nil)
        #expect(ItemValidation.nameError(String(repeating: "a", count: 41)) == "Der Name darf höchstens 40 Zeichen haben.")
    }

    @Test("Category is required")
    func category() {
        #expect(ItemValidation.categoryError(nil) == "Wähle eine Kategorie.")
        #expect(ItemValidation.categoryError(.hose) == nil)
    }

    @Test("At least one season")
    func seasons() {
        #expect(ItemValidation.seasonsError([]) == "Wähle mindestens eine Saison.")
        #expect(ItemValidation.seasonsError([.winter]) == nil)
    }

    @Test("Brand and size are optional but limited")
    func optionalFields() {
        #expect(ItemValidation.brandError("") == nil)
        #expect(ItemValidation.brandError(String(repeating: "b", count: 30)) == nil)
        #expect(ItemValidation.brandError(String(repeating: "b", count: 31)) == "Die Marke darf höchstens 30 Zeichen haben.")
        #expect(ItemValidation.sizeError("XL") == nil)
        #expect(ItemValidation.sizeError(String(repeating: "1", count: 11)) == "Die Größe darf höchstens 10 Zeichen haben.")
    }

    @Test("Every invalid field is listed in form order, and the summary names them")
    func summary() {
        let all = ItemValidation.invalidFields(
            name: " ", category: nil, seasons: [], brand: String(repeating: "b", count: 31), size: ""
        )
        #expect(all == [.name, .category, .brand, .seasons])
        #expect(ItemValidation.summary(all) == "Zum Speichern fehlt noch etwas bei: Name, Kategorie, Marke und Saison.")
        #expect(ItemValidation.summary([.category]) == "Zum Speichern fehlt noch etwas bei: Kategorie.")
        let valid = ItemValidation.invalidFields(name: "Hemd", category: .oberteil, seasons: [.sommer], brand: "", size: "M")
        #expect(valid.isEmpty)
        #expect(ItemValidation.summary(valid) == nil)
    }
}
