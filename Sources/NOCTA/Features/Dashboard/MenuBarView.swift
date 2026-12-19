import SwiftUI
import AppKit

struct MenuBarView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var overlayController: OverlayController

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Image(systemName: "waveform")
                    .foregroundStyle(.purple)

                Text("NOCTA")
                    .font(.system(size: 11, weight: .bold))
                    .tracking(2)
            }

            Text(appState.currentTrack)
                .font(.system(size: 14, weight: .semibold))

            Text(appState.currentArtist)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)

            Divider()

            Button("Open Control Mode") {
                overlayController.showControl()
                appState.overlayEnabled = true
            }

            Button("Open Minimal Mode") {
                overlayController.showMinimal()
                appState.overlayEnabled = true
            }

            Button("Hide Lyrics Overlay") {
                overlayController.hide()
                appState.overlayEnabled = false
            }

            Divider()

            SettingsLink {
                Text("Settings…")
            }

            Button("Quit NOCTA") {
                NSApplication.shared.terminate(nil)
            }
        }
        .padding(12)
        .frame(width: 230)
    }
}
