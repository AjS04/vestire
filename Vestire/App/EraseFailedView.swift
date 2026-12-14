import SwiftUI
import DesignSystem

/// "Alle App-Daten löschen" could not delete everything. Says so instead of starting again as if
/// everything were gone.
struct EraseFailedView: View {
    let onRetry: () -> Void

    var body: some View {
        ScrollView {
            VEmptyState(
                systemImage: "exclamationmark.triangle",
                title: "Nicht alles gelöscht",
                message: "Einige Daten konnten nicht gelöscht werden. Versuche es noch einmal. Wenn das nicht hilft, entferne Vestire von deinem iPhone."
            )
            .frame(maxWidth: .infinity)
            .padding(.horizontal, VSpacing.page)
            .padding(.vertical, VSpacing.xl)
        }
        .background(VColor.background)
        .vActionBar { VButton("Erneut versuchen", action: onRetry) }
    }
}

#Preview("Light") { EraseFailedView {} }
#Preview("Dark") { EraseFailedView {}.preferredColorScheme(.dark) }
