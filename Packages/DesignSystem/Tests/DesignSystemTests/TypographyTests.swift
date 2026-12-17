import CoreText
import SwiftUI
import Testing
@testable import DesignSystem

/// Some styles stop growing at accessibility sizes. The limits may not make them useless (Q-01).
struct TypographyTests {
    static let styles: [VTextStyle] = [
        VFont.bigNumber, VFont.screenTitle, VFont.pageTitle, VFont.detailTitle, VFont.wordmark, VFont.sheetTitle, VFont.cardTitle,
        VFont.sectionHeader, VFont.body, VFont.bodyEmphasized, VFont.button, VFont.rowTitle, VFont.callout, VFont.chip,
        VFont.subheadline, VFont.footnote, VFont.caption, VFont.swatchLabel, VFont.captionEmphasized,
    ]

    /// Reading text has no limit; a limited style still reaches large text (24 pt) and grows by 30 % or more
    /// ("Kleiderschrank" in `pageTitle` fills the line at 43 pt).
    @Test(arguments: styles)
    func limits(_ style: VTextStyle) {
        guard let maximum = style.maximumSize else { return }
        #expect(maximum >= 24)
        #expect(maximum >= style.size * 1.3)
    }

    @Test func readingTextHasNoLimit() {
        for style in [VFont.body, VFont.bodyEmphasized, VFont.callout, VFont.subheadline, VFont.footnote, VFont.caption, VFont.rowTitle] {
            #expect(style.maximumSize == nil)
        }
    }

    /// SwiftUI draws every text in its own layer. If the line is shorter than the font needs, the edge
    /// of the layer cuts off the descenders ("Mehr getragen.").
    @Test("Every line is tall enough for the font", arguments: styles)
    func lineFitsTheFont(_ style: VTextStyle) throws {
        let font = try #require(CTFontCreateUIFontForLanguage(.system, style.size, nil))
        let needed = CTFontGetAscent(font) + CTFontGetDescent(font)
        #expect(style.lineHeight >= needed, "\(style.size) pt needs \(needed), has \(style.lineHeight)")
    }
}
