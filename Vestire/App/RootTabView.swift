import SwiftUI
import DesignSystem

enum AppTab: Hashable {
    case schrank, heute, entdecken, profil
}

/// The app's four main areas (decision D1). It opens with the Kleiderschrank, also after the onboarding:
/// logging what you own comes first (I11, #153). Native `TabView` (D2) with Figma's labels and icons.
/// Statistik opens from Entdecken and Profil (R11).
struct RootTabView: View {
    @State private var selection: AppTab = .schrank
    @Environment(Dependencies.self) private var dependencies
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        TabView(selection: $selection) {
            Tab("Kleiderschrank", systemImage: "tshirt", value: AppTab.schrank) {
                KleiderschrankView(dependencies: dependencies, onOpenToday: { selection = .heute })
            }
            Tab("Heute", systemImage: "sun.max", value: AppTab.heute) {
                HeuteView(dependencies: dependencies, onOpenWardrobe: { selection = .schrank })
            }
            Tab("Entdecken", systemImage: "safari", value: AppTab.entdecken) {
                EntdeckenView(dependencies: dependencies, onOpenToday: { selection = .heute })
            }
            Tab("Profil", systemImage: "person", value: AppTab.profil) {
                ProfilView(onOpenToday: { selection = .heute })
            }
        }
        .tint(VColor.actionPrimary)
        // The location permission may have changed in the iOS settings; every tab shows it.
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { dependencies.weather.refreshIfNeeded() }
        }
    }
}

#Preview("Light") {
    DependenciesPreview(.preview(.fruehling, calendar: .previewConnected())) { _ in RootTabView() }
}

#Preview("Dark") {
    DependenciesPreview(.preview(.fruehling, calendar: .previewConnected())) { _ in RootTabView() }
        .preferredColorScheme(.dark)
}
