import SwiftUI

/// Colour, strength, width and glow of the beam that runs round the screen edge.
struct BeamControls: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Picker("Motion", selection: $appState.beamMode) {
                ForEach(BeamMode.allCases) { Text($0.rawValue).tag($0.rawValue) }
            }.pickerStyle(.segmented).labelsHidden()
            Text((BeamMode(rawValue: appState.beamMode) ?? .travel).detail).font(.system(size: 11)).foregroundStyle(.secondary)
            Toggle("Match the album cover", isOn: $appState.beamUsesCover).toggleStyle(.switch)
            ColorPicker("Beam colour", selection: Binding(
                get: { Color(hex: appState.beamColorHex) },
                set: { appState.beamColorHex = hexString(from: $0) }
            ), supportsOpacity: false)
            .disabled(appState.beamUsesCover).opacity(appState.beamUsesCover ? 0.4 : 1)
            row("Intensity", $appState.beamIntensity, 0...1)
            row("Width", $appState.beamWidth, 1...14)
            row("Glow", $appState.beamGlow, 0...40)
            Toggle("Pulse with the beat", isOn: $appState.beamPulse).toggleStyle(.switch)
            if appState.beamPulse { beatSync }
        }
        .font(.system(size: 13))
    }

    private var beatSummary: String {
        _ = appState.beatRevision
        let engine = appState.beat
        if engine.isHearing && !engine.tapped { return "Following the real beat of the music." }
        guard engine.hasGrid else { return "No tempo found in the lyrics, so the light follows the words. Tap along to set it." }
        return "\(Int(engine.bpm.rounded())) BPM, " + (engine.tapped ? "set by you" : "found from the lyrics")
    }

    @ViewBuilder
    private var beatSync: some View {
        if #available(macOS 14.2, *) { Toggle("Listen to the music", isOn: $appState.hearBeat).toggleStyle(.switch) }
        Text(beatSummary).font(.system(size: 11)).foregroundStyle(.secondary)
        HStack {
            Button("Tap to the beat") { appState.tapBeat() }.buttonStyle(.bordered)
            if appState.beat.tapped { Button("Reset") { appState.resetBeat() }.buttonStyle(.bordered) }
        }
        Text("Tap four times or more along with the music.").font(.system(size: 11)).foregroundStyle(.secondary)
        row("Timing", $appState.beamShift, -0.3...0.3)
        Text(appState.beamShift >= 0 ? "Light \(String(format: "%.2f", appState.beamShift)) s early" : "Light \(String(format: "%.2f", -appState.beamShift)) s late")
            .font(.system(size: 11)).foregroundStyle(.secondary)
    }

    private func row(_ title: String, _ value: Binding<Double>, _ range: ClosedRange<Double>) -> some View {
        HStack {
            Text(title).frame(width: 70, alignment: .leading)
            Slider(value: value, in: range)
        }
    }
}
