import Foundation

/// Rules and messages for the city search in Profil → Wetter (Beleg P6).
public enum PlaceQuery {
    public static let minimumLength = 2

    /// Shown before searching; `nil` when the query may be sent.
    public static func validationError(_ query: String) -> String? {
        query.trimmingCharacters(in: .whitespacesAndNewlines).count < minimumLength
            ? "Gib mindestens \(minimumLength) Buchstaben ein."
            : nil
    }

    public enum Outcome: Hashable, Sendable {
        case found
        case nothingFound
        case failed
    }

    public static func message(for outcome: Outcome) -> String? {
        switch outcome {
        case .found: nil
        case .nothingFound: "Keinen Ort mit diesem Namen gefunden. Prüfe die Schreibweise."
        case .failed: "Die Suche hat nicht geklappt. Prüfe die Verbindung und versuch es noch einmal."
        }
    }
}
