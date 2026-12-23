import SwiftUI

private enum NOCTASection: String, CaseIterable, Identifiable {
    case home = "Overview", library = "Demo Library", appearance = "Appearance", settings = "Settings", integrations = "Integrations"
    var id: String { rawValue }
}

private enum Ink {
    static let night = Color(red: 0.039, green: 0.039, blue: 0.055)
    static let paper = Color(red: 0.93, green: 0.91, blue: 0.87)
    static let dim = Color(red: 0.93, green: 0.91, blue: 0.87).opacity(0.5)
    static let hair = Color(red: 0.93, green: 0.91, blue: 0.87).opacity(0.10)
}

private func serif(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
    .system(size: size, weight: weight, design: .serif)
}

struct DashboardView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var overlayController: OverlayController
    @EnvironmentObject private var fullscreenController: FullscreenController
    @State private var selection: NOCTASection = .home
    @State private var hovered: NOCTASection?
    @State private var openPanel: StagePanel?
    @State private var previewIndex = 0
    private static var autoShown = false

    private var accent: Color { appState.accent }

    var body: some View {
        HStack(spacing: 0) {
            sidebar
            Rectangle().fill(Ink.hair).frame(width: 1)
            Group {
                switch selection {
                case .home: overview
                case .library: library
                case .appearance: appearance
                case .settings: SettingsView()
                case .integrations: integrations
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .safeAreaInset(edge: .bottom, spacing: 0) { miniPlayer }
        }
        .background(Ink.night.ignoresSafeArea())
        .foregroundStyle(Ink.paper)
        .preferredColorScheme(.dark)
        .onAppear {
            if !Self.autoShown {
                Self.autoShown = true
                overlayController.showControl()
            }
        }
    }

    // MARK: Mini player

    /// Always visible, so play, pause and skip never scroll out of reach.
    private var miniPlayer: some View {
        HStack(spacing: 14) {
            CoverArt(track: appState.currentTrack, size: 40)
                .onTapGesture { fullscreenController.show() }
                .help("Open full screen")
            VStack(alignment: .leading, spacing: 1) {
                Text(appState.currentTrack.title).font(.system(size: 13, weight: .semibold)).lineLimit(1)
                Text(appState.currentTrack.artist).font(.system(size: 11)).foregroundStyle(Ink.dim).lineLimit(1)
            }
            .frame(maxWidth: 200, alignment: .leading)
            Button { appState.previousTrack() } label: { Image(systemName: "backward.fill").frame(width: 34, height: 34).contentShape(Circle()) }
            Button { appState.togglePlayback() } label: {
                Image(systemName: appState.isPlaying ? "pause.fill" : "play.fill").font(.system(size: 17, weight: .semibold))
                    .frame(width: 44, height: 44).contentShape(Circle())
            }
            Button { appState.nextTrack() } label: { Image(systemName: "forward.fill").frame(width: 34, height: 34).contentShape(Circle()) }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 16).padding(.vertical, 8)
        .liquidGlass(Capsule())
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity)
    }

    // MARK: Sidebar

    private var moon: some View {
        Circle().fill(accent)
            .overlay(Circle().fill(Ink.night).offset(x: 6, y: -4))
            .clipShape(Circle())
            .frame(width: 20, height: 20)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                moon
                Text("nocta").font(serif(24, .semibold))
            }
            .padding(.leading, 24).padding(.top, 52).padding(.bottom, 40)

            VStack(alignment: .leading, spacing: 2) {
                ForEach(NOCTASection.allCases) { navButton($0) }
            }

            Spacer()

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 7) {
                    Circle().fill(appState.isLive ? Color.green : Ink.dim).frame(width: 6, height: 6)
                    Text(appState.isLive ? "Following your player" : "Demo mode").font(.system(size: 12))
                }
                Text(appState.isLive ? "Spotify or Apple Music" : "Play a song to start").font(.system(size: 11)).foregroundStyle(Ink.dim)
            }
            .padding(.leading, 24).padding(.bottom, 26)
        }
        .frame(width: 208, alignment: .leading)
    }

    private func navButton(_ section: NOCTASection) -> some View {
        let selected = selection == section
        let hover = hovered == section
        return Button { selection = section } label: {
            HStack(spacing: 0) {
                Rectangle().fill(selected ? accent : Color.clear).frame(width: 2, height: 18)
                Text(section.rawValue)
                    .font(.system(size: 14, weight: selected ? .semibold : .regular))
                    .foregroundStyle(selected ? Ink.paper : (hover ? Ink.paper.opacity(0.85) : Ink.dim))
                    .padding(.leading, 22)
                Spacer()
            }
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { inside in
            if inside { hovered = section } else if hovered == section { hovered = nil }
        }
    }

    // MARK: Overview

    private func artColors(_ track: DemoTrack) -> [Color] {
        let colors = track.artworkColors.map { Color(hex: $0) }
        return colors.count >= 2 ? colors : [accent.opacity(0.9), Color.blue.opacity(0.35)]
    }

    private var overview: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                stage
                transport
                VStack(alignment: .leading, spacing: 8) {
                    Text("All styles").font(serif(22, .semibold))
                    Text("Click one to preview it above.").font(.system(size: 13)).foregroundStyle(Ink.dim)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 14) {
                            ForEach(Array(LyricStyle.allCases.enumerated()), id: \.element.id) { index, style in
                                styleTile(style, index: index)
                            }
                        }.padding(.vertical, 12)
                    }
                }
                .padding(.horizontal, 40).padding(.vertical, 34)
            }
        }
    }

    private var previewStyle: LyricStyle {
        LyricStyle.allCases[min(max(previewIndex, 0), LyricStyle.allCases.count - 1)]
    }

    private func group(of style: LyricStyle) -> String { style.group }

    private func step(_ delta: Int) {
        let count = LyricStyle.allCases.count
        withAnimation(.easeInOut(duration: 0.25)) { previewIndex = (previewIndex + delta + count) % count }
    }

    /// The memorable part: the current lyric in the style being previewed, over a slow field of the cover's colours.
    private var stage: some View {
        let colors = artColors(appState.currentTrack)
        let style = previewStyle
        let isSelected = appState.selectedStyle == style.rawValue
        return ZStack {
            VStack(spacing: 0) {
                topBar
                Spacer(minLength: 0)
                lyricBlock(style)
                Spacer(minLength: 0)
                VStack(alignment: .leading, spacing: 4) {
                    Text(group(of: style)).font(.system(size: 13)).foregroundStyle(Ink.dim)
                    Text(style.rawValue).font(serif(38, .semibold))
                    Text(style.detail).font(.system(size: 14)).foregroundStyle(Ink.paper.opacity(0.7))
                    HStack(spacing: 10) {
                        Button { appState.selectedStyle = style.rawValue } label: {
                            Text(isSelected ? "Selected" : "Select").font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(Ink.night).padding(.horizontal, 22).padding(.vertical, 9)
                                .background(Capsule().fill(Ink.paper.opacity(isSelected ? 0.6 : 1)))
                        }.buttonStyle(.plain).disabled(isSelected)
                        Button { appState.pinnedStyle = appState.pinnedStyle == style.rawValue ? "" : style.rawValue } label: {
                            Image(systemName: appState.pinnedStyle == style.rawValue ? "pin.fill" : "pin")
                                .font(.system(size: 13, weight: .semibold)).foregroundStyle(Ink.night)
                                .frame(width: 34, height: 34).background(Circle().fill(Ink.paper))
                        }.buttonStyle(.plain).help("Pin to the menu bar")
                        Button { overlayController.showControl() } label: {
                            Label("Show lyrics", systemImage: "rectangle.on.rectangle").font(.system(size: 12))
                        }.buttonStyle(.bordered)
                        Button { fullscreenController.show() } label: {
                            Label("Full screen", systemImage: "arrow.up.left.and.arrow.down.right").font(.system(size: 12))
                        }.buttonStyle(.bordered)
                        Spacer(minLength: 0)
                        if let message = appState.statusMessage {
                            Text(message).font(.system(size: 12)).foregroundStyle(Ink.dim).lineLimit(1)
                        }
                    }.padding(.top, 10)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 8) {
                    ForEach(0..<LyricStyle.allCases.count, id: \.self) { index in
                        Circle().fill(Ink.paper.opacity(index == previewIndex ? 1 : 0.28)).frame(width: 6, height: 6)
                    }
                }
                .frame(maxWidth: .infinity).padding(.top, 16)
            }
            .padding(.horizontal, 56).padding(.top, 16).padding(.bottom, 20)

            HStack {
                arrow("chevron.left") { step(-1) }
                Spacer()
                arrow("chevron.right") { step(1) }
            }.padding(.horizontal, 12)
        }
        .overlay(alignment: .topLeading) {
            if let panel = openPanel {
                StagePanelView(panel: panel)
                    .padding(.top, 66).padding(.leading, 56)
                    .transition(.opacity.combined(with: .offset(y: -6)))
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 470)
        .background(
            ZStack {
                Ink.night
                Circle().fill(colors[0].opacity(0.55)).frame(width: 520, height: 520).offset(x: -220, y: -120)
                Circle().fill(colors[1].opacity(0.40)).frame(width: 460, height: 460).offset(x: 260, y: 140)
                Circle().fill(accent.opacity(0.25)).frame(width: 300, height: 300).offset(x: 40, y: -160)
            }
            .blur(radius: 90)
            .overlay(LinearGradient(colors: [Color.clear, Ink.night], startPoint: .center, endPoint: .bottom))
        )
        .clipped()
        .onAppear { syncPreview() }
    }

    private func syncPreview() {
        if let index = LyricStyle.allCases.firstIndex(where: { $0.rawValue == appState.selectedStyle }) { previewIndex = index }
    }

    private func arrow(_ symbol: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 22, weight: .light))
                .foregroundStyle(Ink.paper.opacity(0.7)).frame(width: 36, height: 60).contentShape(Rectangle())
        }.buttonStyle(.plain)
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            HStack(spacing: 0) {
                ForEach(StagePanel.allCases) { item in
                    let open = openPanel == item
                    Button {
                        withAnimation(.easeOut(duration: 0.18)) { openPanel = open ? nil : item }
                    } label: {
                        Text(item.rawValue).font(.system(size: 13, weight: .medium)).lineLimit(1)
                            .padding(.horizontal, 13).padding(.vertical, 8)
                            .background(Capsule().fill(open ? Ink.paper.opacity(0.18) : Color.clear))
                            .contentShape(Capsule())
                    }.buttonStyle(.plain)
                }
            }
            .padding(4)
            .liquidGlass(Capsule())
            .fixedSize()

            Spacer(minLength: 8)

            HStack(spacing: 12) {
                playerDot("Spotify")
                playerDot("Music", label: "Music")
            }
            .padding(.horizontal, 14).padding(.vertical, 8)
            .liquidGlass(Capsule())
            .fixedSize()
        }
        .padding(.top, 4)
    }

    private func playerDot(_ name: String, label: String? = nil) -> some View {
        let active = appState.livePlayerName == name
        return HStack(spacing: 6) {
            Circle().fill(active ? Color.green : Ink.paper.opacity(0.3)).frame(width: 7, height: 7)
            Text(label ?? name).font(.system(size: 12)).foregroundStyle(active ? Ink.paper : Ink.dim)
        }
    }

    private func lyricBlock(_ style: LyricStyle) -> some View {
        VStack(spacing: 14) {
            if fullscreenController.isActive {
                Color.clear   // hidden behind full screen; animating here would only slow the lyrics down
            } else if appState.isPlaying, let interlude = appState.interlude {
                InterludeLayer(interlude: interlude).frame(height: 230)
            } else if appState.isPlaying, let line = appState.currentLine {
                LyricLineView(words: line.words, fontSize: 46, styleOverride: style)
                    .id(style == .feeling ? "feeling" : line.id)   // Feeling films its own cuts between lines
                    .transition(.opacity)
                if !style.isLineLevel, let next = appState.nextLine {
                    Text(next.text).font(serif(18)).foregroundStyle(Ink.paper.opacity(0.32)).lineLimit(1)
                }
            } else {
                DemoPreview(style: style)
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.easeOut(duration: 0.12), value: appState.currentLine?.id)
    }

    private func styleTile(_ style: LyricStyle, index: Int) -> some View {
        let colors = artColors(appState.currentTrack)
        let shown = index == previewIndex
        return Button { withAnimation(.easeInOut(duration: 0.25)) { previewIndex = index } } label: {
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(colors: [colors[0].opacity(0.85), colors[1].opacity(0.55), Ink.night], startPoint: .topLeading, endPoint: .bottomTrailing))
                Text(style.rawValue).font(serif(20, .semibold)).foregroundStyle(Ink.paper)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                if appState.selectedStyle == style.rawValue {
                    Image(systemName: "checkmark.circle.fill").padding(9).foregroundStyle(Ink.paper)
                }
            }
            .frame(width: 176, height: 108)
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(shown ? Ink.paper.opacity(0.8) : Ink.hair, lineWidth: shown ? 1.5 : 1))
            .contentShape(RoundedRectangle(cornerRadius: 16))
        }.buttonStyle(.plain)
    }

    private var transport: some View {
        VStack(spacing: 14) {
            HStack(spacing: 14) {
                CoverArt(track: appState.currentTrack, size: 56)
                    .onTapGesture { fullscreenController.show() }
                    .help("Open full screen")
                VStack(alignment: .leading, spacing: 2) {
                    Text(appState.currentTrack.title).font(serif(17, .semibold)).lineLimit(1)
                    Text(appState.currentTrack.artist).font(.system(size: 12)).foregroundStyle(Ink.dim).lineLimit(1)
                }
                Spacer()
            }
            Slider(value: Binding(get: { appState.playbackPosition }, set: { appState.seek(to: $0) }), in: 0...max(1, appState.currentTrack.duration))
                .tint(accent)
            HStack(spacing: 0) {
                Text(timeString(appState.playbackPosition)).frame(width: 48, alignment: .leading)
                Spacer()
                HStack(spacing: 26) {
                    Button { appState.previousTrack() } label: { Image(systemName: "backward.end.fill") }
                    Button { appState.togglePlayback() } label: {
                        Image(systemName: appState.isPlaying ? "pause.fill" : "play.fill").font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Ink.night).frame(width: 38, height: 38).background(Circle().fill(Ink.paper))
                    }
                    Button { appState.nextTrack() } label: { Image(systemName: "forward.end.fill") }
                }.buttonStyle(.plain).font(.system(size: 14))
                Spacer()
                Text(timeString(appState.currentTrack.duration)).frame(width: 48, alignment: .trailing)
            }
            .font(.system(size: 11).monospacedDigit()).foregroundStyle(Ink.dim)

            HStack(spacing: 10) {
                Text("Lyrics timing").font(.system(size: 12)).foregroundStyle(Ink.dim)
                Spacer()
                Button("Later") { appState.adjustLyricOffset(by: -0.1) }
                Text(String(format: "%+.1fs", appState.lyricOffset)).font(.system(size: 12).monospacedDigit())
                    .foregroundStyle(appState.lyricOffset == 0 ? Ink.dim : accent).frame(width: 48)
                Button("Earlier") { appState.adjustLyricOffset(by: 0.1) }
                if appState.lyricOffset != 0 { Button("Reset") { appState.resetLyricOffset() } }
            }.buttonStyle(.bordered).controlSize(.small)
        }
        .padding(.horizontal, 40).padding(.vertical, 22)
        .overlay(alignment: .top) { Rectangle().fill(Ink.hair).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 1) }
    }

    private var styleList: some View {
        VStack(alignment: .leading, spacing: 22) {
            ForEach(LyricStyle.groups, id: \.self) { name in
                let members = LyricStyle.allCases.filter { $0.group == name }
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(name).font(serif(19, .semibold))
                        Text("\(members.count)").font(.system(size: 12)).foregroundStyle(Ink.dim)
                    }.padding(.bottom, 6)
                    ForEach(members) { style in
                        let selected = appState.selectedStyle == style.rawValue
                        Button { appState.selectedStyle = style.rawValue } label: {
                            HStack(spacing: 16) {
                                Image(systemName: style.symbol).font(.system(size: 15)).frame(width: 22)
                                    .foregroundStyle(selected ? accent : Ink.dim)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(style.rawValue).font(.system(size: 15, weight: .semibold))
                                    Text(style.detail).font(.system(size: 12)).foregroundStyle(Ink.dim)
                                }
                                Spacer()
                                Circle().strokeBorder(selected ? accent : Ink.hair, lineWidth: 1.5)
                                    .background(Circle().fill(selected ? accent : Color.clear).padding(4))
                                    .frame(width: 18, height: 18)
                            }
                            .padding(.vertical, 11)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 1) }
                    }
                }
            }
        }
        .frame(maxWidth: 620)
    }

    // MARK: Other pages

    private var library: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                pageTitle("Demo Library", "A few songs to try NOCTA without a player running.")
                VStack(spacing: 0) {
                    ForEach(DemoTrack.library) { track in
                        Button { appState.selectTrack(track) } label: {
                            HStack(spacing: 16) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(LinearGradient(colors: artColors(track), startPoint: .topLeading, endPoint: .bottomTrailing))
                                    .overlay(Image(systemName: track.artworkSymbol).font(.system(size: 16)).foregroundStyle(Color.white.opacity(0.9)))
                                    .frame(width: 46, height: 46)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(track.title).font(serif(17, .semibold))
                                    Text("\(track.artist), \(track.album)").font(.system(size: 12)).foregroundStyle(Ink.dim)
                                }
                                Spacer()
                                if appState.currentTrackID == track.id && !appState.isLive {
                                    Image(systemName: "waveform").foregroundStyle(accent)
                                }
                                Text(timeString(track.duration)).font(.system(size: 12).monospacedDigit()).foregroundStyle(Ink.dim)
                            }
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .overlay(alignment: .bottom) { Rectangle().fill(Ink.hair).frame(height: 1) }
                    }
                }.frame(maxWidth: 640).padding(.top, 14)
            }.padding(40)
        }
    }

    private var appearance: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                pageTitle("Appearance", "Choose how lyrics look on your desktop.")
                VStack(alignment: .leading, spacing: 6) {
                    Text("Lyric style").font(serif(20, .semibold))
                    styleList
                }
                VStack(alignment: .leading, spacing: 14) {
                    Text("Type and colour").font(serif(20, .semibold))
                    HStack(spacing: 16) {
                        Text("Typeface").font(.system(size: 13)).foregroundStyle(Ink.dim)
                        Picker("", selection: $appState.lyricTypeface) {
                            ForEach(LyricTypeface.allCases) { face in Text(face.rawValue).tag(face.rawValue) }
                        }.labelsHidden().frame(width: 170)
                    }
                    Toggle("Take colours from the album cover", isOn: $appState.matchAlbumColors)
                }
                Button("Open the lyrics bar") { overlayController.showControl() }.buttonStyle(.borderedProminent).tint(accent).foregroundStyle(Color.black)
            }.padding(40)
        }
    }

    private var integrations: some View {
        VStack(alignment: .leading, spacing: 18) {
            pageTitle("Integrations", "Spotify and Apple Music are found automatically.")
            Text("Press play in either app and NOCTA follows along. Lyrics come from LRCLIB and lrc.red. Many songs have real word timing; for the rest, the words inside a line are estimated.")
                .font(.system(size: 14)).foregroundStyle(Ink.dim).frame(maxWidth: 520, alignment: .leading)
            if appState.isLive {
                Label("Player connected", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
            } else {
                Label("Open Spotify or Music and press play.", systemImage: "info.circle").foregroundStyle(Ink.dim)
            }
            Spacer()
        }.padding(40).frame(maxWidth: .infinity, alignment: .leading)
    }

    private func pageTitle(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(serif(34, .semibold))
            Text(subtitle).font(.system(size: 14)).foregroundStyle(Ink.dim)
        }
    }

    private func timeString(_ value: TimeInterval) -> String {
        let seconds = max(0, Int(value))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}


/// A short built-in song that loops, so every style can be browsed with no music playing.
private struct DemoPreview: View {
    let style: LyricStyle
    private let lines = DemoTrack.library[0].lyrics

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let total = (lines.last?.endTime ?? 10) + 1
            let t = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: total)
            let line = lines.last(where: { $0.startTime <= t }) ?? lines[0]
            LyricLineView(words: line.words, fontSize: 46, styleOverride: style, positionOverride: t, linesOverride: lines)
        }
    }
}
