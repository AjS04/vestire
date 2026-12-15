import SwiftUI
import DesignSystem

/// The stored data could not be opened at launch. Instead of stopping the app: try again, or delete
/// everything and start over, after the same confirmation as on Datenschutz (P-01).
struct StoreFailedView: View {
    /// "Erneut versuchen" was tapped and failed again.
    let retryFailed: Bool
    let onRetry: () -> Void
    let onEraseAll: () -> Void

    @State private var confirmsErase = false

    var body: some View {
        ScrollView {
            VStack(spacing: VSpacing.l) {
                VEmptyState(
                    systemImage: "externaldrive.badge.exclamationmark",
                    title: "Deine Daten lassen sich nicht öffnen",
                    message: "Vestire kann deinen Kleiderschrank gerade nicht laden. Versuche es noch einmal oder starte Vestire neu. Hilft das nicht, kannst du alle App-Daten löschen und von vorn beginnen."
                )
                if retryFailed {
                    VHintCard("Hat wieder nicht geklappt. Es wurde nichts gelöscht.", systemImage: "exclamationmark.triangle")
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, VSpacing.page)
            .padding(.vertical, VSpacing.xl)
        }
        .background(VColor.background)
        .vActionBar {
            VButton("Erneut versuchen", action: onRetry)
            VButton("Alle App-Daten löschen", kind: .tertiary) { confirmsErase = true }
        }
        .vDialog(isPresented: $confirmsErase) {
            VDialog(
                title: "Alle App-Daten löschen?",
                message: "Kleidung, Fotos, Trageverlauf, Farbprofil und Einstellungen werden von diesem iPhone gelöscht. Danach beginnt Vestire wieder von vorn.",
                note: "Das lässt sich nicht rückgängig machen.",
                confirmLabel: "Alles löschen",
                onConfirm: {
                    confirmsErase = false
                    onEraseAll()
                },
                onCancel: { confirmsErase = false }
            )
        }
    }
}

#Preview("Light") { StoreFailedView(retryFailed: false, onRetry: {}, onEraseAll: {}) }
#Preview("Dark") { StoreFailedView(retryFailed: true, onRetry: {}, onEraseAll: {}).preferredColorScheme(.dark) }
