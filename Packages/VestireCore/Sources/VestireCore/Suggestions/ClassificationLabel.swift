import Foundation

/// One result of an image classifier (e.g. Vision's `VNClassifyImageRequest`), as plain data.
public struct ClassificationLabel: Hashable, Sendable {
    public let identifier: String
    public let confidence: Float

    public init(_ identifier: String, confidence: Float) {
        self.identifier = identifier
        self.confidence = confidence
    }
}
