import SwiftUI

@main
struct NOCTAApp: App {
    @StateObject private var appState: AppState
    @StateObject private var overlayController: OverlayController

    init() {
        let state = AppState()
        _appState = StateObject(wrappedValue: state)
        _overlayController = StateObject(wrappedValue: OverlayController(appState: state))
    }

    var body: some Scene {
        WindowGroup {
            DashboardView()
                .environmentObject(appState)
                .environmentObject(overlayController)
                .frame(minWidth: 850, minHeight: 620)
                .sheet(isPresented: $appState.showOnboarding) {
                    OnboardingView { appState.completeOnboarding() }
                        .environmentObject(appState)
                }
        }
        .windowStyle(.hiddenTitleBar)
        .commands {
            CommandGroup(replacing: .newItem) {}
            CommandMenu("Playback") {
                Button(appState.isPlaying ? "Pause" : "Play") { appState.togglePlayback() }
                    .keyboardShortcut(.space, modifiers: [])
                Button("Previous Track") { appState.previousTrack() }
                    .keyboardShortcut(.leftArrow, modifiers: [.command])
                Button("Next Track") { appState.nextTrack() }
                    .keyboardShortcut(.rightArrow, modifiers: [.command])
                Divider()
                Button("Show Lyrics Overlay") { overlayController.showControl() }
                    .keyboardShortcut("o", modifiers: [.command, .shift])
                Button("Hide Lyrics Overlay") { overlayController.hide() }
                    .keyboardShortcut("h", modifiers: [.command, .shift])
            }
        }
        MenuBarExtra("NOCTA", systemImage: "waveform") {
            MenuBarView().environmentObject(appState).environmentObject(overlayController)
        }
        .menuBarExtraStyle(.window)
    }
}
