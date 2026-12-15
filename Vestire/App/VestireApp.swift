import SwiftUI
import SwiftData
import DesignSystem

@main
struct VestireApp: App {
    @State private var session = Self.makeSession()

    var body: some Scene {
        WindowGroup {
            Group {
                if let data = session.data {
                    RootView()
                        .environment(data.weather)
                        .environment(data.colorProfile)
                        .environment(data.today)
                        .environment(data.calendar)
                        .modelContainer(data.container)
                        .environment(\.erase, EraseActions(
                            colorProfile: session.eraseColorProfile,
                            all: { Task { await session.eraseAll() } }
                        ))
                        // After deleting, every view starts from zero.
                        .id(data.id)
                } else if session.eraseFailed {
                    EraseFailedView { Task { await session.eraseAll() } }
                } else if session.loadFailed {
                    StoreFailedView(
                        retryFailed: session.retryFailed,
                        onRetry: session.retryLoad,
                        onEraseAll: { Task { await session.eraseAll() } }
                    )
                } else {
                    VColor.background.ignoresSafeArea()
                }
            }
            .modifier(AppAppearance())
            #if DEBUG
            .defaultAppStorage(UITestEnvironment.current?.defaults ?? .standard)
            #endif
        }
    }

    private static func makeSession() -> AppSession {
        #if DEBUG
        if let test = UITestEnvironment.current { return AppSession(eraser: test.eraser, load: test.makeData) }
        #endif
        return AppSession()
    }
}
