import HoraCore
import SwiftData
import SwiftUI

@main
struct HoraApp: App {
    private let container: ModelContainer
    @State private var router = Router()

    init() {
        HoraFonts.registerAll()
        container = HoraData.makeContainer()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(router)
        }
        .modelContainer(container)
        #if os(macOS)
        .defaultSize(width: 980, height: 720)
        #endif

        #if os(macOS)
        // La pendule du Mac : une fenêtre par compteur, flottante au besoin.
        WindowGroup("Pendule", id: "clock", for: UUID.self) { $id in
            ClockWindow(countdownID: id)
        }
        .modelContainer(container)
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 640, height: 300)

        Settings {
            SettingsView()
                .frame(width: 480, height: 560)
        }
        .modelContainer(container)
        #endif
    }
}

/// Navigation de l'app : liens profonds depuis les widgets (`hora://clock/<id>`).
@Observable
final class Router {
    var path = NavigationPath()
    var clockCountdownID: UUID?
    var posterCountdownID: UUID?

    func handle(_ url: URL) {
        guard url.scheme == "hora", let id = UUID(uuidString: url.lastPathComponent) else { return }
        switch url.host() {
        case "clock": clockCountdownID = id
        case "poster": posterCountdownID = id
        default: break
        }
    }
}
