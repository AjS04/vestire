import SwiftUI
import DesignSystem
import VestireCore
import VestireServices

extension WardrobeRepository {
    /// Archives the item (K-09). Returns `false` and changes nothing if saving failed.
    func archiveAndAnnounce(_ item: ClothingItem) -> Bool {
        do {
            try archive(item)
        } catch {
            assertionFailure("Wardrobe not saved")
            return false
        }
        AccessibilityNotification.Announcement("\(item.name) archiviert. Rückgängig ist unten möglich.").post()
        return true
    }

    /// "Rückgängig" on the toast. If saving fails, the item stays archived.
    func undoArchive(_ item: ClothingItem) {
        do {
            try restore(item)
        } catch {
            assertionFailure("Wardrobe not saved")
            return
        }
        AccessibilityNotification.Announcement("\(item.name) ist wieder im Kleiderschrank.").post()
    }
}

/// The item that was just archived; `nil` hides the toast. An object of its own, so only the toast depends on it.
/// If the screen did, SwiftUI would rebuild it when the toast goes, and with it an open menu, which then loses a tap (#159).
@MainActor
@Observable
final class JustArchived {
    var item: ClothingItem?

    init(_ item: ClothingItem? = nil) {
        self.item = item
    }
}

/// "Archiviert · Rückgängig" right after archiving. Use as a bottom safe area inset.
struct ArchivedToast: View {
    let justArchived: JustArchived
    let onUndo: (ClothingItem) -> Void
    /// Haptic feedback for "Rückgängig" (#116).
    @State private var haptic: VHapticEvent?

    var body: some View {
        // The stack stays when the toast goes, so the haptic for "Rückgängig" still plays.
        VStack(spacing: 0) { toast }
            .vHaptic(haptic)
    }

    @ViewBuilder
    private var toast: some View {
        // Deleted in the Archiv in the meantime: nothing to undo.
        if let item = justArchived.item, !item.isGone {
            VToast("Archiviert", kind: .undo {
                withVAnimation {
                    onUndo(item)
                    justArchived.item = nil
                }
                haptic = VHapticEvent(.undone)
            })
            .padding(.horizontal, VSpacing.page)
            .padding(.bottom, VSpacing.s)
            .transition(.move(edge: .bottom).combined(with: .opacity))
            .task(id: item.id) {
                // With VoiceOver the toast stays until the next archived item, so there is no rush.
                guard !UIAccessibility.isVoiceOverRunning else { return }
                try? await Task.sleep(for: .seconds(10))
                guard !Task.isCancelled else { return }
                withVAnimation { justArchived.item = nil }
            }
        }
    }
}

#Preview("Light") {
    DependenciesPreview { dependencies in
        ArchivedToast(justArchived: JustArchived(dependencies.wardrobe.activeItems[0])) { _ in }.background(VColor.background)
    }
}

#Preview("Dark") {
    DependenciesPreview { dependencies in
        ArchivedToast(justArchived: JustArchived(dependencies.wardrobe.activeItems[0])) { _ in }.background(VColor.background)
    }
    .preferredColorScheme(.dark)
}
