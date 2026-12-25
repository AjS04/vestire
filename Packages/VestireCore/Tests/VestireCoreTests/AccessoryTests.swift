import Foundation
import SwiftData
import Testing
@testable import VestireCore

private let berlin: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
    return calendar
}()

/// 2026: 15 October is autumn, 15 July summer, 15 January winter.
private func day(_ day: Int, month: Int = 10, _ hour: Int = 8) -> Date {
    berlin.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
}

private let allYear = Set(Season.allCases)
private let grey = "#808080", red = "#B8352B", blue = "#2F5FB0", green = "#2E7D4F", yellow = "#E3B73B"

private func item(
    _ name: String, _ category: ClothingCategory, _ hex: String = grey, _ seasons: Set<Season> = allYear,
    kind: ClothingKind? = nil, neckline: Neckline? = nil
) -> EngineItem {
    EngineItem(name: name, category: category, seasons: seasons, colorHex: hex, traits: GarmentTraits(kind: kind, neckline: neckline))
}

private func accessory(_ kind: ClothingKind?, _ hex: String = grey, _ seasons: Set<Season> = allYear) -> EngineItem {
    item(kind?.label ?? "Accessoire", .accessoire, hex, seasons, kind: kind)
}

private func request(
    _ temperature: Double? = 16, isRaining: Bool = false, on date: Date = day(15), accessory: AccessoryToday = .open,
    recentlyWorn: Set<UUID> = [], recentOutfits: Set<Set<UUID>> = [], wornLately: Set<UUID> = []
) -> OutfitRequest {
    OutfitRequest(
        date: date, weather: temperature.map { WeatherContext(temperatureC: $0, isRaining: isRaining) },
        recentlyWorn: recentlyWorn, recentOutfits: recentOutfits, wornLately: wornLately, accessory: accessory, calendar: berlin
    )
}

// MARK: - Which accessory

@Suite("Accessories in outfits (H-01, #152)")
struct AccessoryRulesTests {
    private let clothes = [
        item("Hemd", .oberteil, kind: .hemd), item("Jeans", .hose), item("Sneaker", .schuhe), item("Jacke", .jacke),
    ]

    private func suggested(_ accessories: [EngineItem], _ request: OutfitRequest) -> EngineItem? {
        OutfitEngine.suggest(from: clothes + accessories, request: request)?.accessory
    }

    @Test("Every Art in its weather", arguments: [
        // Below 12 °C
        (ClothingKind.schal, 11.9, true), (.muetze, 5, true), (.handschuhe, -3, true),
        (.schal, 12, false), (.muetze, 16, false), (.handschuhe, 25, false),
        // Above 20 °C
        (.sonnenbrille, 20.1, true), (.hut, 28, true), (.sonnenbrille, 20, false), (.hut, 5, false),
    ])
    func weather(kind: ClothingKind, temperature: Double, isSuggested: Bool) {
        #expect((suggested([accessory(kind)], request(temperature)) != nil) == isSuggested)
        // The weather decides, not the season it is marked for.
        #expect((suggested([accessory(kind, grey, [.sommer])], request(temperature, on: day(15, month: 1))) != nil) == isSuggested)
    }

    @Test("In any weather, if it goes with the clothes", arguments: [ClothingKind.tasche, .guertel, .schmuck, .uhr, .tuch, .krawatte], [-5.0, 16, 30])
    func anyWeather(kind: ClothingKind, temperature: Double) {
        #expect(suggested([accessory(kind)], request(temperature, isRaining: true)) != nil)
    }

    @Test("No Sonnenbrille and no Hut when it rains, now or later today", arguments: [ClothingKind.sonnenbrille, .hut])
    func rain(kind: ClothingKind) {
        #expect(suggested([accessory(kind)], request(25, isRaining: true)) == nil)
        var later = request(25)
        later.weather = WeatherContext(temperatureC: 25, isRaining: false, rainStartsAt: day(15, 17))
        #expect(suggested([accessory(kind)], later) == nil)
        later.weather = WeatherContext(temperatureC: 25, isRaining: false, rainStartsAt: day(14, 17))
        #expect(suggested([accessory(kind)], later) != nil, "Yesterday's forecast says nothing about today")
    }

    @Test("Without an Art the seasons decide, whatever the weather", arguments: [5.0, 16, 25])
    func withoutKind(temperature: Double) {
        #expect(suggested([accessory(nil, grey, [.herbst])], request(temperature)) != nil)
        #expect(suggested([accessory(nil, grey, [.sommer, .winter])], request(temperature)) == nil)
    }

    @Test("Without weather the seasons also decide for the kinds that depend on it", arguments: [ClothingKind.schal, .sonnenbrille])
    func withoutWeather(kind: ClothingKind) {
        #expect(suggested([accessory(kind, grey, [.herbst])], request(nil)) != nil)
        #expect(suggested([accessory(kind, grey, [.sommer])], request(nil)) == nil)
        #expect(suggested([accessory(.tasche, grey, [.sommer])], request(nil)) != nil)
    }

    @Test("At most one, after the clothes")
    func one() throws {
        let outfit = try #require(OutfitEngine.suggest(
            from: clothes + [accessory(.tasche), accessory(.uhr), accessory(.schal)], request: request(5)
        ))
        #expect(outfit.items.map(\.category) == [.oberteil, .hose, .jacke, .schuhe, .accessoire])
        #expect(outfit.sentence.contains(try #require(outfit.accessory).name))
    }

    /// What `clothes` get from these accessories; `worn` were worn in the last 28 days.
    private func added(
        _ accessories: [EngineItem], to clothes: [EngineItem], worn: [EngineItem] = [], keep: EngineItem? = nil
    ) -> EngineItem? {
        let request = request(accessory: keep.map { .keep($0.id) } ?? .open, wornLately: Set(worn.map(\.id)))
        return OutfitEngine.complete([clothes], from: clothes + accessories, request: request)[0].accessory
    }

    private let blueBag = accessory(.tasche, blue), redBelt = accessory(.guertel, red), greyWatch = accessory(.uhr)
    private let neutral = [item("Hemd", .oberteil), item("Hose", .hose)]
    private let redOnly = [item("Hemd", .oberteil, red), item("Hose", .hose)]
    private let redAndGreen = [item("Hemd", .oberteil, red), item("Rock", .rock, green)]

    @Test("It keeps the outfit at one accent colour or repeats one that is there; otherwise none is better")
    func calmColours() {
        #expect(added([blueBag], to: neutral) == blueBag)
        #expect(added([blueBag], to: redOnly) == nil)
        #expect(added([blueBag, greyWatch], to: redOnly) == greyWatch)
        #expect(added([redBelt], to: redOnly) == redBelt)
        #expect(added([redBelt], to: redAndGreen) == redBelt)
        #expect(added([blueBag], to: redAndGreen) == nil)
        // Three already: a neutral one or one of the three doesn't make it louder.
        let three = redAndGreen + [item("Jacke", .jacke, blue)]
        #expect(added([blueBag], to: three) == blueBag)
        #expect(added([greyWatch], to: three) == greyWatch)
        #expect(added([accessory(.tuch, yellow)], to: three) == nil)
    }

    @Test("A second accent colour only from one that wasn't worn for 28 days, while no calmer one is due")
    func secondAccent() {
        // The watch was worn: the bag is due and nothing calmer is.
        #expect(added([blueBag, greyWatch], to: redOnly, worn: [greyWatch]) == blueBag)
        // Both are due: the calmer one.
        #expect(added([blueBag, greyWatch], to: redOnly, worn: [redOnly[0]]) == greyWatch)
        // The bag was worn, too: nothing is due, so the calm one again, or none.
        #expect(added([blueBag, greyWatch], to: redOnly, worn: [blueBag, greyWatch]) == greyWatch)
        #expect(added([blueBag], to: redOnly, worn: [blueBag]) == nil)
        // Never a third.
        #expect(added([blueBag], to: redAndGreen, worn: [redAndGreen[0]]) == nil)
    }

    @Test("Of those that are due, the ones that go with few outfits come first")
    func rarelyPossibleFirst() {
        let tie = accessory(.krawatte), shirt = [item("Hemd", .oberteil, kind: .hemd), item("Hose", .hose)]
        let accessories = [greyWatch, accessory(.tasche), blueBag, tie]
        for offset in 0..<10 {
            func first(_ accessories: [EngineItem], _ clothes: [EngineItem]) -> EngineItem? {
                let request = request(on: day(1 + offset), wornLately: [clothes[0].id])
                return OutfitEngine.complete([clothes], from: clothes + accessories, request: request)[0].accessory
            }
            // A tie needs a shirt, and a blue bag clothes without another accent colour.
            #expect(first(accessories, shirt) == tie)
            #expect(first(accessories, neutral) == blueBag)
            #expect(first(accessories, redOnly) != blueBag)
        }
    }

    @Test("The accessory of the day may keep its second accent colour, but only with the outfit of the day")
    func staysWithSecondAccent() {
        // In the morning the bag was due and nothing calmer was. Then a new watch is added, which is due as well.
        let request = request(accessory: .keep(blueBag.id), wornLately: [redOnly[0].id])
        let wardrobe = redOnly + [item("Bluse", .oberteil, green), blueBag, greyWatch]
        #expect(OutfitEngine.complete(redOnly, from: wardrobe, request: request).accessory == blueBag)
        #expect(OutfitEngine.suggestion(keeping: redOnly.map(\.id), from: wardrobe, request: request)?.accessory == blueBag)
        #expect(added([blueBag, greyWatch], to: redOnly, worn: [redOnly[0]], keep: blueBag) == greyWatch, "Another outfit")
        // Not due: then the colours count here, too, e.g. when a red jacket is added because of rain.
        #expect(added([blueBag, greyWatch], to: redOnly, worn: [blueBag], keep: blueBag) == greyWatch)
    }

    @Test("Not worn for a long time first, then not worn in the last days")
    func order() {
        let bag = accessory(.tasche), belt = accessory(.guertel), watch = accessory(.uhr)
        for offset in 0..<10 {
            let date = day(1 + offset)
            let lately = request(on: date, recentlyWorn: [bag.id], wornLately: [bag.id, belt.id])
            #expect(suggested([bag, belt, watch], lately) == watch)
            #expect(suggested([bag, belt], lately) == belt)
            #expect(suggested([bag], lately) == bag, "Better a repeated one than none")
        }
    }

    @Test("Otherwise the day decides: the same all day, for every outfit, but not every day")
    func perDay() {
        // Fixed IDs, because they decide the order of a day: with random ones, one of the four was missing in 7 % of the runs (#161).
        let kinds: [ClothingKind] = [.tasche, .guertel, .uhr, .schmuck]
        let accessories = kinds.enumerated().map { index, kind in
            EngineItem(
                id: UUID(uuidString: String(format: "00000000-0000-0000-0003-%012d", index + 1))!,
                name: kind.label, category: .accessoire, seasons: allYear, colorHex: grey, traits: GarmentTraits(kind: kind)
            )
        }
        let wardrobe = clothes + [item("Rock", .rock), item("Kleid", .kleid), item("Stiefel", .schuhe)] + accessories
        var perDay: Set<UUID> = []
        for offset in 0..<14 {
            let morning = OutfitEngine.suggestions(from: wardrobe, request: request(on: day(1 + offset, 7)), limit: 10)
            let evening = OutfitEngine.suggestions(from: wardrobe.reversed(), request: request(on: day(1 + offset, 22)), limit: 10)
            let ofDay = Set((morning + evening).map(\.accessory))
            #expect(ofDay.count == 1)
            perDay.formUnion(ofDay.compactMap { $0?.id })
        }
        #expect(perDay.count == accessories.count)
    }

    @Test("The first one of the day stays, unless the weather makes it unsuitable")
    func stays() {
        let scarf = accessory(.schal), bag = accessory(.tasche), hat = accessory(.hut)
        for kept in [bag, scarf] {
            #expect(suggested([bag, scarf, hat], request(5, accessory: .keep(kept.id))) == kept)
        }
        // It got warmer: the scarf goes, the bag stays.
        #expect(suggested([bag, scarf], request(16, accessory: .keep(scarf.id))) == bag)
        #expect(suggested([bag, hat], request(25, accessory: .keep(bag.id))) == bag)
        // Archived meanwhile.
        #expect(suggested([bag], request(5, accessory: .keep(scarf.id))) == bag)
        // Also for the outfit that Heute keeps.
        let kept = OutfitEngine.suggestion(
            keeping: clothes.prefix(3).map(\.id), from: clothes + [bag, scarf], request: request(5, accessory: .keep(scarf.id))
        )
        #expect(kept?.items.map(\.name) == ["Hemd", "Jeans", "Jacke", "Sneaker", "Schal"])
    }

    @Test("\"Ohne Accessoire\" for today")
    func without() {
        let wardrobe = clothes + [accessory(.tasche)]
        let request = request(accessory: .without)
        #expect(OutfitEngine.suggestions(from: wardrobe, request: request, limit: 10).allSatisfy { $0.accessory == nil })
        #expect(OutfitEngine.complete(clothes, from: wardrobe, request: request).items == clothes)
        #expect(OutfitEngine.newOutfits(from: wardrobe, worn: [], request: request).allSatisfy { $0.accessory == nil })
    }
}

// MARK: - Going with the clothes

@Suite("Ties and belts go with the clothes (H-01, H-02, E-01, K-07, #152)")
struct AccessoryClothesTests {
    private let trousers = item("Hose", .hose), shirt = item("Hemd", .oberteil, kind: .hemd)
    private let tie = accessory(.krawatte), belt = accessory(.guertel)

    private func isAdded(_ accessory: EngineItem, to clothes: [EngineItem]) -> Bool {
        OutfitEngine.complete(clothes, from: clothes + [accessory], request: request()).accessory != nil
    }

    @Test("A tie only with a Hemd or a Hemdkragen")
    func tieWithShirt() {
        #expect(isAdded(tie, to: [shirt, trousers]))
        #expect(isAdded(tie, to: [item("Bluse", .oberteil, kind: .bluse, neckline: .hemdkragen), trousers]))
        #expect(isAdded(tie, to: [item("Oberteil", .oberteil, neckline: .hemdkragen), trousers]))
        for (kind, neckline) in [(ClothingKind?.none, Neckline?.none), (.pullover, .rollkragen), (.bluse, .stehkragen), (.poloshirt, nil), (nil, .v)] {
            #expect(!isAdded(tie, to: [item("Hemd ohne Angaben", .oberteil, kind: kind, neckline: neckline), trousers]))
        }
    }

    @Test("Never a tie with a dress", arguments: [ClothingKind?.none, .blusenkleid, .jumpsuit])
    func tieWithDress(kind: ClothingKind?) {
        #expect(!isAdded(tie, to: [item("Kleid", .kleid, kind: kind, neckline: .hemdkragen)]))
    }

    @Test("Never a belt with Leggings, Jogginghose or Jumpsuit")
    func beltWithTrousers() {
        for kind in [ClothingKind.leggings, .jogginghose] { #expect(!isAdded(belt, to: [shirt, item("Hose", .hose, kind: kind)])) }
        #expect(!isAdded(belt, to: [item("Overall", .kleid, kind: .jumpsuit)]))
        #expect(isAdded(belt, to: [shirt, trousers]))
        #expect(isAdded(belt, to: [shirt, item("Jeans", .hose, kind: .jeans)]))
        #expect(isAdded(belt, to: [item("Kleid", .kleid)]))
        #expect(isAdded(belt, to: [shirt, item("Rock", .rock)]))
    }

    /// Whether a tie or a belt is where it doesn't belong.
    private func isWrong(_ outfit: [EngineItem]) -> Bool {
        let kinds = Set(outfit.compactMap(\.traits.kind))
        return kinds.contains(.krawatte) && !kinds.contains(.hemd)
            || kinds.contains(.guertel) && !kinds.isDisjoint(with: [.leggings, .jogginghose, .jumpsuit])
    }

    @Test("On every screen, also when it is the accessory of the day", arguments: [ClothingKind.krawatte, .guertel])
    func everywhere(kind: ClothingKind) throws {
        let clothes = [
            shirt, item("T-Shirt", .oberteil, kind: .tshirt), item("Pulli", .oberteil), trousers, item("Leggings", .hose, kind: .leggings),
            item("Jogginghose", .hose, kind: .jogginghose), item("Kleid", .kleid), item("Overall", .kleid, kind: .jumpsuit),
        ]
        let accessory = accessory(kind), wardrobe = clothes + [accessory]
        for today in [AccessoryToday.open, .keep(accessory.id)] {
            let request = request(accessory: today)
            // Heute and Andere Outfits
            let outfits = OutfitEngine.suggestions(from: wardrobe, request: request, limit: .max)
            #expect(outfits.count == 11)
            #expect(outfits.contains { $0.accessory == accessory } && outfits.contains { $0.accessory == nil })
            #expect(!outfits.contains { isWrong($0.items) })
            for outfit in outfits {
                let options = OutfitEngine.options(alternativesTo: outfit.items.map(\.id), from: wardrobe, records: [], request: request)
                #expect(!options.contains { isWrong($0.outfit.items) })
                // The outfit that was chosen, and "Mit Accessoire"
                #expect(!isWrong(OutfitEngine.complete(outfit.clothes, from: wardrobe, request: request).items))
                // An outfit that stays for the day
                let kept = OutfitEngine.suggestion(keeping: outfit.clothes.map(\.id), from: wardrobe, request: request)
                #expect(!isWrong(try #require(kept).items))
                // Kleidungsdetail, with today's outfit first
                let ofItem = OutfitEngine.suggestions(containing: accessory.id, from: wardrobe, request: request, chosenToday: outfit.clothes)
                #expect(!ofItem.isEmpty && ofItem.allSatisfy { $0.accessory == accessory && !isWrong($0.items) })
            }
            // "Neu kombinieren" on Statistik and "Neu kombiniert" on Entdecken
            for item in wardrobe {
                #expect(!OutfitEngine.options(with: item.id, from: wardrobe, records: [], request: request).contains { isWrong($0.outfit.items) })
            }
            #expect(!OutfitEngine.newOutfits(from: wardrobe, worn: [], request: request, limit: .max).contains { isWrong($0.items) })
        }
    }

    @Test("Colour ideas on Entdecken: no tie with a T-Shirt, and no accessory that adds a second accent colour")
    func colourIdeas() throws {
        // Two colours of the winter palette, one neutral: the only item in the first one is the accessory.
        let palette = ColorType.winter.palette
        let neutral = try #require(palette.first { OutfitEngine.neutralFamilies.contains($0.family) })
        let accents = palette.filter { !OutfitEngine.neutralFamilies.contains($0.family) }
        let accent = try #require(accents.first), other = try #require(accents.first { $0.family != accent.family })
        func ideas(_ top: EngineItem, _ accessory: EngineItem) -> [ColorIdea] {
            // Trousers in a colour outside the palette, which makes no idea of their own.
            let wardrobe = [top, item("Hose", .hose, neutral.family == .grau ? "#C19A6B" : grey), accessory]
            return ColorIdea.ideas(from: wardrobe, type: .winter, request: request())
                .filter { $0.matching.contains(accessory) }
        }
        #expect(!ideas(item("Hemd", .oberteil, neutral.hex, kind: .hemd), accessory(.krawatte, accent.hex)).isEmpty)
        #expect(ideas(item("T-Shirt", .oberteil, neutral.hex, kind: .tshirt), accessory(.krawatte, accent.hex)).isEmpty)
        #expect(ideas(item("Hemd", .oberteil, other.hex, kind: .hemd), accessory(.krawatte, accent.hex)).isEmpty)
    }

    @Test("Kleidungsdetail says why a tie has no outfit")
    func hint() {
        let wardrobe = [item("T-Shirt", .oberteil, kind: .tshirt), trousers, tie]
        #expect(OutfitEngine.suggestions(containing: tie.id, from: wardrobe, request: request()).isEmpty)
        #expect(OutfitEngine.noOutfitHint(for: tie, request: request()) == "Krawatten schlägt Vestire zu Hemden vor.")
        #expect(OutfitEngine.noOutfitHint(for: belt, request: request()) == "Dafür fehlen noch passende Teile in deinem Kleiderschrank.")
    }
}

// MARK: - The clothes come first

@Suite("Accessories never change the clothes (H-01, H-02, E-01, #152)")
struct AccessoryComparisonTests {
    private let clothes = ClothingItem.makeSamples().map(\.engineItem).filter { $0.category != .accessoire }
    private let accessories = [accessory(.schal, red), accessory(.tasche, blue), accessory(.hut, yellow), accessory(nil, green)]

    @Test("The same outfits in the same order, with the same score", arguments: [5.0, 16, 25], ColorType.allCases)
    func sameClothes(temperature: Double, type: ColorType) {
        for offset in 0..<5 {
            var request = request(temperature, on: day(10 + offset))
            request.palette = type.colorFamilies
            let without = OutfitEngine.suggestions(from: clothes, request: request, limit: .max)
            let with = OutfitEngine.suggestions(from: clothes + accessories, request: request, limit: .max)
            #expect(with.map(\.clothes) == without.map(\.items))
            #expect(with.map(\.score) == without.map(\.score))
            #expect(with.map(\.title) == without.map(\.title))
            #expect(with.contains { $0.accessory != nil })
        }
    }

    @Test("Worn with another scarf is worn: the same clothes don't come again the next day")
    func wornBefore() throws {
        let wardrobe = [item("Hemd", .oberteil), item("Jeans", .hose), item("Kleid", .kleid)]
        let scarf = accessory(.schal), bag = accessory(.tasche)
        let entry = WearRecord(date: day(14), itemIDs: [wardrobe[0].id, wardrobe[1].id, scarf.id], combination: [wardrobe[0].id, wardrobe[1].id])
        #expect(WearTracker.recentOutfits(before: day(15), days: 7, in: [entry], calendar: berlin) == [entry.combination])
        #expect(WearTracker.recentlyWorn(before: day(15), days: 3, in: [entry], calendar: berlin) == entry.itemIDs)
        #expect(WearTracker.wasWorn(entry.combination, before: day(15), in: [entry], calendar: berlin))
        #expect(WearTracker.record(for: entry.combination, on: day(14, 20), in: [entry], calendar: berlin) == entry)

        let today = request(5, recentOutfits: [entry.combination])
        let outfits = OutfitEngine.suggestions(from: wardrobe + [bag], request: today, limit: 5)
        let worn = try #require(outfits.first { $0.combination == entry.combination })
        let without = OutfitEngine.suggestions(from: wardrobe, request: request(5), limit: 5)
        #expect(try #require(without.first { $0.combination == entry.combination }).score == worn.score + 4)
        // "Neu kombiniert" doesn't call it new.
        #expect(OutfitEngine.newOutfits(from: wardrobe + [bag], worn: [entry.combination], request: request(5)).map(\.clothes) == [[wardrobe[2]]])
    }

    @Test("Andere Outfits: other clothes, not another accessory")
    func alternatives() throws {
        let wardrobe = clothes + accessories
        let current = try #require(OutfitEngine.suggest(from: wardrobe, request: request(5)))
        #expect(current.accessory != nil)
        let others = OutfitEngine.alternatives(to: Set(current.items.map(\.id)), from: wardrobe, request: request(5))
        #expect(!others.isEmpty)
        #expect(others.allSatisfy { $0.combination != current.combination })
        let options = OutfitEngine.options(alternativesTo: current.items.map(\.id), from: wardrobe, records: [], request: request(5))
        #expect(options.first?.outfit == current)
        for name in accessories.map(\.name) {
            #expect(options.dropFirst().allSatisfy { !$0.title.contains(name) }, "Named by its clothes")
        }
    }

    @Test("The season is about the clothes: a winter scarf on a cold autumn day changes nothing")
    func season() throws {
        let wardrobe = [item("Hemd", .oberteil), item("Jeans", .hose), item("Sneaker", .schuhe)]
        let outfit = try #require(OutfitEngine.suggest(from: wardrobe + [accessory(.schal, grey, [.winter])], request: request(5)))
        #expect(outfit.accessory != nil)
        #expect(outfit.reasons.contains("Passt zum Herbst"))
        #expect(OutfitEngine.shortReason(for: outfit.items, request: request(5)) != "Nicht alles für den Herbst markiert")
    }
}

// MARK: - Kleidungsdetail

@Suite("Outfits with an accessory (K-07, #152)")
struct MatchingAccessoryTests {
    private let clothes = [item("Hemd", .oberteil), item("Pulli", .oberteil, red), item("Jeans", .hose), item("Rock", .rock, green)]

    @Test("Every outfit of the day with calm colours that it goes with, also when another one is today's or none")
    func matching() {
        let scarf = accessory(.schal, blue), bag = accessory(.tasche)
        let wardrobe = clothes + [scarf, bag]
        for today in [AccessoryToday.open, .keep(bag.id), .without] {
            let outfits = OutfitEngine.suggestions(containing: scarf.id, from: wardrobe, request: request(5, accessory: today))
            // Red or green with a blue scarf would be two accent colours.
            #expect(outfits.map(\.clothes) == [[clothes[0], clothes[2]]])
            #expect(outfits.allSatisfy { $0.accessory == scarf })
        }
    }

    /// The user looks at this very item. "Dafür fehlen noch passende Teile" would sound as if something was wrong with it.
    @Test("Two accent colours only when there is nothing calmer, and never three")
    func nothingCalmer() {
        let scarf = accessory(.schal, blue)
        let outfits = OutfitEngine.suggestions(containing: scarf.id, from: Array(clothes.dropFirst()) + [scarf], request: request(5))
        #expect(outfits.map(\.clothes) == [[clothes[1], clothes[2]]])
    }

    @Test("None when it doesn't suit the weather")
    func unsuitable() {
        let scarf = accessory(.schal)
        #expect(OutfitEngine.suggestions(containing: scarf.id, from: clothes + [scarf], request: request(16)).isEmpty)
    }

    @Test("Two accessories are never worn together")
    func two() {
        let scarf = accessory(.schal), bag = accessory(.tasche)
        #expect(OutfitEngine.suggestions(containingAll: [scarf.id, bag.id], from: clothes + [scarf, bag], request: request(5)).isEmpty)
        #expect(OutfitEngine.suggestions(containingAll: [scarf.id, clothes[0].id], from: clothes + [scarf, bag], request: request(5))
            .allSatisfy { $0.accessory == scarf && $0.items.contains(clothes[0]) })
    }

    @Test("Outfits with a garment also have the day's accessory, and the chosen one comes first")
    func garment() throws {
        let bag = accessory(.tasche)
        let wardrobe = clothes + [bag]
        let chosen = [clothes[1], clothes[2]]
        let outfits = OutfitEngine.suggestions(containing: clothes[2].id, from: wardrobe, request: request(), chosenToday: chosen)
        #expect(outfits.map(\.clothes) == [chosen, [clothes[0], clothes[2]]])
        #expect(outfits.allSatisfy { $0.accessory == bag })
        // From the accessory's side: the chosen outfit first here, too.
        let ofBag = OutfitEngine.suggestions(containing: bag.id, from: wardrobe, request: request(), chosenToday: chosen)
        #expect(ofBag.first?.clothes == chosen)
        #expect(ofBag.count == 4)
    }
}

// MARK: - Wear entries

@Suite("Wearing with an accessory (H-03, #152)")
@MainActor
struct AccessoryWearTests {
    let context: ModelContext
    let shirt, jeans, scarf, hat: ClothingItem

    init() throws {
        let container = try ModelContainer(
            for: Schema(VestireSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        context = ModelContext(container)
        shirt = ClothingItem(name: "Hemd", category: .oberteil, colorHex: "#FFFFFF")
        jeans = ClothingItem(name: "Jeans", category: .hose, colorHex: "#263648")
        scarf = ClothingItem(name: "Schal", category: .accessoire, colorHex: "#B8352B")
        hat = ClothingItem(name: "Hut", category: .accessoire, colorHex: "#BE9972")
        [shirt, jeans, scarf, hat].forEach(context.insert)
        try context.save()
    }

    @Test("The entry has everything that was worn, and is compared by the clothes")
    func record() throws {
        let record = try WearTracker.wear([shirt, jeans, scarf], on: day(15), calendar: berlin, in: context).record
        #expect(record.itemIDs == [shirt.id, jeans.id, scarf.id])
        #expect(record.combination == [shirt.id, jeans.id])
        #expect(WearTracker.wearCounts([record], calendar: berlin) == [shirt.id: 1, jeans.id: 1, scarf.id: 1])
    }

    @Test("The same clothes on one day are one entry; on another day the other accessory is recorded")
    func oncePerDay() throws {
        let log = try WearTracker.wear([shirt, jeans, scarf], on: day(15), calendar: berlin, in: context)
        #expect(try WearTracker.wear([shirt, jeans], on: day(15, 20), calendar: berlin, in: context) === log)
        let next = try WearTracker.wear([shirt, jeans, hat], on: day(16), calendar: berlin, in: context)
        #expect(next.record.itemIDs == [shirt.id, jeans.id, hat.id])
        #expect(log.record.itemIDs == [shirt.id, jeans.id, scarf.id])
        // Without one, only the clothes are worn.
        let without = try WearTracker.wear([shirt, jeans], on: day(17), calendar: berlin, in: context)
        #expect(without.record.itemIDs == [shirt.id, jeans.id])
        // The same again is the same outfit in the database.
        let again = try WearTracker.wear([shirt, jeans, scarf], on: day(18), calendar: berlin, in: context)
        #expect(again.outfit === log.outfit)
        #expect(try context.fetchCount(FetchDescriptor<Outfit>()) == 3)
    }

    @Test("Two accessories marked on their own on one day are two entries")
    func accessoriesOnly() throws {
        let first = try WearTracker.wear([scarf], on: day(15), calendar: berlin, in: context)
        let second = try WearTracker.wear([hat], on: day(15), calendar: berlin, in: context)
        #expect(first !== second)
        #expect(first.record.combination == [scarf.id])
        #expect(WearTracker.record(for: [hat.id], on: day(15), in: [first.record, second.record], calendar: berlin) == second.record)
    }
}

// MARK: - The day's accessory

@Suite("DayAccessory (H-01, #152)")
struct DayAccessoryTests {
    @Test("Kept or taken off for its day only")
    func today() {
        let id = UUID()
        let shown = DayAccessory(date: day(15), itemID: id), takenOff = DayAccessory(date: day(15), itemID: id, isTakenOff: true)
        #expect(shown.today(on: day(15, 23), calendar: berlin) == .keep(id))
        #expect(takenOff.today(on: day(15, 23), calendar: berlin) == .without)
        for accessory in [shown, takenOff] {
            #expect(accessory.today(on: day(16, 1), calendar: berlin) == .open)
            #expect(accessory.today(on: day(14, 23), calendar: berlin) == .open)
        }
    }
}
