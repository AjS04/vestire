import Foundation
import Testing
@testable import VestireCore

/// Analysis of the outfit suggestions, for three kinds of weather. Each day the top suggestion is worn
/// ("Anziehen"), as in the app: items worn in the last 3 days, outfits worn in the last 7 and the garments of
/// the last 28 count. The top suggestion of the same day without any wearing is measured, too.
///
/// - #117, #129: the twelve sample items for 14 days, with and without a colour profile: enough variety?
/// - #150: 28 days, without a profile and with all four colour types, also with a wardrobe of 30 garments:
///   does every garment get its turn?
/// - #151: the same 30 garments with details: do sleeveless tops stay out of the cold and turtlenecks out of the heat?
/// - #152: the same with 14 accessories: do they get their turn, and do the clothes stay the same?
///
/// Run `ENGINE_ANALYSIS_OUT=<file> swift test --filter EngineAnalysis` to write the raw tables as Markdown
/// (`docs/beleg/engine-analyse.md` quotes them).
@Suite("Engine analysis")
struct EngineAnalysisTests {
    struct Scenario: Sendable {
        let name: String
        let start: DateComponents
        let weather: WeatherContext
        /// A garment suits the weather when it is marked for one of these and its details don't say otherwise,
        /// an accessory by its own rules: the weather (`OutfitEngine.isAccessory(_:suitableFor:)`), and a top or a
        /// dress for this weather that it goes with (`OutfitEngine.goes(_:with:)`).
        let seasons: Set<Season>
        let needsJacket: Bool

        func suits(_ item: EngineItem, in wardrobe: [EngineItem]) -> Bool {
            if item.category == .accessoire {
                let date = EngineAnalysisTests.calendar.date(from: start)!
                return OutfitEngine.isAccessory(
                    item, suitableFor: OutfitRequest(date: date, weather: weather, calendar: EngineAnalysisTests.calendar)
                ) && wardrobe.contains {
                    [.oberteil, .kleid].contains($0.category) && suits($0, in: wardrobe) && OutfitEngine.goes(item, with: [$0])
                }
            }
            return !item.seasons.isDisjoint(with: seasons) && (needsJacket || item.category != .jacke)
                && !item.isWrong(for: weather.temperatureC)
        }
    }

    static let scenarios = [
        Scenario(name: "Kalt + Regen (6 °C), Winter ab 21.12.2026",
                 start: DateComponents(year: 2026, month: 12, day: 21, hour: 8),
                 weather: WeatherContext(temperatureC: 6, isRaining: true), seasons: [.herbst, .winter], needsJacket: true),
        Scenario(name: "Mild + trocken (15 °C), Frühling ab 05.04.2027",
                 start: DateComponents(year: 2027, month: 4, day: 5, hour: 8),
                 weather: WeatherContext(temperatureC: 15, isRaining: false), seasons: Set(Season.allCases), needsJacket: false),
        Scenario(name: "Warm (25 °C), Sommer ab 05.07.2027",
                 start: DateComponents(year: 2027, month: 7, day: 5, hour: 8),
                 weather: WeatherContext(temperatureC: 25, isRaining: false), seasons: [.fruehling, .sommer], needsJacket: false),
    ]

    static let profiles: [ColorType?] = [nil] + ColorType.allCases.map(Optional.some)

    /// Same rows as `ClothingItem.makeSamples`, with fixed IDs so the per-day tie-breaker is reproducible.
    static let wardrobe: [EngineItem] = ClothingItem.makeSamples().enumerated().map { index, item in
        EngineItem(
            id: UUID(uuidString: String(format: "00000000-0000-0000-0000-%012d", index + 1))!,
            name: item.name, category: item.category, seasons: item.seasons, colorHex: item.colorHex
        )
    }

    /// 30 garments in many colours. The twelve samples are so few that "worn in the last 3 days" alone already
    /// brings every garment forward; a real wardrobe has several garments of every kind in the palette.
    static let largeWardrobe: [EngineItem] = {
        let all = Set(Season.allCases), warm: Set<Season> = [.fruehling, .sommer], cold: Set<Season> = [.herbst, .winter]
        let between: Set<Season> = [.fruehling, .herbst]
        let rows: [(String, ClothingCategory, String, Set<Season>)] = [
            ("Weißes Leinenhemd", .oberteil, "#F5F2EA", warm), ("Marine Strickpullover", .oberteil, "#1F2A44", cold),
            ("Salbeigrünes T-Shirt", .oberteil, "#9CAF88", warm), ("Schwarzer Rollkragen", .oberteil, "#1A1A1A", cold),
            ("Rotes Top", .oberteil, "#C0392B", warm), ("Gelbe Bluse", .oberteil, "#E3B23C", warm),
            ("Rosa Bluse", .oberteil, "#D98BA3", all), ("Graues Sweatshirt", .oberteil, "#8A8C90", cold),
            ("Lila Cardigan", .oberteil, "#7D5BA6", cold), ("Orange Pullover", .oberteil, "#D9742B", cold),
            ("Weißes T-Shirt", .oberteil, "#FFFFFF", all), ("Blaue Bluse", .oberteil, "#5B84B1", all),
            ("Dunkle Jeans", .hose, "#2E3A59", all), ("Camel Chino", .hose, "#C19A6B", between),
            ("Schwarze Stoffhose", .hose, "#1A1A1A", all), ("Weiße Leinenhose", .hose, "#F4F3EF", warm),
            ("Rote Cordhose", .hose, "#9E2B25", cold), ("Plisseerock", .rock, "#8E6C8A", between),
            ("Jeansrock", .rock, "#5B7DA8", warm), ("Grüner Midirock", .rock, "#4F7A4A", all),
            ("Terracotta-Kleid", .kleid, "#C4663B", warm), ("Gelbes Sommerkleid", .kleid, "#F0C24B", warm),
            ("Strickkleid", .kleid, "#B5485D", cold), ("Wollmantel", .jacke, "#6B4E3D", cold),
            ("Regenjacke", .jacke, "#3E5C76", between), ("Rote Daunenjacke", .jacke, "#B03A2E", cold),
            ("Weiße Sneaker", .schuhe, "#F4F3EF", all), ("Lederstiefel", .schuhe, "#4A3326", cold),
            ("Schwarze Ballerinas", .schuhe, "#1A1A1A", [.fruehling, .sommer, .herbst]), ("Rote Pumps", .schuhe, "#B3261E", all),
        ]
        return rows.enumerated().map { index, row in
            EngineItem(id: UUID(uuidString: String(format: "00000000-0000-0000-0001-%012d", index + 1))!,
                       name: row.0, category: row.1, seasons: row.3, colorHex: row.2)
        }
    }()

    /// `largeWardrobe` with details, same IDs. Three tops are marked for all seasons although they are not made
    /// for every weather: two for the warm days, one for the cold ones.
    static let detailedWardrobe: [EngineItem] = {
        let traits: [String: GarmentTraits] = [
            "Rosa Bluse": GarmentTraits(kind: .bluse, sleeve: .aermellos),
            "Weißes T-Shirt": GarmentTraits(kind: .tshirt, sleeve: .kurzarm, length: .cropped),
            "Blaue Bluse": GarmentTraits(kind: .bluse, neckline: .rollkragen),
            "Schwarzer Rollkragen": GarmentTraits(kind: .pullover, neckline: .rollkragen, sleeve: .langarm),
            "Rotes Top": GarmentTraits(kind: .top, neckline: .neckholder, sleeve: .aermellos),
            "Weißes Leinenhemd": GarmentTraits(kind: .hemd, neckline: .hemdkragen, sleeve: .langarm, length: .normal),
            "Dunkle Jeans": GarmentTraits(kind: .jeans, length: .lang),
            "Grüner Midirock": GarmentTraits(length: .midi),
            "Gelbes Sommerkleid": GarmentTraits(kind: .sommerkleid, sleeve: .traeger, length: .mini),
            "Strickkleid": GarmentTraits(kind: .strickkleid, neckline: .rundhals, sleeve: .langarm, length: .knielang),
        ]
        return largeWardrobe.map { item in
            EngineItem(id: item.id, name: item.name, category: item.category, seasons: item.seasons, colorHex: item.colorHex,
                       traits: traits[item.name] ?? GarmentTraits())
        }
    }()

    /// Every Art once, two scarves and a hair band without an Art; half of them in accent colours.
    static let accessories: [EngineItem] = {
        let all = Set(Season.allCases)
        let rows: [(String, ClothingKind?, String, Set<Season>)] = [
            ("Roter Schal", .schal, "#B3261E", all), ("Grauer Schal", .schal, "#8A8C90", all), ("Blaue Mütze", .muetze, "#5B84B1", all),
            ("Schwarze Handschuhe", .handschuhe, "#1A1A1A", all), ("Sonnenbrille", .sonnenbrille, "#1A1A1A", all),
            ("Strohhut", .hut, "#E8DECA", all), ("Braune Tasche", .tasche, "#6B4E3D", all), ("Grüne Tasche", .tasche, "#4F7A4A", all),
            ("Gürtel", .guertel, "#1A1A1A", all), ("Goldkette", .schmuck, "#E3B23C", all), ("Uhr", .uhr, "#8A8C90", all),
            ("Lila Tuch", .tuch, "#7D5BA6", all), ("Krawatte", .krawatte, "#1F2A44", all), ("Rosa Haarband", nil, "#D98BA3", all),
        ]
        return rows.enumerated().map { index, row in
            EngineItem(id: UUID(uuidString: String(format: "00000000-0000-0000-0002-%012d", index + 1))!,
                       name: row.0, category: .accessoire, seasons: row.3, colorHex: row.2, traits: GarmentTraits(kind: row.1))
        }
    }()

    static let fullWardrobe = detailedWardrobe + accessories

    static let recentDays = 3
    static let recentOutfitDays = 7
    static let days = 14
    static let longDays = 28

    struct Day {
        let date: Date
        let top: OutfitSuggestion
        /// Top suggestion of the same day when nothing had been worn before.
        let withoutWearing: OutfitSuggestion
        let candidates: Int
    }

    struct Run {
        let scenario: Scenario
        let type: ColorType?
        let wardrobe: [EngineItem]
        let days: [Day]

        var profile: String { type?.displayName ?? "ohne" }
        var name: String { "\(scenario.name), Profil: \(profile), \(wardrobe.count) Teile" }

        /// How often each garment that suits the weather is part of the suggestion.
        func turns(_ outfit: KeyPath<Day, OutfitSuggestion>) -> [(name: String, count: Int)] {
            let counts = Dictionary(grouping: days.flatMap { $0[keyPath: outfit].items }, by: \.id).mapValues(\.count)
            return wardrobe.filter { scenario.suits($0, in: wardrobe) }.map { ($0.name, counts[$0.id] ?? 0) }
        }

        func never(_ outfit: KeyPath<Day, OutfitSuggestion>) -> [String] { turns(outfit).filter { $0.count == 0 }.map(\.name) }
    }

    static var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Berlin")!
        return calendar
    }

    /// - Parameter takesTurns: `false` leaves out the garments of the last 28 days, which switches V7 off: the scoring before #150.
    static func simulate(
        _ scenario: Scenario, type: ColorType?, wardrobe: [EngineItem] = wardrobe, days count: Int = days, takesTurns: Bool = true
    ) -> Run {
        let calendar = calendar
        let start = calendar.date(from: scenario.start)!
        var worn: [WearRecord] = []
        var days: [Day] = []
        for offset in 0..<count {
            let date = calendar.date(byAdding: .day, value: offset, to: start)!
            func recent(_ days: Int) -> Set<UUID> { WearTracker.recentlyWorn(before: date, days: days, in: worn, calendar: calendar) }
            let wearing = OutfitRequest(
                date: date, weather: scenario.weather, palette: type?.colorFamilies ?? [], recentlyWorn: recent(recentDays),
                recentOutfits: WearTracker.recentOutfits(before: date, days: recentOutfitDays, in: worn, calendar: calendar),
                wornLately: takesTurns ? recent(OutfitRequest.longUnwornDays) : [], calendar: calendar
            )
            let fresh = OutfitRequest(date: date, weather: scenario.weather, palette: wearing.palette, calendar: calendar)
            let ranked = OutfitEngine.suggestions(from: wardrobe, request: wearing, limit: .max)
            guard let top = ranked.first, let withoutWearing = OutfitEngine.suggest(from: wardrobe, request: fresh) else { continue }
            days.append(Day(date: date, top: top, withoutWearing: withoutWearing, candidates: ranked.count))
            worn.append(WearRecord(date: date, itemIDs: Set(top.items.map(\.id)), combination: top.combination))
        }
        return Run(scenario: scenario, type: type, wardrobe: wardrobe, days: days)
    }

    static var runs: [Run] {
        scenarios.flatMap { scenario in [nil, .winter].map { simulate(scenario, type: $0) } }
    }

    /// 28 days for every weather and profile, computed side by side.
    private static func longRuns(_ wardrobe: [EngineItem], takesTurns: Bool = true) -> Task<[Run], Never> {
        let runs = scenarios.flatMap { scenario in
            profiles.map { type in
                Task { simulate(scenario, type: type, wardrobe: wardrobe, days: longDays, takesTurns: takesTurns) }
            }
        }
        return Task {
            var result: [Run] = []
            for run in runs { result.append(await run.value) }
            return result
        }
    }

    // Several tests look at the same runs, so each is computed only once.
    static let sampleRuns = longRuns(wardrobe)
    static let sampleRunsWithoutTurns = longRuns(wardrobe, takesTurns: false)
    static let largeRuns = longRuns(largeWardrobe)
    static let largeRunsWithoutTurns = longRuns(largeWardrobe, takesTurns: false)
    static let detailedRuns = longRuns(detailedWardrobe)
    static let fullRuns = longRuns(fullWardrobe)

    // MARK: - Measures

    struct Summary {
        var distinctOutfits = 0
        var mostRepeated = 0
        /// Days on which at least one item of the day before is suggested again.
        var daysWithRepeatedItem = 0
        var repeatedItemDays = 0
        var neverSuggested: [String] = []
        /// Outfits with three or more non-neutral colour families (engine: −2).
        var clashing = 0
        /// Outfits with exactly two non-neutral colour families (no harmony bonus).
        var twoAccents = 0
        /// With a profile: outfits without any colour of the palette.
        var outsidePalette = 0
        /// In jacket weather: outfits without shoes for the cold season.
        var lightShoes = 0
        /// Day-to-day changes of the top suggestion with wearing, and without (13 possible).
        var changesWithWearing = 0
        var changesWithoutWearing = 0
        /// Different top suggestions when "Anziehen" is never tapped.
        var distinctWithoutWearing = 0
    }

    /// The clothes: the same ones with another accessory are no new outfit.
    static func ids(_ outfit: OutfitSuggestion) -> Set<UUID> { outfit.combination }

    static func accents(_ outfit: OutfitSuggestion) -> Int {
        OutfitEngine.accentFamilies(of: outfit.items).count
    }

    static func summarize(_ run: Run) -> Summary {
        var summary = Summary()
        let outfits = run.days.map { ids($0.top) }
        summary.distinctOutfits = Set(outfits).count
        summary.mostRepeated = Dictionary(grouping: outfits, by: { $0 }).values.map(\.count).max() ?? 0
        for (previous, day) in zip(run.days, run.days.dropFirst()) {
            let shared = ids(previous.top).intersection(ids(day.top)).count
            if shared > 0 { summary.daysWithRepeatedItem += 1 }
            summary.repeatedItemDays += shared
            if ids(previous.top) != ids(day.top) { summary.changesWithWearing += 1 }
            if ids(previous.withoutWearing) != ids(day.withoutWearing) { summary.changesWithoutWearing += 1 }
        }
        summary.distinctWithoutWearing = Set(run.days.map { ids($0.withoutWearing) }).count
        let used = Set(run.days.flatMap { $0.top.items.map(\.id) })
        summary.neverSuggested = run.wardrobe.filter { !used.contains($0.id) }.map(\.name)
        for day in run.days {
            switch accents(day.top) {
            case 3...: summary.clashing += 1
            case 2: summary.twoAccents += 1
            default: break
            }
            if let palette = run.type?.colorFamilies, !day.top.items.contains(where: { $0.colorFamily.map(palette.contains) ?? false }) {
                summary.outsidePalette += 1
            }
            if run.scenario.needsJacket, !day.top.items.contains(where: \.isColdSeasonShoe) { summary.lightShoes += 1 }
        }
        return summary
    }

    /// Days with a piece that is too airy or too warm, going by the details, in or outside the wardrobe of this run.
    static func wrongDays(_ run: Run) -> Int {
        let wrong = Set(detailedWardrobe.filter { $0.isWrong(for: run.scenario.weather.temperatureC) }.map(\.id))
        return run.days.count { !wrong.isDisjoint(with: ids($0.top)) }
    }

    // MARK: - Tests

    @Test("Every day of every scenario gets an outfit, and the run is reproducible")
    func everyDayHasAnOutfit() {
        let first = Self.runs, second = Self.runs
        for run in first { #expect(run.days.count == Self.days, "\(run.name)") }
        #expect(first.map { $0.days.map { Self.ids($0.top) } } == second.map { $0.days.map { Self.ids($0.top) } })
    }

    /// The targets of #129. Summer with a profile reaches 4 instead of 5 without "Anziehen": reported in
    /// docs/beleg/engine-analyse.md, not tuned.
    @Test("Enough variety: worn daily at least 6 outfits and none more than 4 times, never worn at least 2 / 5 / 4")
    func variety() {
        for (run, distinctWithoutWearing) in zip(Self.runs, [2, 2, 5, 5, 4, 4]) {
            let summary = Self.summarize(run)
            #expect(summary.distinctOutfits >= 6, "\(run.name)")
            #expect(summary.mostRepeated <= 4, "\(run.name)")
            #expect(summary.distinctWithoutWearing >= distinctWithoutWearing, "\(run.name)")
        }
    }

    /// What the note on the colour profile promises: "Alle deine Teile bleiben in den Vorschlägen." (#150, #152)
    @Test("Worn daily, everything that suits the weather is suggested at least once in 28 days, in or outside the palette")
    func everythingGetsItsTurn() async {
        for runs in [Self.sampleRuns, Self.largeRuns, Self.detailedRuns, Self.fullRuns] {
            for run in await runs.value { #expect(run.never(\.top) == [], "\(run.name)") }
        }
    }

    @Test("Taking turns costs neither calm colours nor shoes for the weather")
    func turnsKeepColoursAndWeather() async {
        func total(_ measure: KeyPath<Summary, Int>, _ runs: [Run]) -> Int { runs.map { Self.summarize($0)[keyPath: measure] }.reduce(0, +) }
        let before = await Self.largeRunsWithoutTurns.value, after = await Self.largeRuns.value
        // The rule is needed: without it some garments never come.
        #expect(!before.flatMap { $0.never(\.top) }.isEmpty)
        #expect(total(\.clashing, after) <= total(\.clashing, before))
        #expect(total(\.twoAccents, after) <= total(\.twoAccents, before))
        #expect(total(\.lightShoes, after) <= total(\.lightShoes, before))
    }

    /// V8 is a score, so a day with such a piece stays possible: when everything else speaks for the outfit.
    @Test("Details: at most a quarter of the days with sleeveless tops in the cold and turtlenecks in the heat (#151)")
    func detailsSuitTheWeather() async {
        let runs = [await Self.largeRuns.value, await Self.detailedRuns.value]
        for scenario in [Self.scenarios[0], Self.scenarios[2]] {
            let days = runs.map { $0.filter { $0.scenario.name == scenario.name }.map(Self.wrongDays).reduce(0, +) }
            #expect(days[0] > 0, "\(scenario.name): nothing to improve")
            #expect(days[1] * 4 <= days[0], "\(scenario.name): \(days[0]) → \(days[1])")
        }
    }

    /// The accessory comes last, so 28 days with accessories have the same clothes as without (#152). The limit for
    /// two accent colours was decided on 25.12.2026; that each accessory gets its turn is part of `everythingGetsItsTurn`.
    @Test("Accessories change no clothes, bring no third accent colour, and two on at most 120 of 420 days")
    func accessoriesComeLast() async {
        let without = await Self.detailedRuns.value, with = await Self.fullRuns.value
        for (without, with) in zip(without, with) {
            #expect(with.days.map(\.top.clothes) == without.days.map(\.top.items), "\(with.name)")
            #expect(Self.summarize(with).clashing == Self.summarize(without).clashing, "\(with.name)")
        }
        #expect(with.map(\.days.count).reduce(0, +) == 420)
        #expect(with.map { Self.summarize($0).twoAccents }.reduce(0, +) <= 120)
    }

    @Test("Writes the raw tables when ENGINE_ANALYSIS_OUT is set")
    func writeReport() async throws {
        guard let path = ProcessInfo.processInfo.environment["ENGINE_ANALYSIS_OUT"] else { return }
        try await Self.report().write(toFile: path, atomically: true, encoding: .utf8)
    }

    // MARK: - Report

    static func report() async -> String {
        let format = DateFormatter()
        format.calendar = calendar
        format.timeZone = calendar.timeZone
        format.locale = Locale(identifier: "de_DE")
        format.dateFormat = "EE dd.MM."
        func names(_ outfit: OutfitSuggestion) -> String { outfit.items.map(\.name).joined(separator: ", ") }

        var lines = await turnsReport() + detailsReport() + accessoriesReport()
        lines += ["", "## Übersicht (14 Tage)", "",
                  "| Szenario | Profil | Verschiedene Outfits (von 14) | Häufigstes Outfit | Verschiedene ohne „Anziehen“ | Tage mit Teil vom Vortag (von 13) | Wiederholte Teile insgesamt | Wechsel der Top-Empfehlung mit „Anziehen“ / ohne (von 13) | ≥ 3 Akzentfarben | 2 Akzentfarben | Ohne Palettenfarbe | Nie vorgeschlagen |",
                  "|---|---|---|---|---|---|---|---|---|---|---|---|"]
        for run in runs {
            let s = summarize(run)
            lines.append("| \(run.scenario.name) | \(run.profile) | \(s.distinctOutfits) | \(s.mostRepeated)× | \(s.distinctWithoutWearing) | \(s.daysWithRepeatedItem) | \(s.repeatedItemDays) | \(s.changesWithWearing) / \(s.changesWithoutWearing) | \(s.clashing) | \(s.twoAccents) | \(run.type == nil ? "–" : "\(s.outsidePalette)") | \(s.neverSuggested.joined(separator: ", ")) |")
        }
        for run in runs {
            lines += ["", "## \(run.scenario.name) · Profil: \(run.profile)", "",
                      "| Tag | Top-Empfehlung (wird angezogen) | Punkte | Akzentfarben | Kandidaten | Ohne vorheriges Anziehen |",
                      "|---|---|---|---|---|---|"]
            for day in run.days {
                lines.append("| \(format.string(from: day.date)) | \(names(day.top)) | \(day.top.score) | \(accents(day.top)) | \(day.candidates) | \(names(day.withoutWearing)) |")
            }
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// 28 days (#152): which accessories come, and what they do to the colours.
    private static func accessoriesReport() async -> [String] {
        var lines = ["", "## Accessoires: 28 Tage, 30 Teile und 14 Accessoires, täglich „Anziehen“", "",
                     "| Wetterlage | Profil | Passende Accessoires | Nie vorgeschlagen | Seltenstes | Häufigstes | Tage mit Accessoire | ≥ 3 Akzentfarben | 2 Akzentfarben | Andere Kleidungsstücke |",
                     "|---|---|---|---|---|---|---|---|---|---|"]
        let names = Set(accessories.map(\.name))
        for (before, after) in zip(await detailedRuns.value, await fullRuns.value) {
            let (old, new) = (summarize(before), summarize(after))
            let turns = after.turns(\.top).filter { names.contains($0.name) }
            func label(_ turn: (name: String, count: Int)?) -> String { turn.map { "\($0.name) (\($0.count)×)" } ?? "–" }
            let changed = zip(before.days, after.days).count { $0.top.items != $1.top.clothes }
            lines.append("| \(after.scenario.name.components(separatedBy: ",")[0]) | \(after.profile) | \(turns.count) | \(turns.count { $0.count == 0 }) | \(label(turns.min { $0.count < $1.count })) | \(label(turns.max { $0.count < $1.count })) | \(after.days.count { $0.top.accessory != nil }) | \(old.clashing) → \(new.clashing) | \(old.twoAccents) → \(new.twoAccents) | \(changed) |")
        }
        return lines
    }

    /// 28 days (#151): the same garments without and with details, before and after V8.
    private static func detailsReport() async -> [String] {
        var lines = ["", "## Details (V8): 28 Tage, 30 Teile ohne und mit Angaben, täglich „Anziehen“", "",
                     "| Wetterlage | Profil | Tage mit zu luftigem oder zu warmem Teil | Passende Teile, nie vorgeschlagen | Verschiedene Outfits | ≥ 3 Akzentfarben | 2 Akzentfarben | Kälte: ohne Herbst-/Winterschuhe |",
                     "|---|---|---|---|---|---|---|---|"]
        for (before, after) in zip(await largeRuns.value, await detailedRuns.value) {
            let (old, new) = (summarize(before), summarize(after))
            let shoes = after.scenario.needsJacket ? "\(old.lightShoes) → \(new.lightShoes)" : "–"
            lines.append("| \(after.scenario.name.components(separatedBy: ",")[0]) | \(after.profile) | \(wrongDays(before)) → \(wrongDays(after)) | \(after.never(\.top).count) | \(old.distinctOutfits) → \(new.distinctOutfits) | \(old.clashing) → \(new.clashing) | \(old.twoAccents) → \(new.twoAccents) | \(shoes) |")
        }
        return lines
    }

    /// 28 days (#150), before and after V7.
    private static func turnsReport() async -> [String] {
        func list(_ names: [String]) -> String { names.isEmpty ? "–" : "\(names.count): " + names.joined(separator: ", ") }
        var lines: [String] = []
        for (withoutTurns, runs) in [(sampleRunsWithoutTurns, sampleRuns), (largeRunsWithoutTurns, largeRuns)] {
            let (all, allBefore) = (await runs.value, await withoutTurns.value)
            lines += ["", "## Kommt jedes Teil dran? 28 Tage, Schrank mit \(all[0].wardrobe.count) Teilen", "",
                      "| Wetterlage | Profil | Passende Kleidungsstücke | Täglich „Anziehen“, nie vorgeschlagen: vorher | nachher | Seltenstes Teil nachher | Verschiedene Outfits: vorher → nachher | ≥ 3 Akzentfarben | 2 Akzentfarben | Kälte: ohne Herbst-/Winterschuhe | Nie „Anziehen“, nie vorgeschlagen |",
                      "|---|---|---|---|---|---|---|---|---|---|---|"]
            for (before, after) in zip(allBefore, all) {
                let (old, new) = (summarize(before), summarize(after))
                let rarest = after.turns(\.top).min { $0.count < $1.count }
                let shoes = after.scenario.needsJacket ? "\(old.lightShoes) → \(new.lightShoes)" : "–"
                lines.append("| \(after.scenario.name.components(separatedBy: ",")[0]) | \(after.profile) | \(after.turns(\.top).count) | \(list(before.never(\.top))) | \(list(after.never(\.top))) | \(rarest.map { "\($0.name) (\($0.count)×)" } ?? "–") | \(old.distinctOutfits) → \(new.distinctOutfits) | \(old.clashing) → \(new.clashing) | \(old.twoAccents) → \(new.twoAccents) | \(shoes) | \(list(after.never(\.withoutWearing))) |")
            }
        }
        return lines
    }
}
