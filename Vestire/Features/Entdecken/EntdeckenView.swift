import SwiftUI

struct EntdeckenView: View {
    var body: some View {
        PlaceholderScreen(title: "Entdecken", message: "Hier findest du bald neue Kombinationen aus deinem Schrank.")
    }
}

#Preview("Light") { EntdeckenView() }
#Preview("Dark") { EntdeckenView().preferredColorScheme(.dark) }
