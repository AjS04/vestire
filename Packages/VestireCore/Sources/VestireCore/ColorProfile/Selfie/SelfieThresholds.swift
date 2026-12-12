import Foundation

/// Every threshold of the selfie analysis (A-02), in one place.
///
/// These are heuristics for an *illustrative* result, not measurements: phone cameras correct the
/// white balance on their own, and indoor light shifts the hue. They are meant to be tuned with
/// real selfies (device test). L* runs from 0 (black) to 100 (white).
public struct SelfieThresholds: Sendable {
    // MARK: Light check

    /// The face and the whole picture must both be darker than this to count as too dark.
    /// The face alone is not enough: a dark skin tone in good light must never be rejected.
    public var darkFaceL = 35.0
    public var darkImageL = 30.0
    /// Share of the face pixels that are almost black (all channels ≤ 8/255). Above this there is no colour left to read.
    public var maximumBlackShare = 0.5
    /// Share of the face pixels that are blown out (all channels ≥ 250/255).
    public var maximumWhiteShare = 0.2

    // MARK: Undertone — hue angle of the skin (0° = pink, 90° = yellow)

    /// Skin usually lies between about 40° and 75°. Below `coolBelow` it leans pink (kühl),
    /// from `warmFrom` on yellow (warm), in between it is neutral.
    public var coolBelow = 53.0
    public var warmFrom = 60.0
    /// Below this chroma the hue angle is mostly noise → neutral.
    public var minimumChroma = 5.0

    // MARK: Contrast — how much darker the brows are, relative to the skin: (L skin − L brows) / L skin

    /// Relative to the skin instead of absolute, and skin depth itself is deliberately not a criterion (O15).
    /// This is for fairness across skin tones: otherwise dark skin would always get the same types.
    public var mediumContrastFrom = 0.25
    public var strongContrastFrom = 0.5

    // MARK: Sampling

    /// A forehead that differs this much in L* from the cheeks is probably covered by hair and is left out.
    public var maximumForeheadDifference = 15.0
    /// Share of the darkest brow pixels that is used; the rest is mostly skin between the hairs.
    public var browShare = 0.35

    public init() {}

    public static let standard = SelfieThresholds()
}
