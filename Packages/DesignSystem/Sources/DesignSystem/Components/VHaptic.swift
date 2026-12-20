import SwiftUI

/// Haptic feedback for the few actions that change the wardrobe or today's outfit (#116).
/// iOS plays it only when "Systemhaptik" is on; it has no motion, so "Bewegung reduzieren" doesn't apply.
public enum VHaptic: Sendable, Equatable {
    /// "Anziehen": the outfit is saved as worn today.
    case worn
    /// "Teil speichern".
    case saved
    /// An item moved to the Archiv.
    case archived
    /// An item deleted for good.
    case deleted
    /// "Rückgängig" after wearing, saving or archiving.
    case undone

    var feedback: SensoryFeedback {
        switch self {
        case .worn, .saved: .success
        case .archived: .impact(flexibility: .soft)
        case .deleted: .impact(weight: .heavy)
        case .undone: .impact(weight: .light)
        }
    }
}

/// One haptic event. Each call to `VHapticEvent(_:)` is new, so the same kind twice in a row plays twice.
public struct VHapticEvent: Equatable, Sendable {
    public let kind: VHaptic
    private let id = UUID()

    public init(_ kind: VHaptic) { self.kind = kind }
}

extension View {
    /// Plays `event` when it changes. Keep it in `@State` and set it after the action succeeded.
    public func vHaptic(_ event: VHapticEvent?) -> some View {
        sensoryFeedback(trigger: event) { _, new in new?.kind.feedback }
    }
}

private struct VHapticGallery: View {
    @State private var event: VHapticEvent?

    var body: some View {
        VStack(alignment: .leading, spacing: VSpacing.s) {
            VButton("Anziehen") { event = VHapticEvent(.worn) }
            VButton("Archivieren", kind: .secondary) { event = VHapticEvent(.archived) }
            VButton("Rückgängig", kind: .tertiary) { event = VHapticEvent(.undone) }
        }
        .padding(VSpacing.page)
        .background(VColor.background)
        .vHaptic(event)
    }
}

#Preview("Light") { VHapticGallery() }
#Preview("Dark") { VHapticGallery().preferredColorScheme(.dark) }
