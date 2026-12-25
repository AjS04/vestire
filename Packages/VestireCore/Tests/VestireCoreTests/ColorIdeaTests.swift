import Foundation
import Testing
@testable import VestireCore

private let berlin: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
    return calendar
}()

private func item(
    _ name: String, _ category: ClothingCategory, _ hex: String, _ seasons: Set<Season> = Set(Season.allCases), kind: ClothingKind? = nil
) -> EngineItem {
    EngineItem(name: name, category: category, seasons: seasons, colorHex: hex, traits: GarmentTraits(kind: kind))
}

/// Colour ideas on Entdecken (E-01). The palette of Frühling: Creme, Camel, Salbei, Terrakotta, Waldgrün.
@Suite("ColorIdea")
struct ColorIdeaTests {
    let cremePullover = item("Creme-Strick", .oberteil, "#E8DECA")
    let camelChino = item("Camel Chino", .hose, "#BE9972")
    let jeans = item("Jeans", .hose, "#2E3A59")
    let sneakers = item("Sneaker", .schuhe, "#F4F3EF")
    let request = OutfitRequest(
        date: berlin.date(from: DateComponents(year: 2026, month: 12, day: 14, hour: 12))!,
        weather: WeatherContext(temperatureC: 18, isRaining: false), calendar: berlin
    )

    private func ideas(_ wardrobe: EngineItem..., type: ColorType = .fruehling, limit: Int = 3) -> [ColorIdea] {
        ColorIdea.ideas(from: wardrobe, type: type, request: request, limit: limit)
    }

    // MARK: - Pairs

    @Test("Two palette colours in the wardrobe become a pair, with the user's own items")
    func pair() throws {
        let ideas = ideas(cremePullover, camelChino, sneakers, jeans)
        #expect(ideas.map(\.title) == ["Creme trifft Camel"])
        let idea = try #require(ideas.first)
        #expect(idea.matching == [cremePullover, camelChino])
        #expect(idea.added == [sneakers])
    }

    @Test("An idea is completed with items of the season, even when others suit the temperature")
    func completedInSeason() throws {
        // 18 °C in December: the summer shirt would be possible, too.
        let summer = item("Hemd", .oberteil, "#8A8C90", [.sommer]), winter = item("Pullover", .oberteil, "#8A8C90", [.winter])
        let shoes = item("Schuhe", .schuhe, "#E8DECA")
        for day in 1...28 {
            var request = request
            request.date = berlin.date(from: DateComponents(year: 2026, month: 12, day: day, hour: 12))!
            let idea = try #require(ColorIdea.ideas(from: [summer, winter, camelChino, shoes], type: .fruehling, request: request).first)
            #expect(idea.outfit.contains(winter))
        }
    }

    @Test("No pair with only one palette colour, without items or with two colours of one family")
    func noPair() {
        #expect(ideas(cremePullover, jeans, sneakers).isEmpty)
        #expect(ideas().isEmpty)
        // Camel and Terrakotta are both brown: the family can't tell them apart reliably.
        #expect(ideas(item("Terrakotta-Shirt", .oberteil, "#BC8068"), camelChino, sneakers).isEmpty)
    }

    @Test("No pair when the two items can't be worn together")
    func notWearable() {
        #expect(ideas(cremePullover, item("Camel-Shirt", .oberteil, "#BE9972"), jeans, sneakers).isEmpty)
    }

    @Test("An item gets the nearest palette colour of its family")
    func nearest() {
        let dark = item("Waldgrüne Hose", .hose, "#3D4944"), light = item("Salbei-Hose", .hose, "#A4AF96")
        #expect(ideas(cremePullover, dark, sneakers).map(\.title) == ["Creme trifft Waldgrün"])
        #expect(ideas(cremePullover, light, sneakers).map(\.title) == ["Creme trifft Salbei"])
    }

    @Test("A jacket only when the weather asks for one")
    func jacket() {
        let coat = item("Camel-Mantel", .jacke, "#BE9972")
        #expect(ideas(cremePullover, jeans, sneakers, coat).isEmpty)
        var cold = request
        cold.weather = WeatherContext(temperatureC: 4, isRaining: false)
        let ideas = ColorIdea.ideas(from: [cremePullover, jeans, sneakers, coat], type: .fruehling, request: cold)
        #expect(ideas.first?.matching == [cremePullover, coat])
    }

    @Test("An accessory in one of the colours only if it suits today, and never another one (#152)")
    func accessoryForToday() throws {
        // 18 °C: no weather for a scarf. The bag comes with the idea, whatever the accessory of the day is.
        let scarf = item("Camel-Schal", .accessoire, "#BE9972", kind: .schal), bag = item("Camel-Tasche", .accessoire, "#BE9972", kind: .tasche)
        #expect(ideas(cremePullover, jeans, sneakers, scarf).isEmpty)
        for today in [AccessoryToday.open, .keep(scarf.id), .without] {
            var request = request
            request.accessory = today
            let idea = try #require(ColorIdea.ideas(from: [cremePullover, jeans, sneakers, scarf, bag], type: .fruehling, request: request).first)
            #expect(idea.outfit == [cremePullover, jeans, sneakers, bag])
            #expect(idea.combination == Set([cremePullover, jeans, sneakers].map(\.id)))
            // Two garments in the colours need no accessory.
            let pair = try #require(ColorIdea.ideas(from: [cremePullover, camelChino, sneakers, bag], type: .fruehling, request: request).first)
            #expect(pair.outfit == [cremePullover, camelChino, sneakers])
        }
    }

    @Test("A bag for the summer needs no season note in winter")
    func accessorySeason() throws {
        let bag = item("Camel-Tasche", .accessoire, "#BE9972", [.sommer], kind: .tasche)
        #expect(try #require(ideas(cremePullover, jeans, sneakers, bag).first).seasonNote == nil)
    }

    @Test("An accessory is added to an outfit of the engine")
    func accessory() throws {
        let scarf = item("Camel-Schal", .accessoire, "#BE9972")
        let idea = try #require(ideas(cremePullover, jeans, sneakers, scarf).first)
        #expect(idea.outfit == [cremePullover, jeans, sneakers, scarf])
        #expect(idea.matching == [cremePullover, scarf])
        #expect(idea.added == [jeans, sneakers])
        // Two accessories are no outfit.
        #expect(ideas(scarf, item("Creme-Hut", .accessoire, "#E8DECA"), jeans).isEmpty)
    }

    @Test("Items of the season come first; others are possible, with a note")
    func season() throws {
        let summerChino = item("Sommer-Chino", .hose, "#BE9972", [.sommer])
        let both = try #require(ideas(cremePullover, summerChino, camelChino, sneakers).first)
        #expect(both.matching == [cremePullover, camelChino])
        #expect(both.seasonNote == nil)
        let only = try #require(ideas(cremePullover, summerChino, jeans, sneakers).first)
        #expect(only.matching == [cremePullover, summerChino])
        #expect(only.seasonNote == "Nicht alle Teile sind für den Winter eingetragen.")
    }

    @Test("Same ideas in the same order, whatever order the items come in; limited")
    func order() {
        let wardrobe = [
            cremePullover, camelChino, sneakers, item("Salbei-Shirt", .oberteil, "#A4AF96"),
            item("Waldgrüne Hose", .hose, "#3D4944"), item("Creme-Rock", .rock, "#E8DECA"),
        ]
        let all = ColorIdea.ideas(from: wardrobe, type: .fruehling, request: request, limit: 10)
        #expect(all.count >= 3)
        #expect(all == ColorIdea.ideas(from: wardrobe.reversed(), type: .fruehling, request: request, limit: 10))
        #expect(ColorIdea.ideas(from: wardrobe, type: .fruehling, request: request, limit: 2) == Array(all.prefix(2)))
        for idea in all {
            #expect(Set(idea.outfit).isSubset(of: Set(wardrobe)))
            #expect(idea.first.family != idea.second.family)
        }
    }

    // MARK: - Texts

    @Test("Explanation from templates")
    func explanation() {
        let creme = PaletteColor.creme, camel = PaletteColor.camel
        #expect(ColorIdea.explanation(creme, camel) ==
            "Die warmen Nuancen liegen nah beieinander. So bleibt der Look ruhig. Beide gehören zu deiner Palette.")
        #expect(ColorIdea.explanation(creme, .waldgruen) ==
            "Creme bringt Licht, Waldgrün gibt dem Look Tiefe. Creme hält sich zurück, Waldgrün setzt den Akzent. Beide gehören zu deiner Palette.")
        #expect(ColorIdea.explanation(.koenigsblau, .smaragd) ==
            "Die kühlen Nuancen liegen nah beieinander. Beide Farben dürfen auffallen. Beide gehören zu deiner Palette.")
    }

    @Test("What was added is said; nothing is added to a complete outfit")
    func completion() throws {
        let idea = try #require(ideas(cremePullover, camelChino, sneakers, jeans).first)
        #expect(idea.completionNote == "Für ein ganzes Outfit ergänzt: Sneaker.")
        #expect(idea.badge == "Passt zum warmen Frühling")
        #expect(try #require(ideas(cremePullover, camelChino, jeans).first).completionNote == nil)
    }

    @Test("Every colour type gives texts without gaps and without words about buying", arguments: ColorType.allCases)
    func everyType(_ type: ColorType) {
        for first in type.palette {
            for second in type.palette where first != second {
                let texts = [ColorIdea.explanation(first, second), ColorIdea.subtitle(type), ColorIdea.teaser(type), type.character]
                for text in texts {
                    #expect(!text.isEmpty && !text.contains("  "))
                    for word in ["kauf", "€", "shop", "preis"] { #expect(!text.localizedCaseInsensitiveContains(word)) }
                }
            }
        }
    }

    @Test("A large wardrobe is fast enough for every redraw")
    func large() {
        let hexes = ColorType.fruehling.palette.map(\.hex) + ["#2E3A59", "#F4F3EF"]
        let wardrobe = (0..<210).map { item("\($0)", ClothingCategory.allCases[$0 % ClothingCategory.allCases.count], hexes[$0 / 7 % hexes.count]) }
        var ideas: [ColorIdea] = []
        let time = ContinuousClock().measure { ideas = ColorIdea.ideas(from: wardrobe, type: .fruehling, request: request) }
        #expect(ideas.count == 3)
        #expect(time < .seconds(5), "\(time)")
    }
}

@Suite("OutfitEngine · new outfits (E-01)")
struct NewOutfitTests {
    let pullover = item("Pullover", .oberteil, "#1F2A44"), shirt = item("Hemd", .oberteil, "#F5F2EA")
    let jeans = item("Jeans", .hose, "#2E3A59"), sneakers = item("Sneaker", .schuhe, "#F4F3EF")
    let request = OutfitRequest(date: Date(timeIntervalSince1970: 1_797_000_000), calendar: berlin)

    @Test("Only combinations that were never worn")
    func neverWorn() {
        let wardrobe = [pullover, shirt, jeans, sneakers]
        let all = OutfitEngine.newOutfits(from: wardrobe, worn: [], request: request)
        #expect(all.count == 2)
        let worn: Set<UUID> = [pullover.id, jeans.id, sneakers.id]
        let rest = OutfitEngine.newOutfits(from: wardrobe, worn: [worn], request: request)
        #expect(rest.map { Set($0.items.map(\.id)) } == [[shirt.id, jeans.id, sneakers.id]])
        #expect(OutfitEngine.newOutfits(from: [pullover, jeans], worn: [], request: request).isEmpty)
    }

    @Test("Different main pieces come first")
    func variety() {
        let skirt = item("Rock", .rock, "#1A1A1A"), chino = item("Chino", .hose, "#C19A6B")
        let outfits = OutfitEngine.newOutfits(from: [pullover, shirt, jeans, skirt, chino, sneakers], worn: [], request: request, limit: 2)
        #expect(Set(outfits.compactMap { $0.items.first?.id }) == [pullover.id, shirt.id])
    }
}
