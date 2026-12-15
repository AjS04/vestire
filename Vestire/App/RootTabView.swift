import SwiftUI
import DesignSystem

enum AppTab: Hashable {
    case heute, schrank, entdecken, profil
}

/// The app's four main areas (decision D1). Native `TabView` (D2) with Figma's labels and icons.
/// Statistik opens from Entdecken and Profil (R11).
struct RootTabView: View {
    @State private var selection: AppTab = .heute
    @Environment(WeatherModel.self) private var weather
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView(selection: $selection) {
            Tab("Heute", systemImage: "sun.max", value: AppTab.heute) {
                HeuteView(onOpenWardrobe: { selection = .schrank })
            }
            Tab("Kleiderschrank", systemImage: "tshirt", value: AppTab.schrank) {
                KleiderschrankView(onOpenToday: { selection = .heute })
            }
            Tab("Entdecken", systemImage: "safari", value: AppTab.entdecken) {
                EntdeckenView(onOpenToday: { selection = .heute })
            }
            Tab("Profil", systemImage: "person", value: AppTab.profil) {
                ProfilView(onOpenToday: { selection = .heute })
            }
        }
        .tint(VColor.actionPrimary)
        // The location permission may have changed in the iOS settings; every tab shows it.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { weather.refreshIfNeeded() }
        }
    }
}

#Preview("Light") {
    RootTabView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.previewConnected())
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
}

#Preview("Dark") {
    RootTabView()
        .modelContainer(PreviewData.container())
        .environment(WeatherModel.preview(.loading))
        .environment(CalendarModel.previewConnected())
        .environment(ColorProfileModel.preview(.fruehling))
        .environment(TodayModel.preview())
        .preferredColorScheme(.dark)
}
