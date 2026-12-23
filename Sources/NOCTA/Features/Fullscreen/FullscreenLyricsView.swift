import AppKit
import SwiftUI

private enum ControlPanel { case none, palette, beam, settings }

/// Where the small cover beside the song name sits, so the background can fold into it.
private struct ThumbFrameKey: PreferenceKey {
    static var defaultValue: CGRect = .zero
    static func reduce(value: inout CGRect, nextValue: () -> CGRect) {
        let next = nextValue()
        if next != .zero { value = next }
    }
}

struct FullscreenLyricsView: View {
    @EnvironmentObject private var appState: AppState
    let geometry: ScreenGeometry
    let onClose: () -> Void
    @State private var visuals = VisualsModel()
    @State private var scenes = ScenePlanStore()
    @ObservedObject private var sceneEngine = SceneEngine.shared
    @State private var controlsVisible = true
    @State private var hideTask: Task<Void, Never>?
    @State private var panel: ControlPanel = .none
    @StateObject private var cover = CoverLoader()
    @State private var changeStart: Date?
    @State private var oldCover: NSImage?
    /// True when the background has been folded into the small cover, leaving the lyrics and edge light on black.
    @State private var folded = false
    @State private var stageMounted = true
    @State private var thumbFrame: CGRect = .zero

    private var accent: Color { appState.accent }
    private var secondary: Color { appState.secondaryAccent }
    private var fontSize: CGFloat { appState.lyricFontSize * 2.2 }
    private var lineLevel: Bool { (LyricStyle(rawValue: appState.selectedStyle) ?? .kinetic).isLineLevel }
    private var mode: CoverMode { CoverMode(rawValue: appState.coverMode) ?? .original }
    /// The beat clock for the light and covers, or nil when pulsing is off.
    private var beat: BeatEngine? { appState.beamPulse ? appState.beat : nil }
    /// The feeling of the line being sung (neutral when mood visuals are off).
    private var mood: LineMood { appState.moodVisuals ? appState.currentMood : .neutral }
    private var moodColor: Color { mood.emotion.color }

    private var beamPrimary: Color { appState.beamUsesCover ? accent : Color(hex: appState.beamColorHex) }
    private var beamSecondary: Color { appState.beamUsesCover ? secondary : Color(hex: appState.beamColorHex).opacity(0.75) }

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
            if stageMounted { foldingStage }
            lyricsLayer
                .opacity(appState.interlude == nil ? 1 : 0)
                .animation(.easeOut(duration: appState.interlude == nil ? 0.1 : 0.7), value: appState.interlude == nil)
            if let interlude = appState.interlude {
                InterludeLayer(interlude: interlude)
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .id(interlude.from)
            }
            EdgeBeamView(geometry: geometry, primary: beamPrimary, secondary: beamSecondary,
                         intensity: appState.beamIntensity, width: appState.beamWidth, glow: appState.beamGlow,
                         mode: BeamMode(rawValue: appState.beamMode) ?? .travel,
                         beat: beat)
            chrome
        }
        .frame(width: geometry.size.width, height: geometry.size.height)
        .coordinateSpace(name: "fullscreen")
        .onPreferenceChange(ThumbFrameKey.self) { thumbFrame = $0 }
        .onReceive(NotificationCenter.default.publisher(for: .noctaMouseMoved)) { _ in revealControls() }
        .onAppear { sceneEngine.start(); cover.load(appState.currentTrack.artworkURL); revealControls() }
        .onValueChange(of: appState.currentTrack.artworkURL) { url in cover.load(url) }
        .onValueChange(of: appState.currentTrack.id) { _ in
            oldCover = cover.image
            let mark = Date()
            changeStart = mark
            Task {
                try? await Task.sleep(nanoseconds: 4_000_000_000)
                if changeStart == mark { changeStart = nil }
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
    }

    /// Everything behind the lyrics.
    private var stage: some View {
        ZStack {
            backdrop
            LinearGradient(colors: [Color.black.opacity(0.2 + 0.2 * appState.backdropDim), Color.black.opacity(0.1 + 0.25 * appState.backdropDim), Color.black.opacity(0.45 + 0.3 * appState.backdropDim)], startPoint: .top, endPoint: .bottom)
            // A soft dark pool behind the words, so they stay readable over any cover.
            RadialGradient(colors: [Color.black.opacity(0.75 * appState.backdropDim), .clear], center: .center, startRadius: 0, endRadius: geometry.size.width * 0.5)
                .scaleEffect(x: 1, y: 0.55)
            if mode == .scene, sceneEngine.state == .failed {
                LyricVisualsView(model: visuals, targets: targets, accent: accent, secondary: secondary)
            }
            // Covers that morph on their own (Codestyle, Microdots, Stitch) need no extra mixing.
            if sceneEngine.coverState == .failed, let start = changeStart, mode != .scene, mode != .codestyle, mode != .microdots, mode != .stitch {
                TrackTransitionView(start: start, old: oldCover, accent: accent, secondary: secondary)
            }
        }
        .allowsHitTesting(false)
    }

    /// The background, either filling the screen or shrunk onto the small cover beside the song name.
    private var foldingStage: some View {
        let full = geometry.size
        let small = thumbFrame == .zero ? CGRect(x: full.width / 2 - 28, y: full.height - 300, width: 56, height: 56) : thumbFrame
        let width = folded ? small.width : full.width
        let height = folded ? small.height : full.height
        let scale = max(width / full.width, height / full.height)
        return stage
            .frame(width: full.width, height: full.height)
            .opacity(folded ? 0 : 1)
            .animation(folded ? Animation.easeIn(duration: 0.15).delay(0.32) : Animation.easeOut(duration: 0.1), value: folded)
            .scaleEffect(scale)
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: folded ? 9 : 0, style: .continuous))
            .position(x: folded ? small.midX : full.width / 2, y: folded ? small.midY : full.height / 2)
    }

    private func toggleFold() {
        revealControls()
        if folded {
            stageMounted = true
            // One frame at the small size first, so it grows out of the cover instead of just appearing.
            DispatchQueue.main.async {
                withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) { folded = false }
            }
        } else {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.86)) { folded = true }
            Task {
                try? await Task.sleep(nanoseconds: 700_000_000)
                if folded { stageMounted = false }
            }
        }
    }

    /// The place the current line is set in.
    private var currentScene: Int {
        let lines = appState.currentTrack.lyrics
        let index = appState.currentLine.flatMap { line in lines.firstIndex { $0.startTime == line.startTime } } ?? 0
        return scenes.scene(for: lines, moods: appState.lineMoods, revision: appState.moodRevision, at: index).shader
    }

    /// The album cover drawn by the graphics chip; the older SwiftUI versions below only stand in if that can't start.
    @ViewBuilder
    private var backdrop: some View {
        if mode != .scene, sceneEngine.coverState != .failed {
            if let pipeline = sceneEngine.coverPipeline, let queue = sceneEngine.queue {
                CoverBackdrop(mode: mode, cover: cover, tones: appState.currentTrack.artworkColors, beat: beat, pipeline: pipeline, queue: queue)
                if mode == .headliner { HeadlineRows(title: appState.currentTrack.title) }
            }
        } else {
            drawnBackdrop
        }
    }

    @ViewBuilder
    private var drawnBackdrop: some View {
        switch mode {
        case .original:
            MotionArtwork(cover: cover, track: appState.currentTrack, beat: beat)
        case .microdots:
            CoverDotsView(cover: cover, beat: beat)
        case .codestyle:
            CoverCodeView(cover: cover, beat: beat)
        case .headliner:
            CoverHeadlinerView(cover: cover, track: appState.currentTrack, beat: beat)
        case .stitch:
            CoverStitchView(cover: cover, track: appState.currentTrack, beat: beat)
        case .scene:
            ZStack {
                RadialGradient(colors: [accent.opacity(0.24), .clear], center: UnitPoint(x: 0.5, y: 0.55), startRadius: 0, endRadius: geometry.size.width * 0.6)
                RadialGradient(colors: [secondary.opacity(0.16), .clear], center: .bottomLeading, startRadius: 0, endRadius: geometry.size.width * 0.5)
                if let pipeline = sceneEngine.pipeline, let queue = sceneEngine.queue {
                    SceneBackdrop(scene: currentScene, beat: beat, pipeline: pipeline, queue: queue).transition(.opacity)
                }
            }
        }
    }

    @ViewBuilder
    private var lyricsLayer: some View {
        if appState.selectedStyle == LyricStyle.feeling.rawValue, let current = appState.currentLine {
            // The whole screen is the frame.
            LyricLineView(words: current.words, fontSize: fontSize, fillsScreen: true)
                .frame(width: geometry.size.width, height: geometry.size.height)
                .allowsHitTesting(false)
        } else {
            lyricsColumn
        }
    }

    private var lyricsColumn: some View {
        let lines = surrounding
        return VStack(spacing: geometry.size.height * 0.035) {
            if !lineLevel, let previous = lines.prev {
                Text(previous.text)
                    .font(appState.typeface.font(size: fontSize * 0.42, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.32))
                    .lineLimit(1).minimumScaleFactor(0.5)
            }
            if let current = lines.current {
                LyricLineView(words: current.words, fontSize: fontSize).id(current.id).transition(.opacity)
            } else {
                Color.clear.frame(height: 1)   // `InterludeLayer` fills the screen
            }
            if !lineLevel, let next = lines.next {
                Text(next.text)
                    .font(appState.typeface.font(size: fontSize * 0.42, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.4))
                    .lineLimit(1).minimumScaleFactor(0.5)
            }
        }
        .shadow(color: .black.opacity(0.75), radius: 7, y: 1)
        .padding(.horizontal, geometry.size.width * 0.07)
        .padding(.top, geometry.notchHeight)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .animation(.easeOut(duration: 0.12), value: appState.currentLine?.id)
    }

    // MARK: Controls

    private var chrome: some View {
        ZStack {
            if panel != .none {
                Color.black.opacity(0.001).contentShape(Rectangle()).onTapGesture { closePanel() }
            }
            controls
                .opacity(controlsVisible ? 1 : 0)
                .allowsHitTesting(controlsVisible)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, 30)
            sidePanel
        }
    }

    private func glassButton(_ symbol: String, size: CGFloat = 50, active: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: size * 0.38, weight: .semibold)).foregroundStyle(Color.white)
                .frame(width: size, height: size).contentShape(Circle())
        }
        .buttonStyle(.plain)
        .liquidGlass(Circle(), interactive: true)
        .overlay(Circle().stroke(accent.opacity(active ? 0.9 : 0), lineWidth: 2))
    }

    private func skip(_ seconds: Double) {
        appState.seek(to: min(max(0, appState.playbackPosition + seconds), appState.currentTrack.duration))
        revealControls()
    }

    private func toggle(_ target: ControlPanel) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) { panel = panel == target ? .none : target }
        revealControls()
    }

    private func closePanel() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.9)) { panel = .none }
        revealControls()
    }

    private func cycleBeamMode() {
        let all = BeamMode.allCases
        let current = all.firstIndex { $0.rawValue == appState.beamMode } ?? 0
        appState.beamMode = all[(current + 1) % all.count].rawValue
        revealControls()
    }

    private var controls: some View {
        VStack(spacing: 18) {
            HStack(spacing: 14) {
                Button { toggleFold() } label: {
                    CoverArt(track: appState.currentTrack, size: 56).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help(folded ? "Bring the background back" : "Fold the background away")
                .background(GeometryReader { proxy in
                    Color.clear.preference(key: ThumbFrameKey.self, value: proxy.frame(in: .named("fullscreen")))
                })
                VStack(alignment: .leading, spacing: 2) {
                    Text(appState.currentTrack.title).font(.system(size: 17, weight: .semibold))
                    Text(appState.currentTrack.artist).font(.system(size: 13)).foregroundStyle(Color.white.opacity(0.65))
                    if appState.moodVisuals, !appState.currentTrack.lyrics.isEmpty {
                        Text(mood.emotion.title).font(.system(size: 11, weight: .medium)).foregroundStyle(moodColor)
                            .animation(.easeInOut(duration: 0.6), value: mood.emotion)
                    }
                }
            }
            .shadow(color: .black.opacity(0.6), radius: 8)

            HStack(spacing: 12) {
                Text(timeString(appState.playbackPosition)).frame(width: 40, alignment: .trailing)
                Slider(value: Binding(get: { appState.playbackPosition }, set: { appState.seek(to: $0) }),
                       in: 0...max(1, appState.currentTrack.duration))
                    .tint(accent).frame(width: 340)
                Text(timeString(appState.currentTrack.duration)).frame(width: 40, alignment: .leading)
            }
            .font(.system(size: 11).monospacedDigit()).foregroundStyle(Color.white.opacity(0.75))
            .padding(.horizontal, 18).padding(.vertical, 8)
            .liquidGlass(Capsule())

            HStack(spacing: 14) {
                glassButton("gobackward.15", size: 48) { skip(-15) }
                glassButton("backward.fill", size: 54) { appState.previousTrack(); revealControls() }
                glassButton(appState.isPlaying ? "pause.fill" : "play.fill", size: 72) { appState.togglePlayback(); revealControls() }
                glassButton("forward.fill", size: 54) { appState.nextTrack(); revealControls() }
                glassButton("goforward.15", size: 48) { skip(15) }
            }

            HStack(spacing: 14) {
                glassButton("paintpalette.fill", size: 46, active: panel == .palette) { toggle(.palette) }
                glassButton("waveform", size: 46) { cycleBeamMode() }
                glassButton("lightbulb.fill", size: 46, active: panel == .beam) { toggle(.beam) }
                Button { toggle(.settings) } label: {
                    Text("Settings").font(.system(size: 14, weight: .semibold)).foregroundStyle(Color.white)
                        .padding(.horizontal, 26).frame(height: 46).contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .liquidGlass(Capsule(), interactive: true)
                .overlay(Capsule().stroke(accent.opacity(panel == .settings ? 0.9 : 0), lineWidth: 2))
                glassButton("display", size: 46, active: appState.keepAwake) { appState.keepAwake.toggle(); revealControls() }
                glassButton("arrow.down.right.and.arrow.up.left", size: 46) { onClose() }
            }
        }
    }

    // MARK: Side panels

    @ViewBuilder
    private var sidePanel: some View {
        if panel != .none {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 12) {
                    switch panel {
                    case .palette: paletteContent
                    case .beam: beamContent
                    case .settings: settingsContent
                    case .none: EmptyView()
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(width: 340, height: 440)
            .liquidGlass(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            .padding(.leading, 36).padding(.bottom, 34)
            .transition(.move(edge: .leading).combined(with: .opacity))
        }
    }

    private func heading(_ text: String) -> some View {
        Text(text).font(.system(size: 12, weight: .semibold)).foregroundStyle(Color.white.opacity(0.6))
    }

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).font(.system(size: 12, weight: .medium)).lineLimit(1).minimumScaleFactor(0.7)
                .foregroundStyle(Color.white)
                .padding(.horizontal, 10).padding(.vertical, 8).frame(maxWidth: .infinity)
                .background(Capsule().fill(Color.white.opacity(selected ? 0.3 : 0.08)))
                .overlay(Capsule().stroke(Color.white.opacity(selected ? 0.6 : 0), lineWidth: 1))
                .contentShape(Capsule())
        }.buttonStyle(.plain)
    }

    private let twoColumns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]

    @ViewBuilder
    private var paletteContent: some View {
        heading("Cover")
        LazyVGrid(columns: twoColumns, spacing: 8) {
            ForEach(CoverMode.allCases) { item in
                chip(item.rawValue, selected: appState.coverMode == item.rawValue) { appState.coverMode = item.rawValue }
            }
        }
        ForEach(LyricStyle.groups, id: \.self) { group in
            heading(group)
            LazyVGrid(columns: twoColumns, spacing: 8) {
                ForEach(LyricStyle.allCases.filter { $0.group == group }) { item in
                    chip(item.rawValue, selected: appState.selectedStyle == item.rawValue) { appState.selectedStyle = item.rawValue }
                }
            }
        }
    }

    @ViewBuilder
    private var beamContent: some View {
        heading("Edge light")
        BeamControls()
    }

    @ViewBuilder
    private var settingsContent: some View {
        heading("Lyric size")
        Slider(value: $appState.lyricFontSize, in: 20...64).tint(accent)
        heading("Lyric timing: \(String(format: "%+.2f", appState.lyricTiming)) s")
        Slider(value: $appState.lyricTiming, in: -0.6...0.6).tint(accent)
        Text("Right shows words earlier, left later. Speaker or headphone delay found: \(String(format: "%.2f", appState.outputLatency)) s.")
            .font(.system(size: 11)).foregroundStyle(.secondary)
        if !appState.currentTrack.lyrics.isEmpty {
            Text(appState.hasExactTiming ? "This song has real word-by-word timing." : "Only line timing exists for this song, so the letters inside each line are estimated.")
                .font(.system(size: 11)).foregroundStyle(.secondary)
            if appState.lyricSource == LrcRedClient.name, let site = URL(string: "https://lrc.red") {
                Link("Lyrics from lrc.red", destination: site).font(.system(size: 11))
            }
        }
        heading("Backdrop darkness")
        Slider(value: $appState.backdropDim, in: 0...1).tint(accent)
        heading("Font")
        LazyVGrid(columns: twoColumns, spacing: 8) {
            ForEach(LyricTypeface.allCases) { face in
                chip(face.displayName, selected: appState.lyricTypeface == face.rawValue) { appState.lyricTypeface = face.rawValue }
            }
        }
        Toggle("Show the feeling of the lyrics", isOn: $appState.moodVisuals).toggleStyle(.switch).font(.system(size: 13))
        Text(appState.lyricsUnderstood ? "This song was read by Apple Intelligence on this Mac." : (LyricReader.isAvailable ? "Feelings are from word lists until Apple Intelligence has read this song." : "Feelings are from word lists. Turn on Apple Intelligence in System Settings for a deeper reading."))
            .font(.system(size: 11)).foregroundStyle(.secondary)
        Toggle("Keep the screen awake", isOn: $appState.keepAwake).toggleStyle(.switch).font(.system(size: 13))
    }

    private func revealControls() {
        withAnimation(.easeOut(duration: 0.2)) { controlsVisible = true }
        hideTask?.cancel()
        hideTask = Task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            guard !Task.isCancelled, panel == .none else { return }
            withAnimation(.easeIn(duration: 0.5)) { controlsVisible = false }
        }
    }

    private func timeString(_ value: TimeInterval) -> String {
        let seconds = max(0, Int(value))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
