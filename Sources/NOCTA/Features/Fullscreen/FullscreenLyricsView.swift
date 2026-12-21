import SwiftUI

struct FullscreenLyricsView: View {
    @EnvironmentObject private var appState: AppState
    let geometry: ScreenGeometry
    let onClose: () -> Void
    @State private var visuals = VisualsModel()
    @State private var hoverClose = false
    @State private var controlsVisible = true
    @State private var hideTask: Task<Void, Never>?

    private var accent: Color { appState.accent }
    private var secondary: Color { appState.secondaryAccent }
    private var fontSize: CGFloat { appState.lyricFontSize * 2.2 }
    private var lineLevel: Bool { (LyricStyle(rawValue: appState.selectedStyle) ?? .kinetic).isLineLevel }

    private var surrounding: (prev: LyricLine?, current: LyricLine?, next: LyricLine?) {
        let all = appState.currentTrack.lyrics
        guard let current = appState.currentLine, let index = all.firstIndex(of: current) else { return (nil, nil, all.first) }
        return (index > 0 ? all[index - 1] : nil, current, index + 1 < all.count ? all[index + 1] : nil)
    }

    /// Which themes the current lyric calls for (the previous line lingers at half strength).
    private var targets: [LyricTheme: Double] {
        var result: [LyricTheme: Double] = [:]
        let lines = surrounding
        if let previous = lines.prev { for theme in LyricThemeDetector.themes(in: previous.text) { result[theme] = 0.45 } }
        if let current = lines.current { for theme in LyricThemeDetector.themes(in: current.text) { result[theme] = 1 } }
        return result
    }

    var body: some View {
        ZStack {
            Color.black
            if let url = appState.currentTrack.artworkURL {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFill().frame(width: geometry.size.width, height: geometry.size.height)
                        .blur(radius: 70).opacity(0.5).clipped()
                } placeholder: { Color.clear }
            }
            RadialGradient(colors: [accent.opacity(0.24), .clear], center: UnitPoint(x: 0.5, y: 0.55), startRadius: 0, endRadius: geometry.size.width * 0.6)
            RadialGradient(colors: [secondary.opacity(0.16), .clear], center: .bottomLeading, startRadius: 0, endRadius: geometry.size.width * 0.5)
            LyricVisualsView(model: visuals, targets: targets, accent: accent, secondary: secondary)
            lyricsLayer
            EdgeBeamView(geometry: geometry, accent: accent, secondary: secondary)
            chrome
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
        .onContinuousHover { phase in
            if case .active = phase { revealControls() }
        }
        .onAppear { revealControls() }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    private var lyricsLayer: some View {
        let lines = surrounding
        return VStack(spacing: geometry.size.height * 0.035) {
            if !lineLevel, let previous = lines.prev {
                Text(previous.text)
                    .font(appState.typeface.font(size: fontSize * 0.42, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.28))
                    .lineLimit(1).minimumScaleFactor(0.5)
            }
            if let current = lines.current {
                LyricLineView(words: current.words, fontSize: fontSize).id(current.id).transition(.opacity)
            } else {
                Text(appState.statusMessage ?? "♪")
                    .font(appState.typeface.font(size: fontSize * 0.5, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.45))
            }
            if !lineLevel, let next = lines.next {
                Text(next.text)
                    .font(appState.typeface.font(size: fontSize * 0.42, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.34))
                    .lineLimit(1).minimumScaleFactor(0.5)
            }
        }
        .padding(.horizontal, geometry.size.width * 0.07)
        .padding(.top, geometry.notchHeight)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeInOut(duration: 0.35), value: appState.currentLine?.id)
    }

    private var chrome: some View {
        ZStack {
            HStack(spacing: 14) {
                CoverArt(track: appState.currentTrack, size: 64)
                VStack(alignment: .leading, spacing: 4) {
                    Text(appState.currentTrack.title).font(.system(size: 15, weight: .semibold))
                    Text(appState.currentTrack.artist).font(.system(size: 12)).foregroundStyle(Color.white.opacity(0.5))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .padding(.leading, 44).padding(.bottom, 40)

            controlBar
                .opacity(controlsVisible ? 1 : 0)
                .allowsHitTesting(controlsVisible)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 36)

            Button(action: onClose) {
                Image(systemName: "xmark").font(.system(size: 13, weight: .bold))
                    .frame(width: 34, height: 34)
                    .background(Circle().fill(Color.white.opacity(0.1)))
            }
            .buttonStyle(.plain)
            .opacity(controlsVisible ? (hoverClose ? 1 : 0.5) : 0)
            .onHover { hoverClose = $0 }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            .padding(.top, geometry.notchHeight + 22).padding(.trailing, 28)
        }
    }

    private var controlBar: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Text(timeString(appState.playbackPosition)).frame(width: 40, alignment: .trailing)
                Slider(value: Binding(get: { appState.playbackPosition }, set: { appState.seek(to: $0) }),
                       in: 0...max(1, appState.currentTrack.duration))
                    .tint(accent).frame(width: 420)
                Text(timeString(appState.currentTrack.duration)).frame(width: 40, alignment: .leading)
            }
            .font(.system(size: 11).monospacedDigit()).foregroundStyle(Color.white.opacity(0.6))

            HStack(spacing: 30) {
                Button { appState.previousTrack() } label: { Image(systemName: "backward.end.fill") }
                Button { appState.togglePlayback() } label: {
                    Image(systemName: appState.isPlaying ? "pause.fill" : "play.fill")
                        .font(.system(size: 18, weight: .semibold)).foregroundStyle(Color.black)
                        .frame(width: 46, height: 46).background(Circle().fill(Color.white))
                }
                Button { appState.nextTrack() } label: { Image(systemName: "forward.end.fill") }
            }
            .buttonStyle(.plain).font(.system(size: 16)).foregroundStyle(Color.white.opacity(0.85))

            HStack(spacing: 14) {
                Button { stepStyle(-1) } label: { Image(systemName: "chevron.left") }
                Text(appState.selectedStyle).font(.system(size: 13, weight: .semibold)).frame(minWidth: 170)
                Button { stepStyle(1) } label: { Image(systemName: "chevron.right") }
            }
            .buttonStyle(.plain).foregroundStyle(Color.white.opacity(0.85))
            .padding(.horizontal, 16).padding(.vertical, 7)
            .background(Capsule().fill(Color.white.opacity(0.1)))

            Text("Space plays and pauses, arrow keys skip 5 seconds, Esc exits")
                .font(.system(size: 11)).foregroundStyle(Color.white.opacity(0.3))
        }
        .padding(.horizontal, 28).padding(.vertical, 18)
        .background(RoundedRectangle(cornerRadius: 22).fill(Color.black.opacity(0.45)))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }

    private func stepStyle(_ delta: Int) {
        let all = LyricStyle.allCases
        let current = all.firstIndex(where: { $0.rawValue == appState.selectedStyle }) ?? 0
        appState.selectedStyle = all[(current + delta + all.count) % all.count].rawValue
        revealControls()
    }

    private func revealControls() {
        withAnimation(.easeOut(duration: 0.2)) { controlsVisible = true }
        hideTask?.cancel()
        hideTask = Task {
            try? await Task.sleep(nanoseconds: 3_000_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(.easeIn(duration: 0.5)) { controlsVisible = false }
        }
    }

    private func timeString(_ value: TimeInterval) -> String {
        let seconds = max(0, Int(value))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
