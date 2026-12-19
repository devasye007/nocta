import SwiftUI
import AppKit

struct MenuBarView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var overlayController: OverlayController

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("NOCTA", systemImage: "waveform")
                .font(.system(size: 11, weight: .bold)).tracking(2)
            Text(appState.currentTrack.title).font(.system(size: 14, weight: .semibold))
            Text(appState.currentTrack.artist).font(.system(size: 11)).foregroundStyle(.secondary)
            HStack {
                Button { appState.previousTrack() } label: { Image(systemName: "backward.fill") }
                Button { appState.togglePlayback() } label: { Image(systemName: appState.isPlaying ? "pause.fill" : "play.fill") }
                Button { appState.nextTrack() } label: { Image(systemName: "forward.fill") }
            }.buttonStyle(.bordered)
            Divider()
            Button("Open Control Mode") { overlayController.showControl() }
            Button("Open Minimal Mode") { overlayController.showMinimal() }
            Button("Hide Lyrics Overlay") { overlayController.hide() }
            Divider()
            SettingsLink { Text("Settings…") }
            Button("Quit NOCTA") { NSApplication.shared.terminate(nil) }
        }
        .padding(12)
        .frame(width: 230)
    }
}
