import SwiftUI

@main
struct NOCTAApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var overlayController = OverlayController()

    var body: some Scene {
        WindowGroup {
            DashboardView()
                .environmentObject(appState)
                .environmentObject(overlayController)
                .frame(minWidth: 760, minHeight: 520)
        }
        .windowStyle(.hiddenTitleBar)

        MenuBarExtra("NOCTA", systemImage: "waveform") {
            MenuBarView()
                .environmentObject(appState)
                .environmentObject(overlayController)
        }
        .menuBarExtraStyle(.window)
    }
}
