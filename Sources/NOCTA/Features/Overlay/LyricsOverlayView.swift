import SwiftUI

struct LyricsOverlayView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var overlay: OverlayController

    private var accent: Color { appState.accent }

    var body: some View {
        Group {
            if overlay.mode == .minimal { minimalView } else { controlView }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var lyricWords: some View {
        let words = appState.currentLine?.words ?? []
        if words.isEmpty {
            Text(appState.statusMessage ?? "♪")
                .font(.system(size: max(13, appState.lyricFontSize * 0.42), weight: .medium, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.45))
                .frame(maxWidth: .infinity)
                .frame(height: appState.lyricFontSize * 1.5)
        } else {
            LyricLineView(words: words, fontSize: appState.lyricFontSize)
        }
    }

    private var minimalView: some View {
        VStack(spacing: 8) {
            lyricWords
            if appState.showTrackInfo {
                Text("\(appState.currentTrack.artist.uppercased())  ·  \(appState.currentTrack.title.uppercased())")
                    .font(.system(size: 9, weight: .semibold))
                    .letterSpacing(2.2)
                    .foregroundStyle(.white.opacity(0.42))
            }
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.clear)
    }

    private var controlView: some View {
        VStack(spacing: 17) {
            HStack {
                Label("NOCTA", systemImage: "waveform")
                    .font(.system(size: 10, weight: .bold))
                    .letterSpacing(2)
                    .foregroundStyle(accent)
                Text("LIVE LYRICS")
                    .font(.system(size: 8, weight: .bold))
                    .letterSpacing(1.5)
                    .foregroundStyle(.white.opacity(0.42))
                Spacer()
                Button("Minimal") { overlay.showMinimal() }.buttonStyle(.plain).font(.system(size: 10))
                Button { overlay.hide() } label: { Image(systemName: "xmark.circle.fill") }
                    .buttonStyle(.plain).foregroundStyle(.white.opacity(0.55))
            }
            lyricWords.frame(maxWidth: .infinity)
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(appState.currentTrack.title).font(.system(size: 11, weight: .semibold))
                    Text(appState.currentTrack.artist).font(.system(size: 9)).foregroundStyle(.white.opacity(0.45))
                }
                Spacer()
                Button { appState.previousTrack() } label: { Image(systemName: "backward.fill") }
                Button { appState.togglePlayback() } label: { Image(systemName: appState.isPlaying ? "pause.fill" : "play.fill") }
                Button { appState.nextTrack() } label: { Image(systemName: "forward.fill") }
            }
            .buttonStyle(.plain)
            .font(.system(size: 12))
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .background {
            RoundedRectangle(cornerRadius: 22)
                .fill(.ultraThinMaterial)
                .overlay(RoundedRectangle(cornerRadius: 22).fill(Color.black.opacity(appState.overlayOpacity)))
                .overlay(RoundedRectangle(cornerRadius: 22).stroke(.white.opacity(0.12), lineWidth: 1))
        }
        .contentShape(RoundedRectangle(cornerRadius: 22))
        .gesture(
            DragGesture(minimumDistance: 3)
                .onChanged { _ in overlay.dragMoved() }
                .onEnded { _ in overlay.dragEnded() }
        )
        .padding(5)
    }
}
