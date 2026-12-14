import Foundation
import Testing
@testable import DesignSystem

/// WCAG 2.1 contrast of every token pair the app uses (Q-01), in Light, Dark and with increased contrast.
/// A new combination in a view belongs in `pairs`.
struct ContrastTests {
    enum Use: Double {
        /// Normal text (WCAG 1.4.3).
        case text = 4.5
        /// Text from 24 pt, or from 18.66 pt bold (1.4.3), icons and borders that show where a control is (1.4.11).
        case largeTextOrControl = 3
    }

    struct Pair: CustomTestStringConvertible {
        let foreground: ColorToken
        let surface: ColorToken
        let use: Use

        var testDescription: String { "\(foreground.name) on \(surface.name)" }
    }

    static let pairs: [Pair] = {
        let pages: [ColorToken] = [.background, .card, .brandSubtle, .warm]
        var pairs: [Pair] = []
        func add(_ foreground: ColorToken, on surfaces: [ColorToken], _ use: Use = .text) {
            pairs += surfaces.map { Pair(foreground: foreground, surface: $0, use: use) }
        }
        add(.textPrimary, on: pages + [.buttonSecondary, .brandPressed, .track])
        // On the track: label of a disabled button.
        add(.textSecondary, on: pages + [.track])
        // Links and icons.
        add(.actionPrimary, on: pages)
        add(.textOnPrimary, on: [.actionPrimary, .actionPrimaryPressed])
        // Check mark in the toast.
        add(.positive, on: [.card], .largeTextOrControl)
        // Text fields, radio circles, reason chips, icon buttons.
        add(.controlBorder, on: pages, .largeTextOrControl)
        // Selected and focused controls; filled progress next to the empty part.
        add(.actionPrimary, on: [.track], .largeTextOrControl)
        // Bars on Statistik. The lighter ones (`accent/line`) always have their number as text.
        add(.actionPrimaryPressed, on: [.card, .brandSubtle], .largeTextOrControl)
        return pairs
    }()

    @Test(arguments: pairs, ColorToken.Appearance.allCases)
    func reachesMinimum(_ pair: Pair, in appearance: ColorToken.Appearance) {
        let ratio = pair.foreground.contrast(to: pair.surface, in: appearance)
        #expect(ratio >= pair.use.rawValue, "\(pair.testDescription), \(appearance): \(ratio)")
    }

    /// "Kontrast erhöhen" also makes the lines between rows and around cards visible.
    @Test(arguments: [ColorToken.Appearance.lightHighContrast, .darkHighContrast])
    func increasedContrastShowsLines(in appearance: ColorToken.Appearance) {
        for surface in [ColorToken.background, .card] {
            #expect(ColorToken.border.contrast(to: surface, in: appearance) >= 3)
        }
        // Bars of earlier weeks on Statistik.
        #expect(ColorToken.accentLine.contrast(to: .card, in: appearance) >= 3)
    }

    /// Secondary text and the fill of the secondary button get clearly stronger.
    @Test func increasedContrastStrengthensTextAndButtons() {
        for (normal, strong) in [(ColorToken.Appearance.light, ColorToken.Appearance.lightHighContrast), (.dark, .darkHighContrast)] {
            #expect(ColorToken.textSecondary.contrast(to: .card, in: strong) >= 7)
            for surface in [ColorToken.background, .card] {
                #expect(ColorToken.buttonSecondary.contrast(to: surface, in: strong)
                    > ColorToken.buttonSecondary.contrast(to: surface, in: normal) + 0.2)
            }
        }
    }

    /// Increased contrast never makes anything weaker.
    @Test(arguments: pairs)
    func increasedContrastIsNotWeaker(_ pair: Pair) {
        guard pair.foreground != .textPrimary else { return } // Its surfaces get stronger instead.
        func ratio(_ appearance: ColorToken.Appearance) -> Double { pair.foreground.contrast(to: pair.surface, in: appearance) }
        guard pair.surface != .track else { return }
        #expect(ratio(.lightHighContrast) >= ratio(.light))
        #expect(ratio(.darkHighContrast) >= ratio(.dark))
    }

    /// Reference values from the WCAG definition.
    @Test func formula() {
        let black = ColorToken("black", light: 0x000000, dark: 0x000000)
        let white = ColorToken("white", light: 0xFFFFFF, dark: 0xFFFFFF)
        let grey = ColorToken("grey", light: 0x767676, dark: 0x767676)
        #expect(abs(black.contrast(to: white, in: .light) - 21) < 0.001)
        #expect(abs(grey.contrast(to: white, in: .light) - 4.54) < 0.01)
        #expect(white.contrast(to: white, in: .light) == 1)
    }

    /// Prints the table for docs/design.md and the pull request:
    /// `CONTRAST_TABLE=1 swift test --filter printTable`
    @Test(.enabled(if: ProcessInfo.processInfo.environment["CONTRAST_TABLE"] != nil))
    func printTable() {
        print("| Pair | Min | Light | Dark | Light, increased | Dark, increased |\n|---|---|---|---|---|---|")
        for pair in Self.pairs {
            let ratios = ColorToken.Appearance.allCases.map {
                String(format: "%.2f", pair.foreground.contrast(to: pair.surface, in: $0))
            }
            print("| `\(pair.foreground.name)` on `\(pair.surface.name)` | \(pair.use.rawValue) | \(ratios.joined(separator: " | ")) |")
        }
    }
}
