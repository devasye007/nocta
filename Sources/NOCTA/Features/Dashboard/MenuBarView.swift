import SwiftUI
import AppKit

struct MenuBarView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var overlayController: OverlayController
    @EnvironmentObject private var fullscreenController: FullscreenController
    @Environment(\.openWindow) private var openWindow

    private func playerDot(_ name: String) -> some View {
        let active = appState.livePlayerName == name
        return HStack(spacing: 5) {
            Circle().fill(active ? Color.green : Color.gray.opacity(0.5)).frame(width: 7, height: 7)
            Text(name).font(.system(size: 11)).foregroundStyle(active ? Color.primary : Color.secondary)
        }
    }

    private func stepStyle(_ delta: Int) {
        let all = LyricStyle.allCases
        let current = all.firstIndex(where: { $0.rawValue == appState.selectedStyle }) ?? 0
        appState.selectedStyle = all[(current + delta + all.count) % all.count].rawValue
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                CoverArt(track: appState.currentTrack, size: 44)
                    .onTapGesture { fullscreenController.show() }
                VStack(alignment: .leading, spacing: 2) {
                    Text(appState.currentTrack.title).font(.system(size: 13, weight: .semibold)).lineLimit(1)
                    Text(appState.currentTrack.artist).font(.system(size: 11)).foregroundStyle(.secondary).lineLimit(1)
                }
            }
            HStack(spacing: 14) {
                playerDot("Spotify")
                playerDot("Music")
                Spacer()
                Text(appState.isLive ? "Hearing your music" : "No music heard").font(.system(size: 10)).foregroundStyle(.secondary)
            }
            HStack {
                Button { stepStyle(-1) } label: { Image(systemName: "chevron.left") }
                Text(appState.selectedStyle).font(.system(size: 12, weight: .semibold)).frame(maxWidth: .infinity).lineLimit(1)
                Button { stepStyle(1) } label: { Image(systemName: "chevron.right") }
            }.buttonStyle(.bordered)
            if !appState.pinnedStyle.isEmpty, appState.pinnedStyle != appState.selectedStyle {
                Button("Use pinned style: \(appState.pinnedStyle)") { appState.selectedStyle = appState.pinnedStyle }
            }
            HStack {
                Button { appState.previousTrack() } label: { Image(systemName: "backward.fill") }
                Button { appState.togglePlayback() } label: { Image(systemName: appState.isPlaying ? "pause.fill" : "play.fill") }
                Button { appState.nextTrack() } label: { Image(systemName: "forward.fill") }
            }.buttonStyle(.bordered)
            DisclosureGroup("Edge light") { BeamControls().padding(.top, 6) }
            Divider()
            Button("Open NOCTA") {
                NSApp.setActivationPolicy(.regular)
                openWindow(id: "main")
                NSApp.activate(ignoringOtherApps: true)
            }
            Button("Show lyrics") { overlayController.showControl() }
            Button("Full screen lyrics") { fullscreenController.show() }
            Button("Hide lyrics") { overlayController.hide() }
            Divider()
            Button("Quit NOCTA") { NSApplication.shared.terminate(nil) }
        }
        .padding(12)
        .frame(width: 250)
    }
}
