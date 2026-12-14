import SwiftUI
import DesignSystem

/// Thin bar for "1 von 3" on Heute and the numbers on Statistik.
struct ProgressBar: View {
    /// 0 to 1.
    let value: Double
    var fill: Color = VColor.actionPrimary
    var track: Color = VColor.track
    var height: CGFloat = 6

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(track)
                Capsule().fill(fill)
                    .frame(width: proxy.size.width * min(max(value, 0), 1))
            }
        }
        .frame(height: height)
        // The text next to it says the same.
        .accessibilityHidden(true)
    }
}

#Preview("Light") { ProgressBar(value: 0.6).padding(VSpacing.page).background(VColor.card) }
#Preview("Dark") { ProgressBar(value: 0.6).padding(VSpacing.page).background(VColor.card).preferredColorScheme(.dark) }
