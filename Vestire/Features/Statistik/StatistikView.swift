import SwiftUI

struct StatistikView: View {
    var body: some View {
        PlaceholderScreen(title: "Statistik", message: "Hier siehst du bald, was du oft trägst – und was im Schrank wartet.")
    }
}

#Preview("Light") { StatistikView() }
#Preview("Dark") { StatistikView().preferredColorScheme(.dark) }
