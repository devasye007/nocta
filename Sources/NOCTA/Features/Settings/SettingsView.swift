import AppKit
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var appState: AppState
    @AppStorage("nocta.launchAtLogin") private var launchAtLogin = false
    @AppStorage("nocta.reduceMotion") private var reduceMotion = false

    private let accents: [(String, String)] = [("Violet", "#A98BFF"), ("Rose", "#E58AA7"), ("Cyan", "#76CDE0"), ("Gold", "#D9B66F"), ("White", "#F2F0FA")]

    var body: some View {
        Form {
            Section("General") {
                Toggle("Launch at login (configuration placeholder)", isOn: $launchAtLogin)
                Toggle("Reduce motion", isOn: $reduceMotion)
                    .onValueChange(of: reduceMotion) { value in appState.animationEnabled = !value }
                Toggle("Show track information in Minimal Mode", isOn: $appState.showTrackInfo)
            }
            Section("Lyrics") {
                Picker("Visual style", selection: $appState.selectedStyle) {
                    ForEach(LyricStyle.allCases) { style in
                        Text(style.rawValue).tag(style.rawValue)
                    }
                }
                HStack {
                    Text("Font size")
                    Slider(value: $appState.lyricFontSize, in: 20...52, step: 1)
                    Text("\(Int(appState.lyricFontSize)) pt").monospacedDigit().frame(width: 48)
                }
                Picker("Overlay position", selection: $appState.overlayPosition) {
                    Text("Top").tag("Top")
                    Text("Centre").tag("Centre")
                    Text("Bottom").tag("Bottom")
                }
                Picker("Display", selection: $appState.overlayDisplay) {
                    Text("Main display").tag("main")
                    ForEach(NSScreen.screens, id: \.noctaID) { screen in
                        Text(screen.localizedName).tag(screen.noctaID)
                    }
                }
            }
            Section("Appearance") {
                Picker("Typeface", selection: $appState.lyricTypeface) {
                    ForEach(LyricTypeface.allCases) { face in
                        Text(face.rawValue).font(face.font(size: 13, weight: .regular)).tag(face.rawValue)
                    }
                }
                Toggle("Auto colours from album cover", isOn: $appState.matchAlbumColors)
                Picker("Accent colour", selection: $appState.accentHex) {
                    ForEach(accents, id: \.1) { Text($0.0).tag($0.1) }
                }
                HStack {
                    Text("Panel opacity")
                    Slider(value: $appState.overlayOpacity, in: 0.2...1)
                    Text("\(Int(appState.overlayOpacity * 100))%").monospacedDigit().frame(width: 42)
                }
            }
            Section("Integrations") {
                infoRow("Apple Music", "Detected automatically")
                infoRow("Spotify", "Detected automatically")
                infoRow("Lyrics providers", "LRCLIB, lrc.red")
                Text("NOCTA follows whatever is playing in Spotify or Apple Music. With nothing playing, it uses its bundled demo library.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            Section {
                Button("Restore default preferences", role: .destructive) {
                    appState.selectedStyle = "Kinetic"
                    appState.lyricFontSize = 34
                    appState.overlayOpacity = 0.88
                    appState.accentHex = "#A98BFF"
                    appState.animationEnabled = true
                    appState.showTrackInfo = true
                    appState.overlayPosition = "Bottom"
                    appState.overlayDisplay = "main"
                    appState.lyricTypeface = "Rounded"
                    appState.matchAlbumColors = true
                }
            }
        }
        .plainGroupedForm()
        .padding(20)
        .frame(maxWidth: 650, maxHeight: .infinity)
        .preferredColorScheme(.dark)
    }

    private func infoRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value).foregroundStyle(.secondary)
        }
    }
}
