import SwiftUI
import AppKit

@main
struct NOCTAApp: App {
    @NSApplicationDelegateAdaptor(NOCTAAppDelegate.self) private var delegate
    @ObservedObject private var appState = AppShell.shared.appState
    private let overlayController = AppShell.shared.overlayController
    private let fullscreenController = AppShell.shared.fullscreenController

    // The window and the menu bar item are made by AppShell, which works on macOS 12 as well as newer versions.
    var body: some Scene {
        Settings { EmptyView() }
            .commands {
                CommandGroup(replacing: .appSettings) {}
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
    }
}
