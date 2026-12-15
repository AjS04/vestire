import Foundation

/// Answer to "Passt das zu dir?" (A-07).
public enum ColorFeedback: String, Codable, CaseIterable, Sendable {
    case fits, cooler, bolder, unsure

    public var label: String {
        switch self {
        case .fits: "Ja, das passt"
        case .cooler: "Eher kühlere Farben"
        case .bolder: "Eher kräftigere Farben"
        case .unsure: "Ich bin unsicher"
        }
    }

    /// The colour type after this answer.
    public func adjusted(_ type: ColorType) -> ColorType {
        switch (self, type) {
        // Cool counterpart with the same depth; cool types stay.
        case (.cooler, .fruehling): .sommer
        case (.cooler, .herbst): .winter
        // Clearer counterpart; clear types stay.
        case (.bolder, .sommer): .winter
        case (.bolder, .herbst): .fruehling
        default: type
        }
    }

    /// Shown under the choices when the answer changes nothing because the type already has that quality.
    public func note(for type: ColorType) -> String? {
        switch self {
        case .cooler where type.undertone == .cool: "Dein Profil ist schon kühl."
        case .bolder where type.isClear: "Dein Profil ist schon kräftig."
        default: nil
        }
    }

    /// Points per outfit item in the palette. Halved when the user is unsure.
    public var paletteWeight: Int {
        self == .unsure ? OutfitRequest.defaultPaletteWeight / 2 : OutfitRequest.defaultPaletteWeight
    }
}

/// The confirmed colour profile. Holds only the colour type and how it came about —
/// never a photo, a skin tone or the single answers.
public struct ColorProfile: Codable, Hashable, Sendable {
    public enum Source: String, Codable, Sendable {
        case questionnaire, selfie

        /// Label under the result. Only the selfie analysis uses AI and must say so (A-02, EU AI Act
        /// Art. 50); the questionnaire is a fixed table of rules (O9).
        public var resultLabel: String {
            switch self {
            case .selfie: "KI-generiert · illustrativ"
            case .questionnaire: "Illustrativ · aus deinen Antworten"
            }
        }
    }

    /// Colour type after the feedback was applied.
    public let type: ColorType
    public let feedback: ColorFeedback
    public let source: Source
    public let createdAt: Date

    /// - Parameter result: what the analysis or questionnaire found, before the feedback.
    public init(result: ColorType, feedback: ColorFeedback, source: Source, createdAt: Date = .now) {
        self.type = feedback.adjusted(result)
        self.feedback = feedback
        self.source = source
        self.createdAt = createdAt
    }

    public var palette: Set<ColorFamily> { type.colorFamilies }

    /// Whether an item colour belongs to the palette (Kleidungsdetail: "Passt zu deinen Farben").
    /// A colour that can't be classified never matches.
    public func includes(hex: String) -> Bool {
        ColorFamily(hex: hex).map(palette.contains) ?? false
    }
    public var paletteWeight: Int { feedback.paletteWeight }
}
