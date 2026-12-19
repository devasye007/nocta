import SwiftUI

private enum NOCTASection: String, CaseIterable, Identifiable {
    case home = "Overview", library = "Demo Library", appearance = "Appearance", settings = "Settings", integrations = "Integrations"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .home: "square.grid.2x2"
        case .library: "music.note.list"
        case .appearance: "paintpalette"
        case .settings: "gearshape"
        case .integrations: "arrow.triangle.branch"
        }
    }
}

struct DashboardView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var overlayController: OverlayController
    @State private var selection: NOCTASection? = .home

    private let bg = Color(red: 0.047, green: 0.047, blue: 0.063)
    private var accent: Color { Color(hex: appState.accentHex) }

    var body: some View {
        NavigationSplitView {
            VStack(alignment: .leading, spacing: 24) {
                Label("NOCTA", systemImage: "waveform")
                    .font(.system(size: 17, weight: .bold, design: .rounded)).tracking(3)
                    .foregroundStyle(accent).padding(.horizontal, 16).padding(.top, 24)
                List(selection: $selection) {
                    Section("WORKSPACE") {
                        ForEach(NOCTASection.allCases) { section in
                            Label(section.rawValue, systemImage: section.symbol).tag(Optional(section))
                        }
                    }
                }.listStyle(.sidebar).scrollContentBackground(.hidden)
                Spacer()
                HStack(spacing: 8) {
                    Circle().fill(.green).frame(width: 7, height: 7)
                    Text("Demo engine ready").font(.caption).foregroundStyle(.secondary)
                }.padding(16)
            }
            .frame(minWidth: 190).background(Color(red: 0.065, green: 0.065, blue: 0.085))
        } detail: {
            Group {
                switch selection ?? .home {
                case .home: overview
                case .library: library
                case .appearance: appearance
                case .settings: SettingsView()
                case .integrations: integrations
                }
            }.frame(maxWidth: .infinity, maxHeight: .infinity).background(bg)
        }
        .navigationSplitViewStyle(.balanced)
        .frame(minWidth: 900, minHeight: 640)
        .preferredColorScheme(.dark)
    }

    private var overview: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                VStack(alignment: .leading, spacing: 7) {
                    Text("YOUR MUSIC, YOUR WORLD.").font(.system(size: 9, weight: .bold)).tracking(2.5).foregroundStyle(accent)
                    Text("Make music visible.").font(.system(size: 31, weight: .semibold))
                    Text("Explore the NOCTA demo experience.").font(.system(size: 13)).foregroundStyle(.white.opacity(0.45))
                }
                playerCard
                HStack(spacing: 12) {
                    styleCard("Kinetic", "Words in motion", "textformat")
                    styleCard("Ambient", "Soft and atmospheric", "sparkles")
                    styleCard("Focus", "Minimal typography", "viewfinder")
                }
                HStack {
                    Label("DEMO MODE", systemImage: "waveform").foregroundStyle(accent)
                    Spacer()
                    Text("No music service connected").foregroundStyle(.secondary)
                }.font(.caption).padding(16).background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 14))
            }.padding(32)
        }
    }

    private var playerCard: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Text("NOW PLAYING").font(.system(size: 10, weight: .bold)).tracking(2)
                Spacer()
                Text("LOCAL DEMO").font(.system(size: 9, weight: .bold)).tracking(1.2).foregroundStyle(accent)
            }
            HStack(spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 17).fill(LinearGradient(colors: [accent.opacity(0.9), Color.blue.opacity(0.35)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    Image(systemName: appState.currentTrack.artworkSymbol).font(.system(size: 36, weight: .light))
                }.frame(width: 92, height: 92)
                VStack(alignment: .leading, spacing: 5) {
                    Text(appState.currentTrack.title).font(.system(size: 21, weight: .semibold))
                    Text(appState.currentTrack.artist).font(.system(size: 13)).foregroundStyle(.white.opacity(0.5))
                    Text(appState.currentTrack.album).font(.system(size: 10)).foregroundStyle(.white.opacity(0.35))
                }
                Spacer()
                Button { overlayController.showControl() } label: {
                    Label("Show lyrics", systemImage: "rectangle.on.rectangle").font(.system(size: 11, weight: .semibold))
                }.buttonStyle(.borderedProminent).tint(accent)
            }
            Slider(value: Binding(get: { appState.playbackPosition }, set: { appState.seek(to: $0) }), in: 0...appState.currentTrack.duration)
                .tint(accent)
            HStack {
                Text(timeString(appState.playbackPosition))
                Spacer()
                HStack(spacing: 22) {
                    Button { appState.previousTrack() } label: { Image(systemName: "backward.end.fill") }
                    Button { appState.togglePlayback() } label: { Image(systemName: appState.isPlaying ? "pause.fill" : "play.fill").font(.system(size: 18)) }
                    Button { appState.nextTrack() } label: { Image(systemName: "forward.end.fill") }
                }.buttonStyle(.plain).font(.system(size: 14))
                Spacer()
                Text(timeString(appState.currentTrack.duration))
            }.font(.system(size: 10, design: .monospaced)).foregroundStyle(.white.opacity(0.55))
            if let line = appState.currentLine {
                VStack(alignment: .leading, spacing: 7) {
                    Text("LIVE LYRICS").font(.system(size: 9, weight: .bold)).tracking(1.5).foregroundStyle(accent)
                    Text(line.text).font(.system(size: 16, weight: .medium)).foregroundStyle(.white.opacity(0.85))
                    if let next = appState.nextLine { Text(next.text).font(.system(size: 12)).foregroundStyle(.white.opacity(0.3)) }
                }.padding(.top, 3)
            }
        }.padding(22).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 20))
            .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.07), lineWidth: 1))
    }

    private func styleCard(_ title: String, _ detail: String, _ symbol: String) -> some View {
        Button { appState.selectedStyle = title } label: {
            VStack(alignment: .leading, spacing: 12) {
                Image(systemName: symbol).font(.system(size: 20)).foregroundStyle(accent)
                Text(title).font(.system(size: 13, weight: .semibold))
                Text(detail).font(.system(size: 10)).foregroundStyle(.secondary)
                if appState.selectedStyle == title { Text("SELECTED").font(.system(size: 8, weight: .bold)).tracking(1).foregroundStyle(accent) }
            }.frame(maxWidth: .infinity, minHeight: 100, alignment: .leading).padding(15)
                .background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).stroke(appState.selectedStyle == title ? accent.opacity(0.7) : .white.opacity(0.06)))
        }.buttonStyle(.plain)
    }

    private var library: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                pageTitle("Demo Library", "A small local catalogue to test NOCTA without integrations.")
                ForEach(DemoTrack.library) { track in
                    Button { appState.selectTrack(track) } label: {
                        HStack(spacing: 14) {
                            Image(systemName: track.artworkSymbol).font(.system(size: 24)).frame(width: 58, height: 58)
                                .background(LinearGradient(colors: [accent.opacity(0.65), .blue.opacity(0.25)], startPoint: .topLeading, endPoint: .bottomTrailing), in: RoundedRectangle(cornerRadius: 12))
                            VStack(alignment: .leading, spacing: 4) {
                                Text(track.title).font(.system(size: 14, weight: .semibold))
                                Text("\(track.artist) · \(track.album)").font(.system(size: 11)).foregroundStyle(.secondary)
                            }
                            Spacer()
                            if appState.currentTrackID == track.id { Image(systemName: "waveform").foregroundStyle(accent) }
                            Text(timeString(track.duration)).font(.system(size: 10, design: .monospaced)).foregroundStyle(.secondary)
                        }.padding(13).background(.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 14))
                    }.buttonStyle(.plain)
                }
            }.padding(32)
        }
    }

    private var appearance: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                pageTitle("Appearance", "Shape the way lyrics appear across your desktop.")
                HStack { Text("LYRIC STYLE"); Spacer(); Text(appState.selectedStyle).foregroundStyle(accent) }.font(.system(size: 10, weight: .bold)).tracking(1.4)
                HStack {
                    styleCard("Kinetic", "Word-led motion", "textformat")
                    styleCard("Ambient", "Atmospheric", "sparkles")
                    styleCard("Focus", "Quiet and clear", "viewfinder")
                }
                Text("The selected style is saved and used by the lyrics experience. Fine-grained animation presets will be expanded in a later visual pass.")
                    .font(.caption).foregroundStyle(.secondary)
                Button("Open overlay in Control Mode") { overlayController.showControl() }.buttonStyle(.borderedProminent).tint(accent)
            }.padding(32)
        }
    }

    private var integrations: some View {
        VStack(alignment: .leading, spacing: 18) {
            pageTitle("Integrations", "Intentionally excluded from this milestone.")
            Text("NOCTA is fully testable in local demo mode. Apple Music, Spotify and external lyrics-provider adapters are not connected.")
                .foregroundStyle(.secondary)
            Label("Demo playback and timed lyrics are available now.", systemImage: "checkmark.circle.fill").foregroundStyle(.green)
            Label("External provider support requires separate permissions and licensing.", systemImage: "info.circle").foregroundStyle(.secondary)
            Spacer()
        }.padding(32).frame(maxWidth: .infinity, alignment: .leading)
    }

    private func pageTitle(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(title).font(.system(size: 30, weight: .semibold))
            Text(subtitle).font(.system(size: 13)).foregroundStyle(.white.opacity(0.45))
        }
    }

    private func timeString(_ value: TimeInterval) -> String {
        let seconds = max(0, Int(value))
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
