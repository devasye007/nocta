import SwiftUI

struct LyricsOverlayView: View {
    @EnvironmentObject private var overlay: OverlayController

    private let violet = Color(red: 0.68, green: 0.55, blue: 1.0)

    var body: some View {
        Group {
            if overlay.mode == .minimal {
                minimalView
            } else {
                controlView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .preferredColorScheme(.dark)
    }

    private var lyricWords: some View {
        HStack(spacing: 9) {
            ForEach(Array(overlay.demoWords.enumerated()), id: \.offset) { index, word in
                Text(word)
                    .font(
                        .system(
                            size: overlay.mode == .minimal ? 32 : 29,
                            weight: index == overlay.currentWordIndex ? .bold : .medium,
                            design: .rounded
                        )
                    )
                    .foregroundStyle(
                        index == overlay.currentWordIndex
                            ? .white
                            : .white.opacity(0.42)
                    )
                    .shadow(
                        color: index == overlay.currentWordIndex
                            ? violet.opacity(0.5)
                            : .clear,
                        radius: 12
                    )
                    .animation(.easeInOut(duration: 0.25), value: overlay.currentWordIndex)
            }
        }
    }

    private var minimalView: some View {
        VStack(spacing: 8) {
            lyricWords

            Text("\(overlay.demoArtist.uppercased())  ·  \(overlay.demoTrack.uppercased())")
                .font(.system(size: 9, weight: .semibold))
                .tracking(2.5)
                .foregroundStyle(.white.opacity(0.4))
        }
        .padding(.horizontal, 30)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.clear)
    }

    private var controlView: some View {
        VStack(spacing: 18) {
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "waveform")
                        .foregroundStyle(violet)

                    Text("NOCTA")
                        .font(.system(size: 10, weight: .bold))
                        .tracking(2.5)
                        .foregroundStyle(.white.opacity(0.8))

                    Text("LIVE LYRICS")
                        .font(.system(size: 8, weight: .bold))
                        .tracking(1.5)
                        .foregroundStyle(violet)
                }

                Spacer()

                Button {
                    overlay.showMinimal()
                } label: {
                    Label("Minimal", systemImage: "rectangle.compress.vertical")
                        .font(.system(size: 10, weight: .medium))
                }
                .buttonStyle(.plain)
                .foregroundStyle(.white.opacity(0.7))

                Button {
                    overlay.hide()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white.opacity(0.6))
                        .padding(7)
                        .background(.white.opacity(0.08), in: Circle())
                }
                .buttonStyle(.plain)
            }

            lyricWords
                .frame(maxWidth: .infinity)

            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(overlay.demoTrack)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white)

                    Text(overlay.demoArtist)
                        .font(.system(size: 9))
                        .foregroundStyle(.white.opacity(0.45))
                }

                Spacer()

                Text("DEMO PREVIEW")
                    .font(.system(size: 8, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(violet)
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 19)
        .background {
            RoundedRectangle(cornerRadius: 22)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .overlay {
                    RoundedRectangle(cornerRadius: 22)
                        .fill(Color(red: 0.08, green: 0.07, blue: 0.12).opacity(0.72))
                }
                .overlay {
                    RoundedRectangle(cornerRadius: 22)
                        .stroke(.white.opacity(0.12), lineWidth: 1)
                }
        }
        .padding(5)
    }
}
