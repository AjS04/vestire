import SwiftUI
import DesignSystem

/// Confirmation after "Anziehen" (Figma Flow-09, H-03): "Gut angezogen." with undo.
/// Shown as a sheet so it is always in view, however far Heute is scrolled.
struct WornConfirmationSheet: View {
    let onUndo: () -> Void
    let onDone: () -> Void

    var body: some View {
        VEmptyState(
            systemImage: "checkmark",
            title: "Gut angezogen.",
            message: "Vestire merkt sich, was du heute trägst, und schlägt es die nächsten Tage seltener vor."
        ) {
            VButton("Fertig", action: onDone)
            VButton("Eintrag rückgängig machen", kind: .tertiary, action: onUndo)
                .accessibilityHint("Entfernt den heutigen Eintrag. Die Tragezähler werden zurückgesetzt.")
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(VColor.background)
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
        .presentationBackground(VColor.background)
        .presentationCornerRadius(VRadius.sheet)
    }
}

private struct WornConfirmationPreview: View {
    @State private var isPresented = true

    var body: some View {
        VColor.background
            .ignoresSafeArea()
            .sheet(isPresented: $isPresented) {
                WornConfirmationSheet(onUndo: {}, onDone: {})
            }
    }
}

#Preview("Light") { WornConfirmationPreview() }
#Preview("Dark") { WornConfirmationPreview().preferredColorScheme(.dark) }
