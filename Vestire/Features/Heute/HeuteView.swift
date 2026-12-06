import SwiftUI

struct HeuteView: View {
    var body: some View {
        PlaceholderScreen(title: "Heute", message: "Hier erscheint bald dein Outfit für heute – passend zu Wetter und Terminen.")
    }
}

#Preview("Light") { HeuteView() }
#Preview("Dark") { HeuteView().preferredColorScheme(.dark) }
