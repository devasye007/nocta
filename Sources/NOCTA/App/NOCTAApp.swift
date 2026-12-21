import SwiftUI
import AppKit

@main
struct NOCTAApp: App {
    @NSApplicationDelegateAdaptor(NOCTAAppDelegate.self) private var delegate
    @StateObject private var appState: AppState
    @StateObject private var overlayController: OverlayController
    @StateObject private var fullscreenController: FullscreenController
    private let lockScreen: LockScreenController

    init() {
        let state = AppState()
        _appState = StateObject(wrappedValue: state)
        _overlayController = StateObject(wrappedValue: OverlayController(appState: state))
        _fullscreenController = StateObject(wrappedValue: FullscreenController(appState: state))
        lockScreen = LockScreenController(appState: state)
    }

    var body: some Scene {
        Window("NOCTA", id: "main") {
            DashboardView()
                .environmentObject(appState)
                .environmentObject(overlayController)
                .environmentObject(fullscreenController)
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
                Button("Full Screen Lyrics") { fullscreenController.toggle() }
                    .keyboardShortcut("f", modifiers: [.command, .shift])
            }
        }
        MenuBarExtra("NOCTA", systemImage: "waveform") {
            MenuBarView().environmentObject(appState).environmentObject(overlayController).environmentObject(fullscreenController)
        }
        .menuBarExtraStyle(.window)
    }
}
