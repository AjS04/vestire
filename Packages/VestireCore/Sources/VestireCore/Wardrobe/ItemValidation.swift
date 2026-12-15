import Foundation

/// Input rules for adding and editing an item (K-03, K-08; Beleg P6). Every message is German UI copy,
/// shown inline under the field.
public enum ItemValidation {
    public static let maxNameLength = 40
    public static let maxBrandLength = 30
    public static let maxSizeLength = 10

    public enum Field: String, CaseIterable, Sendable {
        case name, category, seasons, brand, size

        /// Used in the summary under the form.
        public var label: String {
            switch self {
            case .name: "Name"
            case .category: "Kategorie"
            case .seasons: "Saison"
            case .brand: "Marke"
            case .size: "Größe"
            }
        }
    }

    public static func nameError(_ name: String) -> String? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty { return "Gib dem Teil einen Namen." }
        if trimmed.count > maxNameLength { return "Der Name darf höchstens \(maxNameLength) Zeichen haben." }
        return nil
    }

    public static func categoryError(_ category: ClothingCategory?) -> String? {
        category == nil ? "Wähle eine Kategorie." : nil
    }

    /// Without a season the item never counts as in season and is hardly ever suggested.
    public static func seasonsError(_ seasons: Set<Season>) -> String? {
        seasons.isEmpty ? "Wähle mindestens eine Saison." : nil
    }

    public static func brandError(_ brand: String) -> String? {
        optionalError(brand, max: maxBrandLength, field: "Die Marke")
    }

    public static func sizeError(_ size: String) -> String? {
        optionalError(size, max: maxSizeLength, field: "Die Größe")
    }

    /// The fields that keep "Speichern" disabled, in form order.
    public static func invalidFields(
        name: String, category: ClothingCategory?, seasons: Set<Season>, brand: String, size: String
    ) -> [Field] {
        var fields: [Field] = []
        if nameError(name) != nil { fields.append(.name) }
        if categoryError(category) != nil { fields.append(.category) }
        if brandError(brand) != nil { fields.append(.brand) }
        if sizeError(size) != nil { fields.append(.size) }
        if seasonsError(seasons) != nil { fields.append(.seasons) }
        return fields
    }

    /// "Zum Speichern fehlt noch etwas bei: Name und Kategorie." – `nil` when everything is valid.
    public static func summary(_ fields: [Field]) -> String? {
        guard !fields.isEmpty else { return nil }
        let labels = fields.map(\.label)
        let list = labels.count == 1
            ? labels[0]
            : labels.dropLast().joined(separator: ", ") + " und " + labels[labels.count - 1]
        return "Zum Speichern fehlt noch etwas bei: \(list)."
    }

    private static func optionalError(_ text: String, max: Int, field: String) -> String? {
        text.trimmingCharacters(in: .whitespacesAndNewlines).count > max ? "\(field) darf höchstens \(max) Zeichen haben." : nil
    }
}
