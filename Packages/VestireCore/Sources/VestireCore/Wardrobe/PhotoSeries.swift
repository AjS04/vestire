/// Several photos chosen at once (#153): they go through "Teil hinzufügen" one after the other.
/// Only counts them; the app loads each photo when it is its turn.
public struct PhotoSeries: Equatable, Sendable {
    /// The most photos that can be chosen at once.
    public static let limit = 20

    public let count: Int
    /// The photo whose turn it is, starting at 1.
    public private(set) var position = 1
    /// The current photo is saved or can't be loaded. One that is left behind for the next is done as well.
    public var isCurrentDone = false

    public init(count: Int) {
        self.count = count
    }

    public var hasNext: Bool { position < count }

    /// The next photo's turn; at the last one nothing happens.
    public mutating func next() {
        guard hasNext else { return }
        position += 1
        isCurrentDone = false
    }

    /// "2 von 8"; `nil` for a single photo.
    public var progress: String? {
        count > 1 ? "\(position) von \(count)" : nil
    }

    /// "Nächstes Foto (2 von 8)"; `nil` at the last one.
    public var nextTitle: String? {
        hasNext ? "Nächstes Foto (\(position + 1) von \(count))" : nil
    }

    /// Asked before closing while photos are open: "Noch 5 Fotos offen". A single photo closes right away.
    public var closingQuestion: String? {
        let open = count - position + (isCurrentDone ? 0 : 1)
        guard count > 1, open > 0 else { return nil }
        return open == 1 ? "Noch 1 Foto offen" : "Noch \(open) Fotos offen"
    }
}
