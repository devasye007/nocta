import AppKit
import SwiftUI

enum StagePanel: String, CaseIterable, Identifiable {
    case size = "Size", font = "Font", lockScreen = "Lock Screen", aesthetics = "Aesthetics"
    var id: String { rawValue }
}

extension LyricTypeface {
    var displayName: String {
        switch self {
        case .rounded: "SF Rounded"
        case .sans: "SF Pro"
        case .serif: "New York"
        case .mono: "SF Mono"
        case .avenir: "Avenir Next"
        case .futura: "Futura"
        case .georgia: "Georgia"
        }
    }
}

func hexString(from color: Color) -> String {
    let ns = NSColor(color).usingColorSpace(.sRGB) ?? NSColor.white
    return String(format: "#%02X%02X%02X", Int(round(ns.redComponent * 255)), Int(round(ns.greenComponent * 255)), Int(round(ns.blueComponent * 255)))
}

/// The small panel that opens under the Size / Font / Lock Screen / Aesthetics pill.
struct StagePanelView: View {
    @EnvironmentObject private var appState: AppState
    let panel: StagePanel

    private let paper = Color(red: 0.93, green: 0.91, blue: 0.87)

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            switch panel {
            case .size: size
            case .font: font
            case .lockScreen: lockScreen
            case .aesthetics: aesthetics
            }
        }
        .padding(18)
        .frame(width: 340, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18).fill(Color(white: 0.11).opacity(0.94)))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(paper.opacity(0.12), lineWidth: 1))
        .shadow(color: .black.opacity(0.4), radius: 24, y: 10)
    }

    private var size: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Text("A").font(.system(size: 11, weight: .semibold))
                Slider(value: $appState.lyricFontSize, in: 20...64).tint(appState.accent)
                Text("A").font(.system(size: 22, weight: .semibold))
            }
            HStack {
                Text("\(Int((appState.lyricFontSize / 34 * 100).rounded()))%").font(.system(size: 14).monospacedDigit())
                Spacer()
                Button("Reset") { appState.lyricFontSize = 34 }.buttonStyle(.bordered).controlSize(.small)
            }
        }
    }

    private var font: some View {
        VStack(spacing: 2) {
            ForEach(LyricTypeface.allCases) { face in
                let selected = appState.lyricTypeface == face.rawValue
                Button { appState.lyricTypeface = face.rawValue } label: {
                    HStack {
                        Text(face.displayName).font(face.font(size: 17, weight: .semibold))
                        Spacer()
                        if selected { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)) }
                    }
                    .padding(.horizontal, 12).padding(.vertical, 8)
                    .background(RoundedRectangle(cornerRadius: 9).fill(selected ? paper.opacity(0.12) : Color.clear))
                    .contentShape(Rectangle())
                }.buttonStyle(.plain)
            }
        }
    }

    private var lockScreen: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $appState.showOnLockScreen) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Show lyrics on the lock screen").font(.system(size: 13, weight: .medium))
                    Text("Experimental. Uses private macOS features.").font(.system(size: 11)).foregroundStyle(paper.opacity(0.5))
                }
            }.toggleStyle(.switch)
            Toggle(isOn: $appState.keepAwake) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Keep the screen awake").font(.system(size: 13, weight: .medium))
                    Text("While music is playing.").font(.system(size: 11)).foregroundStyle(paper.opacity(0.5))
                }
            }.toggleStyle(.switch)
            Divider().overlay(paper.opacity(0.1))
            Text("Show lyrics on").font(.system(size: 11)).foregroundStyle(paper.opacity(0.5))
            displayRow(id: "main", name: "Main display")
            ForEach(NSScreen.screens, id: \.noctaID) { screen in
                displayRow(id: screen.noctaID, name: screen.localizedName)
            }
            Text("Lock screen lyrics only appear while a song is playing, and may not work on every macOS version. Keep the screen awake stops the Mac from sleeping, so you can lock it with Control, Command and Q.")
                .font(.system(size: 11)).foregroundStyle(paper.opacity(0.4))
        }
    }

    private func displayRow(id: String, name: String) -> some View {
        let selected = appState.overlayDisplay == id
        return Button { appState.overlayDisplay = id } label: {
            HStack {
                Text(name).font(.system(size: 13))
                Spacer()
                if selected { Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)) }
            }.contentShape(Rectangle())
        }.buttonStyle(.plain)
    }

    private var aesthetics: some View {
        VStack(alignment: .leading, spacing: 14) {
            Toggle(isOn: $appState.matchAlbumColors) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Match the album cover").font(.system(size: 13, weight: .medium))
                    Text("Colours follow whatever is playing.").font(.system(size: 11)).foregroundStyle(paper.opacity(0.5))
                }
            }.toggleStyle(.switch)
            Divider().overlay(paper.opacity(0.1))
            ColorPicker("Highlight", selection: Binding(
                get: { Color(hex: appState.accentHex) },
                set: { appState.accentHex = hexString(from: $0) }
            ), supportsOpacity: false)
            .font(.system(size: 13)).disabled(appState.matchAlbumColors)
            .opacity(appState.matchAlbumColors ? 0.4 : 1)
            HStack {
                Spacer()
                Button("Reset colours") { appState.accentHex = "#A98BFF"; appState.matchAlbumColors = true }
                    .buttonStyle(.bordered).controlSize(.small)
            }
            Divider().overlay(paper.opacity(0.1))
            Text("Edge light").font(.system(size: 12, weight: .semibold)).foregroundStyle(paper.opacity(0.6))
            BeamControls()
        }
    }
}
