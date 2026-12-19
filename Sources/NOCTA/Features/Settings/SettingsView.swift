import SwiftUI

struct SettingsView: View {
    @AppStorage("launchAtLogin") private var launchAtLogin = false
    @AppStorage("overlayOpacity") private var overlayOpacity = 0.85

    var body: some View {
        Form {
            Section("General") {
                Toggle("Launch at login", isOn: $launchAtLogin)
                Slider(value: $overlayOpacity, in: 0.2...1) {
                    Text("Overlay opacity")
                }
            }
            Section("Integrations") {
                LabeledContent("Apple Music", value: "Planned")
                LabeledContent("Spotify", value: "Pending platform approval")
                LabeledContent("Lyrics provider", value: "Not connected")
            }
        }
        .padding(20)
        .frame(width: 440, height: 300)
        .preferredColorScheme(.dark)
    }
}
