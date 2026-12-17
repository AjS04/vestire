/// Everything that is written in a shared outfit picture (P-06). Never the outfit's title: it can name the
/// weather, an appointment ("Bereit für deinen Termin") or the items.
public struct OutfitShareContent: Equatable, Sendable {
    public let headline = "Mein Outfit"
    public let appName = "vestire"
    /// Empty unless the user switched the names on.
    public let itemNames: [String]

    public init(itemNames: [String], showsNames: Bool = false) {
        self.itemNames = showsNames ? itemNames : []
    }

    /// In reading order.
    public var allTexts: [String] { [headline] + itemNames + [appName] }
}
