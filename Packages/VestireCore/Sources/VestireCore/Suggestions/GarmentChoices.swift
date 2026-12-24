import Foundation

/// Category and details in the form (K-03, K-08, #151). What the user picked or cleared always counts;
/// suggestions only fill in the rest. For the details the typed name comes before the photo. The category
/// comes from the photo, and from the name only if the photo gives none.
public struct GarmentChoices: Equatable, Sendable {
    public enum Field: Hashable, CaseIterable, Sendable { case category, kind, neckline, sleeve, length }

    /// A detail is open until the user picks or clears it.
    private enum Decision<Detail: GarmentDetail>: Equatable, Sendable {
        case open
        case made(Detail?)

        init(stored: Detail?) { self = stored == nil ? .open : .made(stored) }

        /// The user's choice, or the first suggestion that fits. A choice that doesn't fit the category any more
        /// makes room for a suggestion.
        func value(for category: ClothingCategory, suggestions: [Detail?]) -> Detail? {
            if case .made(let choice) = self, choice?.fits(category) ?? true { return choice }
            return suggestions.compactMap { $0 }.first { $0.fits(category) }
        }
    }

    private var chosenCategory: ClothingCategory?
    private var kind: Decision<ClothingKind>
    private var neckline: Decision<Neckline>
    private var sleeve: Decision<SleeveLength>
    private var length: Decision<GarmentLength>
    private var name = NameReading("")
    private var photoCategory: ClothingCategory?
    private var photoKind: ClothingKind?

    /// An empty form, or the stored values of an item. Those count as chosen; details without a value stay open.
    public init(category: ClothingCategory? = nil, traits: GarmentTraits = GarmentTraits()) {
        chosenCategory = category
        kind = Decision(stored: traits.kind)
        neckline = Decision(stored: traits.neckline)
        sleeve = Decision(stored: traits.sleeve)
        length = Decision(stored: traits.length)
    }

    // MARK: - What the form shows and saves

    public var category: ClothingCategory? { chosenCategory ?? photoCategory ?? name.category }

    /// Only details that the category has.
    public var traits: GarmentTraits {
        guard let category else { return GarmentTraits() }
        return GarmentTraits(
            kind: kind.value(for: category, suggestions: [name.traits.kind, photoKind]),
            neckline: neckline.value(for: category, suggestions: [name.traits.neckline]),
            sleeve: sleeve.value(for: category, suggestions: [name.traits.sleeve]),
            length: length.value(for: category, suggestions: [name.traits.length])
        )
    }

    /// The field shows a value that the user didn't pick: "Vorgeschlagen".
    public func isSuggested(_ field: Field) -> Bool {
        func isSuggested<Detail>(_ value: Detail?, _ decision: Decision<Detail>) -> Bool { value != nil && decision != .made(value) }
        return switch field {
        case .category: chosenCategory == nil && category != nil
        case .kind: isSuggested(traits.kind, kind)
        case .neckline: isSuggested(traits.neckline, neckline)
        case .sleeve: isSuggested(traits.sleeve, sleeve)
        case .length: isSuggested(traits.length, length)
        }
    }

    // MARK: - Suggestions

    /// Call it for names the user typed, not for a suggested one.
    public mutating func read(name: String) {
        self.name = NameReading(name)
    }

    public mutating func recognised(category: ClothingCategory?, kind: ClothingKind?) {
        photoCategory = category
        photoKind = kind
    }

    // MARK: - The user's choice

    public mutating func select(_ category: ClothingCategory) { chosenCategory = category }

    // Tapping the selected chip clears the detail.
    public mutating func toggle(_ detail: ClothingKind) { kind = .made(traits.kind == detail ? nil : detail) }
    public mutating func toggle(_ detail: Neckline) { neckline = .made(traits.neckline == detail ? nil : detail) }
    public mutating func toggle(_ detail: SleeveLength) { sleeve = .made(traits.sleeve == detail ? nil : detail) }
    public mutating func toggle(_ detail: GarmentLength) { length = .made(traits.length == detail ? nil : detail) }
}
