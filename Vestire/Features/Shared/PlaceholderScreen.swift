import SwiftUI
import DesignSystem

/// Temporary screen used by every tab until the real feature is implemented.
struct PlaceholderScreen: View {
    let title: String
    let message: String

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: VSpacing.m) {
                Text(message)
                    .vFont(VFont.body)
                    .foregroundStyle(VColor.textSecondary)
                Spacer()
            }
            .padding(VSpacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(VColor.background)
            .navigationTitle(title)
        }
    }
}

#Preview("Light") {
    PlaceholderScreen(title: "Heute", message: "Hier erscheint bald dein Outfit für heute.")
}

#Preview("Dark") {
    PlaceholderScreen(title: "Heute", message: "Hier erscheint bald dein Outfit für heute.")
        .preferredColorScheme(.dark)
}
