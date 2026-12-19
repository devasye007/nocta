import SwiftUI

struct LyricsOverlayView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var overlay: OverlayController

    private var accent: Color { Color(hex: appState.accentHex) }

    var body: some View {
        Group {
            if overlay.mode == .minimal { minimalView } else { controlView }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .preferredColorScheme(.dark)
    }

    private var lyricWords: some View {
        let words = appState.currentLine?.words ?? []
        return HStack(spacing: 8) {
            ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                Text(word.text)
                    .font(.system(size: appState.lyricFontSize, weight: index == appState.currentWordIndex ? .bold : .medium, design: .rounded))
                    .foregroundStyle(index == appState.currentWordIndex ? .white : .white.opacity(0.42))
                    .shadow(color: index == appState.currentWordIndex ? accent.opacity(0.65) : .clear, radius: 13)
                    .scaleEffect(activeScale(for: index))
                    .blur(radius: appState.selectedStyle == "Ambient" && index != appState.currentWordIndex ? 0.25 : 0)
                    .animation(animation, value: appState.currentWordIndex)
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.65)
    }

    private var animation: Animation {
        guard appState.animationEnabled else { return .linear(duration: 0) }
        switch appState.selectedStyle {
        case "Ambient": return .easeInOut(duration: 0.65)
        case "Focus": return .easeOut(duration: 0.16)
        default: return .spring(response: 0.28, dampingFraction: 0.72)
        }
    }

    private func activeScale(for index: Int) -> CGFloat {
        guard appState.animationEnabled, index == appState.currentWordIndex else { return 1 }
        switch appState.selectedStyle {
        case "Ambient": return 1.015
        case "Focus": return 1
        default: return 1.045
        }
    }

    private var minimalView: some View {
        VStack(spacing: 8) {
            lyricWords
            if appState.showTrackInfo {
                Text("\(appState.currentTrack.artist.uppercased())  ·  \(appState.currentTrack.title.uppercased())")
                    .font(.system(size: 9, weight: .semibold))
                    .tracking(2.2)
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
                    .tracking(2)
                    .foregroundStyle(accent)
                Text("LIVE LYRICS")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(1.5)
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
        .padding(5)
    }
}
