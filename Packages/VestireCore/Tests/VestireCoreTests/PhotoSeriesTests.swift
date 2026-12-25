import Testing
@testable import VestireCore

@Suite("Several photos at once (K-01, #153)")
struct PhotoSeriesTests {
    @Test("One photo works as before: no position, no next one, no question")
    func onePhoto() {
        let series = PhotoSeries(count: 1)
        #expect(series.progress == nil)
        #expect(series.nextTitle == nil)
        #expect(series.closingQuestion == nil)
    }

    @Test("Photos come one after the other, and the button names the next one")
    func order() {
        var series = PhotoSeries(count: 3)
        #expect(series.progress == "1 von 3")
        #expect(series.nextTitle == "Nächstes Foto (2 von 3)")
        series.next()
        #expect(series.progress == "2 von 3")
        #expect(series.nextTitle == "Nächstes Foto (3 von 3)")
        series.next()
        #expect(series.progress == "3 von 3")
        #expect(series.nextTitle == nil)
        // Nothing comes after the last one.
        series.next()
        #expect(series.progress == "3 von 3")
    }

    @Test("Closing early says how many photos are open: neither saved nor skipped")
    func closing() {
        var series = PhotoSeries(count: 8)
        #expect(series.closingQuestion == "Noch 8 Fotos offen")
        series.isCurrentDone = true
        #expect(series.closingQuestion == "Noch 7 Fotos offen")
        series.next()
        #expect(series.closingQuestion == "Noch 7 Fotos offen")
        // "Überspringen": the second one is not open any more.
        series.next()
        #expect(series.closingQuestion == "Noch 6 Fotos offen")
        series.isCurrentDone = true
        #expect(series.closingQuestion == "Noch 5 Fotos offen")
        // "Rückgängig" opens it again.
        series.isCurrentDone = false
        #expect(series.closingQuestion == "Noch 6 Fotos offen")
    }

    @Test("The last photo: one is open until it is saved, then closing asks nothing")
    func last() {
        var series = PhotoSeries(count: 2)
        series.isCurrentDone = true
        #expect(series.closingQuestion == "Noch 1 Foto offen")
        series.next()
        #expect(series.closingQuestion == "Noch 1 Foto offen")
        series.isCurrentDone = true
        #expect(series.closingQuestion == nil)
    }
}
