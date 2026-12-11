import Foundation
import Testing
@testable import VestireCore

@Suite("Greeting")
struct GreetingTests {
    private func date(hour: Int, minute: Int = 0) -> (Date, Calendar) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        return (calendar.date(from: DateComponents(year: 2026, month: 12, day: 11, hour: hour, minute: minute))!, calendar)
    }

    @Test("Greeting by time of day", arguments: [
        (4, 59, "Guten Abend"), (5, 0, "Guten Morgen"), (10, 59, "Guten Morgen"),
        (11, 0, "Guten Tag"), (17, 59, "Guten Tag"), (18, 0, "Guten Abend"), (23, 30, "Guten Abend"),
    ])
    func greeting(hour: Int, minute: Int, expected: String) {
        let (date, calendar) = date(hour: hour, minute: minute)
        #expect(Greeting.text(for: date, calendar: calendar) == expected)
    }
}

@Suite("StarterChecklist")
struct StarterChecklistTests {
    @Test("Empty wardrobe: nothing done, 3 items away")
    func empty() {
        let checklist = StarterChecklist(categories: [])
        #expect(checklist.doneCount == 0)
        #expect(checklist.headline == "Dein erstes Outfit ist 3 Teile entfernt.")
    }

    @Test("Top and trousers: shoes missing, singular wording")
    func twoDone() {
        let checklist = StarterChecklist(categories: [.oberteil, .hose])
        #expect(checklist.hasTop && checklist.hasBottom && !checklist.hasShoes)
        #expect(checklist.headline == "Dein erstes Outfit ist 1 Teil entfernt.")
    }

    @Test("A dress counts as top and bottom; skirt counts as bottom")
    func dressAndSkirt() {
        #expect(StarterChecklist(categories: [.kleid]).doneCount == 2)
        #expect(StarterChecklist(categories: [.rock]).hasBottom)
    }

    @Test("Several tops still count once")
    func duplicates() {
        #expect(StarterChecklist(categories: [.oberteil, .oberteil, .oberteil]).doneCount == 1)
    }
}
