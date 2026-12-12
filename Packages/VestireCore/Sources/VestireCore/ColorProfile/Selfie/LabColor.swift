import Foundation

/// A colour in CIELAB (D65): `l` 0…100, `a` green–red, `b` blue–yellow.
public struct LabColor: Hashable, Sendable {
    public let l: Double
    public let a: Double
    public let b: Double

    public init(l: Double, a: Double, b: Double) {
        self.l = l
        self.a = a
        self.b = b
    }

    /// sRGB → linear RGB → XYZ (D65) → CIELAB.
    public init(_ color: RGBColor) {
        func linear(_ c: Double) -> Double {
            c <= 0.04045 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        func f(_ t: Double) -> Double {
            t > 216.0 / 24389.0 ? cbrt(t) : (24389.0 / 27.0 * t + 16) / 116
        }
        let (r, g, b) = (linear(color.red), linear(color.green), linear(color.blue))
        // sRGB matrix, divided by the D65 white point.
        let x = f((0.4124564 * r + 0.3575761 * g + 0.1804375 * b) / 0.95047)
        let y = f(0.2126729 * r + 0.7151522 * g + 0.0721750 * b)
        let z = f((0.0193339 * r + 0.1191920 * g + 0.9503041 * b) / 1.08883)
        self.init(l: 116 * y - 16, a: 500 * (x - y), b: 200 * (y - z))
    }

    /// Distance from grey.
    public var chroma: Double { (a * a + b * b).squareRoot() }

    /// Angle in the a/b plane in degrees, 0..<360. 0 = red/pink, 90 = yellow.
    public var hueAngle: Double {
        let degrees = atan2(b, a) * 180 / .pi
        return degrees < 0 ? degrees + 360 : degrees
    }

    /// Channel-wise median; robust against single hairs, highlights and shadows. `nil` for no colours.
    public static func median(_ colors: [LabColor]) -> LabColor? {
        guard !colors.isEmpty else { return nil }
        func middle(_ values: [Double]) -> Double {
            let sorted = values.sorted()
            let half = sorted.count / 2
            return sorted.count.isMultiple(of: 2) ? (sorted[half - 1] + sorted[half]) / 2 : sorted[half]
        }
        return LabColor(l: middle(colors.map(\.l)), a: middle(colors.map(\.a)), b: middle(colors.map(\.b)))
    }
}
