import SwiftUI

struct KleiderschrankView: View {
    var body: some View {
        PlaceholderScreen(title: "Kleiderschrank", message: "Hier siehst du bald alle deine Kleidungsstücke.")
    }
}

#Preview("Light") { KleiderschrankView() }
#Preview("Dark") { KleiderschrankView().preferredColorScheme(.dark) }
