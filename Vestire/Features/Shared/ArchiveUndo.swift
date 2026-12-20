import SwiftUI
import SwiftData
import DesignSystem
import VestireCore

extension ModelContext {
    /// Archives the item (K-09). Returns `false` and changes nothing if saving failed.
    func archive(_ item: ClothingItem) -> Bool {
        item.archive()
        guard saveWardrobe() else {
            item.restore()
            return false
        }
        AccessibilityNotification.Announcement("\(item.name) archiviert. Rückgängig ist unten möglich.").post()
        return true
    }

    fileprivate func undoArchive(_ item: ClothingItem) {
        let archivedAt = item.archivedAt
        item.restore()
        guard saveWardrobe() else { return item.archive(on: archivedAt ?? .now) }
        AccessibilityNotification.Announcement("\(item.name) ist wieder im Kleiderschrank.").post()
    }

    private func saveWardrobe() -> Bool {
        do {
            try save()
            return true
        } catch {
            assertionFailure("Wardrobe not saved")
            return false
        }
    }
}

/// "Archiviert · Rückgängig" right after archiving. Use as a bottom safe area inset.
struct ArchivedToast: View {
    /// The item that was just archived; `nil` hides the toast.
    @Binding var item: ClothingItem?
    @Environment(\.modelContext) private var modelContext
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
        if let item, !item.isGone {
            VToast("Archiviert", kind: .undo {
                withVAnimation {
                    modelContext.undoArchive(item)
                    self.item = nil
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
                withVAnimation { self.item = nil }
            }
        }
    }
}

#Preview("Light") {
    ArchivedToast(item: .constant(ClothingItem.makeSamples()[0])).background(VColor.background)
        .modelContainer(PreviewData.container())
}

#Preview("Dark") {
    ArchivedToast(item: .constant(ClothingItem.makeSamples()[0])).background(VColor.background)
        .modelContainer(PreviewData.container())
        .preferredColorScheme(.dark)
}
