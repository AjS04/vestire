import Foundation

extension ColorToken {
    /// WCAG 2.1 contrast ratio, 1 to 21.
    func contrast(to other: ColorToken, in appearance: Appearance) -> Double {
        let luminances = [self, other].map { Self.relativeLuminance($0.hex(in: appearance)) }
        return (luminances.max()! + 0.05) / (luminances.min()! + 0.05)
    }

    private static func relativeLuminance(_ hex: UInt32) -> Double {
        func linear(_ shift: UInt32) -> Double {
            let value = Double((hex >> shift) & 0xFF) / 255
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * linear(16) + 0.7152 * linear(8) + 0.0722 * linear(0)
    }
}
