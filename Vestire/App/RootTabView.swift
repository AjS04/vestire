import SwiftUI
import DesignSystem

/// The app's five main areas. Each tab is a placeholder until its feature issue is built.
struct RootTabView: View {
    var body: some View {
        TabView {
            Tab("Heute", systemImage: "sun.max") {
                HeuteView()
            }
            Tab("Schrank", systemImage: "hanger") {
                KleiderschrankView()
            }
            Tab("Entdecken", systemImage: "sparkles") {
                EntdeckenView()
            }
            Tab("Statistik", systemImage: "chart.bar") {
                StatistikView()
            }
            Tab("Profil", systemImage: "person.crop.circle") {
                ProfilView()
            }
        }
        .tint(VColor.actionPrimary)
    }
}

#Preview("Light") {
    RootTabView()
}

#Preview("Dark") {
    RootTabView()
        .preferredColorScheme(.dark)
}
