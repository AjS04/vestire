import SwiftUI

struct ProfilView: View {
    var body: some View {
        PlaceholderScreen(title: "Profil", message: "Hier verwaltest du bald dein Farbprofil und deine Daten.")
    }
}

#Preview("Light") { ProfilView() }
#Preview("Dark") { ProfilView().preferredColorScheme(.dark) }
