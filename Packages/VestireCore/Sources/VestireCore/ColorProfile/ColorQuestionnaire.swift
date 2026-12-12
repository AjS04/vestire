import Foundation

/// The three questions that replace the selfie (A-03). Pure: answers in, colour type out.
public struct ColorQuestionnaire: Hashable, Sendable {
    /// "Wie wirken deine Venen am Handgelenk?"
    public enum Veins: CaseIterable, Sendable {
        case greenish, bluish, unclear

        public var label: String {
            switch self {
            case .greenish: "Eher grünlich"
            case .bluish: "Eher bläulich"
            case .unclear: "Beides oder schwer zu sagen"
            }
        }

        var undertone: Undertone {
            switch self {
            case .greenish: .warm
            case .bluish: .cool
            case .unclear: .neutral
            }
        }
    }

    /// "Welcher Schmuck steht dir besser?"
    public enum Jewellery: CaseIterable, Sendable {
        case gold, silver, both

        public var label: String {
            switch self {
            case .gold: "Gold"
            case .silver: "Silber"
            case .both: "Beides"
            }
        }

        var undertone: Undertone {
            switch self {
            case .gold: .warm
            case .silver: .cool
            case .both: .neutral
            }
        }
    }

    /// "Wie stark ist der Kontrast zwischen Haar, Augen und Haut?"
    public enum Contrast: CaseIterable, Sendable {
        case soft, medium, strong

        public var label: String {
            switch self {
            case .soft: "Eher sanft"
            case .medium: "Mittel"
            case .strong: "Eher stark"
            }
        }
    }

    public static let questions = [
        "Wie wirken deine Venen am Handgelenk?",
        "Welcher Schmuck steht dir besser?",
        "Wie stark ist der Kontrast zwischen Haar, Augen und Haut?",
    ]

    public var veins: Veins?
    public var jewellery: Jewellery?
    public var contrast: Contrast?

    public init(veins: Veins? = nil, jewellery: Jewellery? = nil, contrast: Contrast? = nil) {
        self.veins = veins
        self.jewellery = jewellery
        self.contrast = contrast
    }

    /// `nil` until all three questions are answered.
    public var result: ColorType? {
        guard let veins, let jewellery, let contrast else { return nil }
        return Self.type(undertone: Self.undertone(veins.undertone, jewellery.undertone), contrast: contrast)
    }

    /// A neutral answer does not vote, so one clear answer decides: warm + neutral is warm (decision O10).
    /// Warm against cool, or two neutral answers, stays neutral.
    static func undertone(_ first: Undertone, _ second: Undertone) -> Undertone {
        if first == second || second == .neutral { return first }
        return first == .neutral ? second : .neutral
    }

    /// Shared table for the questionnaire and the selfie analysis (`SelfieClassifier`).
    public static func type(undertone: Undertone, contrast: Contrast) -> ColorType {
        switch (undertone, contrast) {
        case (.warm, .soft), (.warm, .medium): .fruehling
        case (.warm, .strong): .herbst
        case (.cool, .soft), (.cool, .medium): .sommer
        case (.cool, .strong): .winter
        case (.neutral, .soft): .fruehling
        case (.neutral, .medium): .sommer
        case (.neutral, .strong): .winter
        }
    }
}
