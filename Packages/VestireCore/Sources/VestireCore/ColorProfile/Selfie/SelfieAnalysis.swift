import Foundation

/// The three steps shown in Flow-05. The raw value is stored while an analysis runs (A-05).
public enum ColorAnalysisStep: Int, CaseIterable, Sendable {
    case light, undertone, palette
}

/// Outcome of one step.
public struct ColorAnalysisStepResult: Hashable, Sendable {
    public let step: ColorAnalysisStep
    public let isCompleted: Bool

    public init(step: ColorAnalysisStep, isCompleted: Bool) {
        self.step = step
        self.isCompleted = isCompleted
    }
}

/// Everything that leaves the selfie analysis. Deliberately not `Codable` and without any
/// measurement: no Lab values, no skin tone, no image (A-02, EU AI Act Art. 5).
public struct ColorAnalysisResult: Hashable, Sendable {
    public let type: ColorType
    public let undertone: Undertone
    public let steps: [ColorAnalysisStepResult]

    public init(type: ColorType, undertone: Undertone, steps: [ColorAnalysisStepResult]) {
        self.type = type
        self.undertone = undertone
        self.steps = steps
    }
}

/// Why no result was possible. The user goes back to the selfie with a hint.
public enum ColorAnalysisFailure: Error, Hashable, Sendable, CaseIterable {
    case noFace, severalFaces, tooDark, tooBright
    /// The picture could not be read or Vision failed.
    case unreadable

    /// Short hint on Flow-04.
    public var hint: String {
        switch self {
        case .noFace: "Kein Gesicht erkannt – bitte halte es mittig im Rahmen."
        case .severalFaces: "Mehrere Gesichter erkannt – bitte mach das Selfie allein."
        case .tooDark: "Zu dunkel – bitte bei Tageslicht wiederholen."
        case .tooBright: "Zu hell – bitte ohne direktes Licht wiederholen."
        case .unreadable: "Das hat nicht geklappt – bitte versuch es noch einmal."
        }
    }
}

/// Brightness of the picture, for the light check.
public struct SelfieLight: Hashable, Sendable {
    /// Mean L* of the face region and of the whole picture.
    public let faceL: Double
    public let imageL: Double
    /// Shares (0…1) of face pixels without any colour information.
    public let blackShare: Double
    public let whiteShare: Double

    public init(faceL: Double, imageL: Double, blackShare: Double, whiteShare: Double) {
        self.faceL = faceL
        self.imageL = imageL
        self.blackShare = blackShare
        self.whiteShare = whiteShare
    }

    public init(face: [RGBColor], image: [RGBColor]) {
        func meanL(_ colors: [RGBColor]) -> Double {
            colors.isEmpty ? 0 : colors.reduce(0) { $0 + LabColor($1).l } / Double(colors.count)
        }
        func share(_ matches: (RGBColor) -> Bool) -> Double {
            face.isEmpty ? 0 : Double(face.count(where: matches)) / Double(face.count)
        }
        self.init(
            faceL: meanL(face),
            imageL: meanL(image),
            blackShare: share { max($0.red, $0.green, $0.blue) <= 8.0 / 255 },
            whiteShare: share { min($0.red, $0.green, $0.blue) >= 250.0 / 255 }
        )
    }
}

/// Colour samples of one face, taken from the landmark regions.
public struct SelfieSamples: Sendable {
    public let leftCheek: [LabColor]
    public let rightCheek: [LabColor]
    public let forehead: [LabColor]
    public let brows: [LabColor]

    public init(leftCheek: [LabColor], rightCheek: [LabColor], forehead: [LabColor], brows: [LabColor]) {
        self.leftCheek = leftCheek
        self.rightCheek = rightCheek
        self.forehead = forehead
        self.brows = brows
    }
}

/// The rules of the selfie analysis (A-02): light check, undertone, contrast, colour type.
/// Pure — samples in, colour type out. Looks at colour only and never names a skin tone.
public enum SelfieClassifier {
    /// `nil` when the light is good enough.
    public static func lightProblem(_ light: SelfieLight, thresholds: SelfieThresholds = .standard) -> ColorAnalysisFailure? {
        if light.blackShare > thresholds.maximumBlackShare { return .tooDark }
        if light.faceL < thresholds.darkFaceL, light.imageL < thresholds.darkImageL { return .tooDark }
        if light.whiteShare > thresholds.maximumWhiteShare { return .tooBright }
        return nil
    }

    /// Typical skin colour: median of both cheeks, plus the forehead unless hair covers it.
    public static func skin(_ samples: SelfieSamples, thresholds: SelfieThresholds = .standard) -> LabColor? {
        guard let cheeks = LabColor.median(samples.leftCheek + samples.rightCheek) else {
            return LabColor.median(samples.forehead)
        }
        guard let forehead = LabColor.median(samples.forehead),
              abs(forehead.l - cheeks.l) <= thresholds.maximumForeheadDifference
        else { return cheeks }
        return LabColor.median(samples.leftCheek + samples.rightCheek + samples.forehead)
    }

    /// Median of the darkest brow pixels.
    public static func brows(_ samples: SelfieSamples, thresholds: SelfieThresholds = .standard) -> LabColor? {
        let sorted = samples.brows.sorted { $0.l < $1.l }
        let count = Int((Double(sorted.count) * thresholds.browShare).rounded(.up))
        return LabColor.median(Array(sorted.prefix(count)))
    }

    public static func undertone(ofSkin skin: LabColor, thresholds: SelfieThresholds = .standard) -> Undertone {
        guard skin.chroma >= thresholds.minimumChroma else { return .neutral }
        // Angles past 180° are pink to violet, i.e. cool.
        if skin.hueAngle < thresholds.coolBelow || skin.hueAngle >= 180 { return .cool }
        return skin.hueAngle >= thresholds.warmFrom ? .warm : .neutral
    }

    public static func contrast(
        skin: LabColor, brows: LabColor, thresholds: SelfieThresholds = .standard
    ) -> ColorQuestionnaire.Contrast {
        guard skin.l > 0 else { return .soft }
        let contrast = (skin.l - brows.l) / skin.l
        if contrast >= thresholds.strongContrastFrom { return .strong }
        return contrast >= thresholds.mediumContrastFrom ? .medium : .soft
    }

    /// Same table as the questionnaire (spec 5.4).
    public static func type(
        undertone: Undertone, skin: LabColor, brows: LabColor, thresholds: SelfieThresholds = .standard
    ) -> ColorType {
        ColorQuestionnaire.type(
            undertone: undertone,
            contrast: contrast(skin: skin, brows: brows, thresholds: thresholds)
        )
    }
}
