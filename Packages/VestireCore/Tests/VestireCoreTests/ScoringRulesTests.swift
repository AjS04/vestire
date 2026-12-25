import Foundation
import Testing
@testable import VestireCore

private let berlin: Calendar = {
    var calendar = Calendar(identifier: .gregorian)
    calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
    return calendar
}()

private func date(_ month: Int, _ day: Int, hour: Int = 8) -> Date {
    berlin.date(from: DateComponents(year: 2026, month: month, day: day, hour: hour))!
}

private func item(
    _ name: String, _ category: ClothingCategory, _ hex: String = "#8A8C90", _ seasons: Set<Season> = Set(Season.allCases)
) -> EngineItem {
    EngineItem(name: name, category: category, seasons: seasons, colorHex: hex)
}

private func dry(_ temperature: Double) -> WeatherContext { WeatherContext(temperatureC: temperature, isRaining: false) }

private func ids(_ items: [EngineItem]) -> Set<UUID> { Set(items.map(\.id)) }

/// The scoring rules V1–V6 of #129, V7 of #150 and V8 of #151, one test per rule. Season is winter unless the test
/// says otherwise.
@Suite("OutfitEngine · scoring rules (H-01)")
struct ScoringRulesTests {
    private let samples = EngineAnalysisTests.wardrobe

    private func request(
        _ weather: WeatherContext? = dry(16), on date: Date = date(12, 14), palette: Set<ColorFamily> = [], weight: Int = 2,
        recentlyWorn: Set<UUID> = [], recentOutfits: Set<Set<UUID>> = [], wornLately: Set<UUID> = []
    ) -> OutfitRequest {
        OutfitRequest(
            date: date, weather: weather, palette: palette, paletteWeight: weight,
            recentlyWorn: recentlyWorn, recentOutfits: recentOutfits, wornLately: wornLately, calendar: berlin
        )
    }

    private func names(_ wardrobe: [EngineItem], _ request: OutfitRequest) -> Set<String> {
        Set(OutfitEngine.suggestions(from: wardrobe, request: request, limit: .max).flatMap(\.items).map(\.name))
    }

    // MARK: V1

    @Test("V1: +1 per item of the current season")
    func seasonPoints() {
        let winter = item("Pullover", .oberteil, "#8A8C90", [.winter]), summer = item("Hemd", .oberteil, "#8A8C90", [.sommer])
        let trousers = item("Hose", .hose)
        // +2 for calm colours in both cases.
        #expect(OutfitEngine.score([winter, trousers], request: request()) == 4)
        #expect(OutfitEngine.score([summer, trousers], request: request()) == 3)
    }

    @Test("V1: with weather, the temperature decides what is possible, not the season", arguments: [
        (11.9, ["Winter", "Herbst", "Immer"]),
        (12.0, ["Winter", "Herbst", "Frühling", "Sommer", "Immer"]),
        (20.0, ["Winter", "Herbst", "Frühling", "Sommer", "Immer"]),
        (20.1, ["Frühling", "Sommer", "Immer"]),
    ] as [(Double, Set<String>)])
    func temperatureGuard(temperature: Double, tops: Set<String>) {
        let wardrobe = Season.allCases.map { item($0.label, .oberteil, "#8A8C90", [$0]) } + [item("Immer", .oberteil), item("Hose", .hose)]
        #expect(names(wardrobe, request(dry(temperature))) == tops.union(["Hose"]))
    }

    @Test("V1: without weather only items of the season, and all items if that gives nothing")
    func withoutWeather() {
        let pullover = item("Pullover", .oberteil, "#8A8C90", [.winter]), shirt = item("Hemd", .oberteil, "#8A8C90", [.sommer])
        #expect(names([pullover, shirt, item("Hose", .hose)], request(nil)) == ["Pullover", "Hose"])
        #expect(names([shirt, item("Shorts", .hose, "#8A8C90", [.sommer]), item("Schuhe", .schuhe)], request(nil))
            == ["Hemd", "Shorts", "Schuhe"])
    }

    @Test("V1: if nothing suits the temperature, there is still an outfit")
    func temperatureFallback() {
        let summerOnly = [item("Hemd", .oberteil, "#8A8C90", [.sommer]), item("Shorts", .hose, "#8A8C90", [.sommer]), item("Schuhe", .schuhe)]
        #expect(names(summerOnly, request(dry(0))) == ["Hemd", "Shorts", "Schuhe"])
    }

    @Test("'Passt zum …' appears only if every item is marked for the season", arguments: [3, 7, 10, 12], [nil, 6.0, 16.0, 25.0])
    func seasonReason(month: Int, temperature: Double?) {
        let request = request(temperature.map(dry), on: date(month, 14))
        let outfits = OutfitEngine.suggestions(from: samples, request: request, limit: .max)
            + samples.flatMap { OutfitEngine.suggestions(containing: $0.id, from: samples, request: request) }
            + OutfitEngine.alternatives(to: [], from: samples, request: request, minimum: 20, limit: 20)
        #expect(!outfits.isEmpty)
        for outfit in outfits {
            #expect(outfit.reasons.contains("Passt zum \(request.season.label)")
                == outfit.items.allSatisfy { $0.seasons.contains(request.season) })
        }
    }

    // MARK: V2

    @Test("V2: dark, muted blue trousers are neutral, other blue items are not", arguments: [
        ("#2E3A59", ClothingCategory.hose, 0), ("#1F2A44", .hose, 0), ("#3B4A6B", .hose, 0),
        ("#2F4F86", .hose, 1), ("#8FB0D0", .hose, 1), ("#5E8B5A", .hose, 1),
        ("#2E3A59", .oberteil, 1), ("#2E3A59", .rock, 1),
    ])
    func denim(hex: String, category: ClothingCategory, accents: Int) {
        #expect(OutfitEngine.accentFamilies(of: [item("Teil", category, hex)]).count == accents)
    }

    @Test("V2: a green shirt with jeans is as calm as with grey trousers, and jeans still match a blue palette")
    func denimScore() {
        let shirt = item("Shirt", .oberteil, "#9CAF88"), jeans = item("Jeans", .hose, "#2E3A59"), grey = item("Hose", .hose)
        #expect(OutfitEngine.score([shirt, jeans], request: request()) == OutfitEngine.score([shirt, grey], request: request()))
        #expect(OutfitEngine.score([shirt, jeans], request: request(palette: [.blau]))
            == OutfitEngine.score([shirt, jeans], request: request()) + 2)
    }

    // MARK: V3

    @Test("V3: +2 for shoes for the cold season in jacket weather", arguments: [
        (dry(11.9), 2), (WeatherContext(temperatureC: 18, isRaining: true), 2), (dry(12), 0), (nil, 0),
    ] as [(WeatherContext?, Int)])
    func shoes(weather: WeatherContext?, points: Int) {
        func score(_ seasons: Set<Season>, _ category: ClothingCategory = .schuhe) -> Int {
            // Without the season point of V1, so only V3 is measured.
            OutfitEngine.score([item("Teil", category, "#8A8C90", seasons)], request: request(weather))
                - 2 - (seasons.contains(.winter) ? 1 : 0)
        }
        #expect(score([.herbst, .winter]) == points)
        #expect(score([.herbst]) == points)
        #expect(score([.fruehling, .winter]) == points)
        #expect(score(Set(Season.allCases)) == 0)
        #expect(score([.fruehling]) == 0)
        #expect(score([.herbst, .winter], .jacke) == 0)
    }

    @Test("V3: the forecast counts like rain, so the outfit doesn't change when the rain starts")
    func rainLater() {
        let later = WeatherContext(temperatureC: 16, isRaining: false, rainStartsAt: date(12, 14, hour: 15))
        let now = WeatherContext(temperatureC: 16, isRaining: true)
        #expect(OutfitEngine.suggestions(from: samples, request: request(later), limit: .max).map(\.id)
            == OutfitEngine.suggestions(from: samples, request: request(now, on: date(12, 14, hour: 15)), limit: .max).map(\.id))
    }

    // MARK: V4

    @Test("V4: −4 for exactly the same combination, on top of −3 per item")
    func repeatedOutfit() {
        let top = item("Pullover", .oberteil), trousers = item("Hose", .hose), shoes = item("Schuhe", .schuhe)
        let worn = ids([top, trousers, shoes])
        let fresh = OutfitEngine.score([top, trousers, shoes], request: request())
        #expect(OutfitEngine.score([top, trousers, shoes], request: request(recentOutfits: [worn])) == fresh - 4)
        #expect(OutfitEngine.score([top, trousers, shoes], request: request(recentlyWorn: worn, recentOutfits: [worn])) == fresh - 13)
        #expect(OutfitEngine.score([top, trousers], request: request(recentOutfits: [worn]))
            == OutfitEngine.score([top, trousers], request: request()))
    }

    @Test("V4: other shoes are chosen instead of repeating the outfit")
    func repeatedOutfitChangesShoes() throws {
        let base = [item("Pullover", .oberteil), item("Hose", .hose)]
        let sneakers = item("Sneaker", .schuhe), boots = item("Stiefel", .schuhe)
        for (worn, other) in [(sneakers, boots), (boots, sneakers)] {
            let top = try #require(OutfitEngine.suggest(
                from: base + [sneakers, boots], request: request(recentOutfits: [ids(base + [worn])])
            ))
            #expect(top.items.last == other)
        }
    }

    @Test("V4: the last 7 days count, today doesn't")
    func recentOutfits() {
        let a = Set([UUID(), UUID()]), b = Set([UUID(), UUID()]), c = Set([UUID(), UUID()]), d = Set([UUID(), UUID()])
        let records = [
            WearRecord(date: date(12, 14, hour: 1), itemIDs: a), WearRecord(date: date(12, 13, hour: 23), itemIDs: b),
            WearRecord(date: date(12, 7, hour: 0), itemIDs: c), WearRecord(date: date(12, 6, hour: 23), itemIDs: d),
        ]
        #expect(WearTracker.recentOutfits(before: date(12, 14, hour: 18), days: 7, in: records, calendar: berlin) == [b, c])
    }

    // MARK: V5

    @Test("V5: at most two items give palette points", arguments: [(2, [2, 4, 4, 4]), (1, [1, 2, 2, 2])])
    func paletteCap(weight: Int, points: [Int]) {
        let outfit = [item("A", .oberteil), item("B", .hose), item("C", .jacke), item("D", .schuhe)]
        for count in 1...4 {
            let items = Array(outfit.prefix(count))
            #expect(OutfitEngine.score(items, request: request(palette: [.grau], weight: weight))
                - OutfitEngine.score(items, request: request()) == points[count - 1])
        }
    }

    // MARK: V6

    /// Four tops with the scores 5, 4, 3 and 2 (season point, recently worn, palette).
    @Test("V6: outfits within 2 points of the best take turns, the rest follow by score")
    func nearTies() {
        let trousers = item("Hose", .hose)
        let best = item("Bestes", .oberteil, "#5E8B5A"), close = item("Knapp", .oberteil), far = item("Weit", .oberteil)
        let farthest = item("Weiter", .oberteil, "#8A8C90", [.sommer])
        var firsts: Set<String> = []
        for day in 1...28 {
            // Best 6, close 4, far 1, farthest 0.
            let request = request(on: date(12, day), palette: [.gruen], recentlyWorn: [far.id, farthest.id])
            let ranked = OutfitEngine.suggestions(from: [best, close, far, farthest, trousers], request: request, limit: .max)
            #expect(ranked.map(\.score).sorted(by: >) == [6, 4, 1, 0])
            #expect(ranked.suffix(2).map(\.items[0].name) == ["Weit", "Weiter"])
            #expect(ranked.map(\.id) == OutfitEngine.suggestions(
                from: [trousers, farthest, far, close, best], request: request, limit: .max).map(\.id))
            firsts.insert(ranked[0].items[0].name)
        }
        #expect(firsts == ["Bestes", "Knapp"])
    }

    @Test("V6: with a required item, only outfits with it decide what the best score is")
    func nearTiesWithItem() {
        let dress = item("Kleid", .kleid, "#5E8B5A"), top = item("Pullover", .oberteil), skirt = item("Rock", .rock)
        let trousers = item("Hose", .hose, "#5E8B5A")
        // The dress would be the best outfit, but it can't contain the pullover.
        let request = request(palette: [.gruen], recentlyWorn: [top.id])
        let ranked = OutfitEngine.suggestions(containing: top.id, from: [dress, top, skirt, trousers], request: request)
        let best = ranked.map(\.score).max()!
        #expect(ranked.count == 2)
        #expect(ranked.allSatisfy { $0.score >= best - 2 })
        let leads = Set((1...28).map { day in
            OutfitEngine.suggestions(containing: top.id, from: [dress, top, skirt, trousers], request: OutfitRequest(
                date: date(12, day), weather: dry(16), palette: [.gruen], recentlyWorn: [top.id], calendar: berlin
            ))[0].items[1].name
        })
        #expect(leads == ["Rock", "Hose"])
    }

    // MARK: V7

    @Test("V7: +3 once if a garment was not worn in the last 28 days, nothing without a wear history")
    func longUnworn() {
        let top = item("Pullover", .oberteil), trousers = item("Hose", .hose), shoes = item("Schuhe", .schuhe)
        let outfit = [top, trousers, shoes]
        func bonus(_ worn: [EngineItem]) -> Int {
            OutfitEngine.score(outfit, request: request(wornLately: ids(worn))) - OutfitEngine.score(outfit, request: request())
        }
        #expect(bonus([]) == 0)
        #expect(bonus(outfit) == 0)
        #expect(bonus([top, trousers]) == 3)
        #expect(bonus([top]) == 3)
        #expect(bonus([item("Anderes", .kleid)]) == 3)
    }

    @Test("V7: no bonus for three or more accent colours, so the outfits stay calm")
    func longUnwornStaysCalm() {
        let red = item("Rot", .oberteil, "#C0392B"), green = item("Grün", .hose, "#5E8B5A"), yellow = item("Gelb", .schuhe, "#E3B23C")
        let worn = ids([red])
        #expect(OutfitEngine.score([red, green], request: request(wornLately: worn)) == OutfitEngine.score([red, green], request: request()) + 3)
        #expect(OutfitEngine.score([red, green, yellow], request: request(wornLately: worn))
            == OutfitEngine.score([red, green, yellow], request: request()))
    }

    @Test("V7: of the near-ties, outfits with such a garment come first, then the hash of the day decides")
    func longUnwornFirst() {
        let trousers = item("Hose", .hose), worn = (1...6).map { item("Getragen \($0)", .oberteil) }
        // Two points below the others with the bonus: out of season, and −3 worn yesterday with something else.
        let due = [item("Lange nicht A", .oberteil, "#8A8C90", [.sommer]), item("Lange nicht B", .oberteil, "#8A8C90", [.sommer])]
        var firsts: Set<String> = []
        for day in 1...28 {
            let request = request(on: date(12, day), palette: [], recentlyWorn: [], wornLately: ids(worn + [trousers]))
            let ranked = OutfitEngine.suggestions(from: worn + due + [trousers], request: request, limit: .max)
            #expect(Set(ranked.prefix(2).map(\.items[0].name)) == ["Lange nicht A", "Lange nicht B"])
            firsts.insert(ranked[0].items[0].name)
        }
        #expect(firsts == ["Lange nicht A", "Lange nicht B"])
    }

    @Test("V7: of these, outfits with at most one accent colour come first")
    func longUnwornCalmFirst() {
        let trousers = item("Grüne Hose", .hose, "#5E8B5A")
        let calm = (1...3).map { item("Grau \($0)", .oberteil, "#8A8C90") }, red = (1...3).map { item("Rot \($0)", .oberteil, "#C0392B") }
        for day in 1...14 {
            // Two points apart (colour harmony), so near-ties.
            let ranked = OutfitEngine.suggestions(from: red + calm + [trousers], request: request(on: date(12, day), wornLately: ids([trousers])), limit: .max)
            #expect(ranked.count == 6)
            #expect(ranked.prefix(3).allSatisfy { $0.items[0].name.hasPrefix("Grau") }, "\(day)")
        }
    }

    @Test("V7: before that, in jacket weather, outfits with shoes for it")
    func longUnwornWarmShoesFirst() {
        // Equally good today: the boots were worn yesterday, the ballerinas are not for winter.
        let boots = item("Stiefel", .schuhe, "#4A3326", [.herbst, .winter]), ballerinas = item("Ballerinas", .schuhe, "#1A1A1A", [.fruehling, .sommer, .herbst])
        let trousers = item("Hose", .hose), tops = (1...6).map { item("Pullover \($0)", .oberteil) }
        var firsts: Set<String> = []
        for day in 1...14 {
            let request = request(dry(6), on: date(12, day), recentlyWorn: ids([boots]), wornLately: ids([boots, ballerinas, trousers]))
            let shoes = OutfitEngine.suggestions(from: tops + [trousers, boots, ballerinas], request: request, limit: .max).map { $0.items.last?.name }
            let warm = shoes.filter { $0 == "Stiefel" }.count
            #expect(shoes.prefix(warm).allSatisfy { $0 == "Stiefel" }, "\(day): \(shoes)")
            firsts.formUnion(shoes.compactMap { $0 })
        }
        #expect(firsts == ["Stiefel", "Ballerinas"])
    }

    @Test("V7: 28 calendar days count, today doesn't")
    func wornLately() {
        let a = Set([UUID()]), b = Set([UUID()]), c = Set([UUID()])
        let records = [
            WearRecord(date: date(12, 29, hour: 1), itemIDs: a), WearRecord(date: date(12, 1, hour: 0), itemIDs: b),
            WearRecord(date: berlin.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: 23))!, itemIDs: c),
        ]
        #expect(OutfitRequest.longUnwornDays == 28)
        #expect(WearTracker.recentlyWorn(
            before: date(12, 29, hour: 18), days: OutfitRequest.longUnwornDays, in: records, calendar: berlin
        ) == b)
    }

    // MARK: V8

    private func piece(_ name: String, _ category: ClothingCategory, _ traits: GarmentTraits = GarmentTraits()) -> EngineItem {
        EngineItem(name: name, category: category, seasons: Set(Season.allCases), colorHex: "#8A8C90", traits: traits)
    }

    /// What the details change, compared to the same piece without any.
    private func points(_ category: ClothingCategory, _ traits: GarmentTraits, _ weather: WeatherContext?) -> Int {
        OutfitEngine.score([piece("Teil", category, traits)], request: request(weather))
            - OutfitEngine.score([piece("Teil", category)], request: request(weather))
    }

    @Test("V8: −3 below 12 °C for airy pieces", arguments: [
        (ClothingCategory.oberteil, GarmentTraits(sleeve: .aermellos)), (.kleid, GarmentTraits(sleeve: .traeger)),
        (.oberteil, GarmentTraits(neckline: .neckholder)), (.oberteil, GarmentTraits(neckline: .schulterfrei)),
        (.kleid, GarmentTraits(neckline: .traegerlos)), (.oberteil, GarmentTraits(length: .cropped)),
        (.hose, GarmentTraits(kind: .shorts)), (.hose, GarmentTraits(length: .kurz)),
        (.rock, GarmentTraits(length: .mini)), (.kleid, GarmentTraits(length: .mini)),
    ])
    func airyInTheCold(category: ClothingCategory, traits: GarmentTraits) {
        #expect(points(category, traits, dry(11.9)) == -3)
        #expect(points(category, traits, dry(12)) == 0)
        #expect(points(category, traits, dry(25)) == 0)
        #expect(points(category, traits, nil) == 0)
    }

    @Test("V8: −3 above 20 °C for a turtleneck")
    func turtleneckInTheHeat() {
        let traits = GarmentTraits(kind: .pullover, neckline: .rollkragen, sleeve: .langarm)
        #expect(points(.oberteil, traits, dry(20.1)) == -3)
        #expect(points(.oberteil, traits, dry(20)) == 0)
        #expect(points(.oberteil, traits, dry(0)) == 0)
        #expect(points(.oberteil, traits, nil) == 0)
    }

    @Test("V8: once per piece, but for every such piece")
    func oncePerPiece() {
        let top = GarmentTraits(kind: .top, neckline: .neckholder, sleeve: .aermellos, length: .cropped)
        let shorts = GarmentTraits(kind: .shorts, length: .kurz)
        #expect(points(.oberteil, top, dry(5)) == -3)
        #expect(OutfitEngine.score([piece("Top", .oberteil, top), piece("Shorts", .hose, shorts)], request: request(dry(5)))
            == OutfitEngine.score([piece("Top", .oberteil), piece("Shorts", .hose)], request: request(dry(5))) - 6)
    }

    @Test("V8: no other detail costs anything", arguments: [0.0, 16.0, 30.0])
    func otherDetails(temperature: Double) {
        let kinds = ClothingKind.allCases.filter { $0 != .shorts }.map { ($0.category, GarmentTraits(kind: $0)) }
        let necklines: [Neckline] = [.rundhals, .v, .u, .karree, .stehkragen, .hemdkragen]
        let sleeves: [SleeveLength] = [.kurzarm, .dreiviertelarm, .langarm]
        let lengths: [(ClothingCategory, GarmentLength)] = [
            (.oberteil, .normal), (.oberteil, .lang), (.hose, .siebenAchtel), (.hose, .lang), (.rock, .knielang), (.rock, .midi), (.kleid, .maxi),
        ]
        let all = kinds + necklines.map { (.oberteil, GarmentTraits(neckline: $0)) } + sleeves.map { (.kleid, GarmentTraits(sleeve: $0)) }
            + lengths.map { ($0.0, GarmentTraits(length: $0.1)) }
        for (category, traits) in all { #expect(points(category, traits, dry(temperature)) == 0, "\(category) \(traits.summary ?? "")") }
    }

    @Test("V8: a score, never a filter: the warm piece comes first every day, the airy one stays in the list")
    func onlyAScore() {
        let warm = piece("Pullover", .oberteil), airy = piece("Top", .oberteil, GarmentTraits(sleeve: .aermellos))
        let trousers = piece("Hose", .hose), shoes = piece("Schuhe", .schuhe)
        for day in 1...28 {
            let outfits = OutfitEngine.suggestions(from: [airy, warm, trousers, shoes], request: request(dry(3), on: date(12, day)), limit: .max)
            #expect(outfits.map(\.items[0].name) == ["Pullover", "Top"])
        }
        #expect(names([airy, piece("Shorts", .hose, GarmentTraits(kind: .shorts)), shoes], request(dry(3))) == ["Top", "Shorts", "Schuhe"])
    }

    @Test("V8 and V7: a piece gets its turn in weather it is made for")
    func turnInTheRightWeather() {
        let warm = (1...3).map { piece("Pullover \($0)", .oberteil) }, airy = piece("Top", .oberteil, GarmentTraits(sleeve: .aermellos))
        let trousers = piece("Hose", .hose), wardrobe = warm + [airy, trousers]
        // Everything but the top was worn in the last 28 days.
        func first(_ temperature: Double, _ day: Int) -> String? {
            OutfitEngine.suggest(from: wardrobe, request: request(dry(temperature), on: date(12, day), wornLately: ids(warm + [trousers])))?.items[0].name
        }
        for day in 1...14 {
            #expect(first(5, day) != "Top")
            #expect(first(16, day) == "Top")
        }
    }

    /// Shoes and jackets: only the best ones of the day are listed, so they are covered by `EngineAnalysisTests`.
    @Test("The colour profile only orders: every top, bottom and dress stays in the suggestions", arguments: ColorType.allCases, [nil, 6.0, 16.0, 25.0])
    func paletteOnlyOrders(type: ColorType, temperature: Double?) {
        for wardrobe in [samples, EngineAnalysisTests.largeWardrobe] {
            let garments = Set(wardrobe.filter { ![.schuhe, .jacke].contains($0.category) }.map(\.name))
            let without = names(wardrobe, request(temperature.map(dry))).intersection(garments)
            #expect(!without.isEmpty)
            #expect(names(wardrobe, request(temperature.map(dry), palette: type.colorFamilies)).intersection(garments) == without)
        }
    }

    // MARK: Checks of #129

    /// Berlin is ahead of GMT, and by another hour in summer.
    @Test("The outfit stays the same all day, also after wearing it and with an appointment",
          arguments: [7, 12], [nil, 6.0, 16.0, 25.0])
    func stableDuringTheDay(month: Int, temperature: Double?) throws {
        var history = [
            WearRecord(date: date(month, 8), itemIDs: ids([samples[1], samples[3], samples[9]])),
            WearRecord(date: date(month, 13), itemIDs: ids([samples[1], samples[4], samples[10]])),
        ]
        func top(_ hour: Int) throws -> OutfitSuggestion {
            let now = date(month, 14, hour: hour)
            return try #require(OutfitEngine.suggest(from: samples, request: OutfitRequest(
                date: now, weather: temperature.map(dry), occasion: hour > 12 ? "Meeting" : nil,
                recentlyWorn: WearTracker.recentlyWorn(before: now, days: 3, in: history, calendar: berlin),
                recentOutfits: WearTracker.recentOutfits(before: now, days: 7, in: history, calendar: berlin), calendar: berlin
            )))
        }
        let morning = try top(0)
        history.append(WearRecord(date: date(month, 14, hour: 7), itemIDs: ids(morning.items)))
        for hour in [1, 2, 7, 12, 18, 23] { #expect(try top(hour).id == morning.id) }
    }

    @Test("'Anderes Outfit' never offers the current outfit again", arguments: [3, 7, 10, 12], [nil, 6.0, 16.0, 25.0])
    func alternativesDiffer(month: Int, temperature: Double?) {
        for day in 1...28 {
            let request = request(temperature.map(dry), on: date(month, day), palette: ColorType.winter.colorFamilies)
            for current in OutfitEngine.suggestions(from: samples, request: request, limit: 6) {
                let options = OutfitEngine.options(
                    alternativesTo: current.items.map(\.id), from: samples, records: [], request: request
                ).map { ids($0.outfit.items) }
                #expect(options.first == ids(current.items))
                #expect(options.count >= 3)
                #expect(Set(options).count == options.count)
            }
        }
    }
}
