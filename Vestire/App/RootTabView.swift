import SwiftUI
import DesignSystem

enum AppTab: Hashable {
    case heute, schrank, entdecken, statistik, profil
}

/// The app's five main areas.
struct RootTabView: View {
    @State private var selection: AppTab = .heute

    var body: some View {
        TabView(selection: $selection) {
            Tab("Heute", systemImage: "sun.max", value: AppTab.heute) {
                HeuteView(onOpenWardrobe: { selection = .schrank })
            }
            Tab("Schrank", systemImage: "hanger", value: AppTab.schrank) {
                KleiderschrankView()
            }
            Tab("Entdecken", systemImage: "sparkles", value: AppTab.entdecken) {
                EntdeckenView()
            }
            Tab("Statistik", systemImage: "chart.bar", value: AppTab.statistik) {
                StatistikView()
            }
            Tab("Profil", systemImage: "person.crop.circle", value: AppTab.profil) {
                ProfilView()
            }
        }
        .tint(VColor.actionPrimary)
    }
}

#Preview("Light") {
    RootTabView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(.loading))
}

#Preview("Dark") {
    RootTabView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(.loading))
        .preferredColorScheme(.dark)
}
