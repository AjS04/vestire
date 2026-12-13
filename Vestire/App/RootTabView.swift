import SwiftUI
import DesignSystem

enum AppTab: Hashable {
    case heute, schrank, entdecken, profil
}

/// The app's four main areas (decision D1). Native `TabView` (D2) with Figma's labels and icons.
/// Statistik lives inside Entdecken.
struct RootTabView: View {
    @State private var selection: AppTab = .heute

    var body: some View {
        TabView(selection: $selection) {
            Tab("Heute", systemImage: "sun.max", value: AppTab.heute) {
                HeuteView(onOpenWardrobe: { selection = .schrank })
            }
            Tab("Kleiderschrank", systemImage: "tshirt", value: AppTab.schrank) {
                KleiderschrankView(onOpenToday: { selection = .heute })
            }
            Tab("Entdecken", systemImage: "safari", value: AppTab.entdecken) {
                EntdeckenView()
            }
            Tab("Profil", systemImage: "person", value: AppTab.profil) {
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
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
}

#Preview("Dark") {
    RootTabView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(.loading))
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
        .preferredColorScheme(.dark)
}
