import Testing
@testable import VestireCore

/// Category and details in the form: suggestions fill gaps, the user's choice always counts (#151).
@Suite("GarmentChoices (K-03, K-08)")
struct GarmentChoicesTests {
    @Test("The typed name fills in a missing category and details, marked as suggested")
    func fromName() {
        var form = GarmentChoices()
        #expect(form.category == nil)
        form.read(name: "Rollkragenpullover")
        #expect(form.category == .oberteil)
        #expect(form.traits == GarmentTraits(kind: .pullover, neckline: .rollkragen))
        #expect(form.isSuggested(.category) && form.isSuggested(.kind) && form.isSuggested(.neckline))
        #expect(!form.isSuggested(.sleeve))
    }

    @Test("While the user types, the suggestion follows the name")
    func followsTyping() {
        var form = GarmentChoices()
        form.read(name: "Rock")
        #expect(form.category == .rock)
        form.read(name: "Rockkonzert")
        #expect(form.category == nil)
        form.read(name: "Rockkonzert T-Shirt")
        #expect(form.category == .oberteil)
        form.read(name: "")
        #expect(form.category == nil && form.traits.isEmpty)
    }

    @Test("The photo fills in category and kind; the name wins for the kind, not for the category")
    func fromPhoto() {
        var form = GarmentChoices()
        form.recognised(category: .hose, kind: .jeans)
        #expect(form.category == .hose && form.traits.kind == .jeans)
        #expect(form.isSuggested(.category) && form.isSuggested(.kind))
        form.read(name: "Schwarze Leggings")
        #expect(form.traits.kind == .leggings)
        // The category is not missing, so the name doesn't change it, and a jacket is no kind of trousers.
        form.read(name: "Jeansjacke")
        #expect(form.category == .hose && form.traits.kind == .jeans)
    }

    @Test("A choice is never overwritten")
    func choiceWins() {
        var form = GarmentChoices()
        form.select(.kleid)
        form.toggle(Neckline.v)
        form.read(name: "Rollkragenpullover langarm")
        form.recognised(category: .jacke, kind: .mantel)
        #expect(form.category == .kleid)
        #expect(form.traits == GarmentTraits(neckline: .v, sleeve: .langarm))
        #expect(!form.isSuggested(.category) && !form.isSuggested(.neckline))
        #expect(form.isSuggested(.sleeve))
    }

    @Test("Tapping the selected chip clears it, and a cleared suggestion stays away")
    func clearing() {
        var form = GarmentChoices()
        form.read(name: "Rollkragenpullover")
        form.toggle(Neckline.rollkragen)
        #expect(form.traits == GarmentTraits(kind: .pullover))
        form.read(name: "Rollkragenpullover blau")
        #expect(form.traits.neckline == nil)
        form.toggle(Neckline.rollkragen)
        #expect(form.traits.neckline == .rollkragen && !form.isSuggested(.neckline))
    }

    @Test("Tapping another chip replaces the first one in every group")
    func replacing() {
        var form = GarmentChoices()
        form.select(.oberteil)
        form.toggle(ClothingKind.top)
        form.toggle(ClothingKind.body)
        form.toggle(Neckline.karree)
        form.toggle(Neckline.u)
        form.toggle(SleeveLength.traeger)
        form.toggle(SleeveLength.aermellos)
        form.toggle(GarmentLength.normal)
        form.toggle(GarmentLength.cropped)
        #expect(form.traits == GarmentTraits(kind: .body, neckline: .u, sleeve: .aermellos, length: .cropped))
    }

    @Test("Another category removes only the details it doesn't have")
    func otherCategory() {
        var form = GarmentChoices()
        form.select(.oberteil)
        form.toggle(ClothingKind.bluse)
        form.toggle(Neckline.stehkragen)
        form.toggle(SleeveLength.kurzarm)
        form.toggle(GarmentLength.cropped)
        form.select(.kleid)
        #expect(form.traits == GarmentTraits(neckline: .stehkragen, sleeve: .kurzarm))
        form.select(.schuhe)
        #expect(form.traits.isEmpty)
    }

    @Test("A kind that no longer fits makes room for a suggestion")
    func suggestionAfterOtherCategory() {
        var form = GarmentChoices()
        form.select(.hose)
        form.toggle(ClothingKind.jeans)
        form.read(name: "Jeansjacke")
        #expect(form.traits.kind == .jeans)
        form.select(.jacke)
        #expect(form.traits.kind == .jeansjacke && form.isSuggested(.kind))
    }

    @Test("Editing starts with the stored values; an open detail can be suggested from a new name (K-08)")
    func editing() {
        var form = GarmentChoices(category: .oberteil, traits: GarmentTraits(kind: .bluse))
        #expect(GarmentChoices.Field.allCases.filter(form.isSuggested).isEmpty)
        form.read(name: "Rollkragenpullover langarm")
        #expect(form.category == .oberteil)
        #expect(form.traits == GarmentTraits(kind: .bluse, neckline: .rollkragen, sleeve: .langarm))
        #expect(!form.isSuggested(.kind) && form.isSuggested(.neckline))
    }
}
