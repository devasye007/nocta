import AppKit
import SwiftUI

/// When the song changes: the old cover melts into a swirl of colour, then the new album art and title float in.
struct TrackTransitionView: View {
    let start: Date
    let old: NSImage?
    let track: DemoTrack
    let accent: Color
    let secondary: Color

    private func ss(_ x: Double) -> Double {
        let c = min(1, max(0, x))
        return c * c * (3 - 2 * c)
    }

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let e = timeline.date.timeIntervalSince(start)
                let melt = ss(e / 2.0)
                let swirl = sin(min(1, e / 2.6) * .pi)
                let card = ss((e - 0.7) / 0.6) * (1 - ss((e - 3.0) / 0.7))
                let w = geo.size.width, h = geo.size.height
                ZStack {
                    if let old, e < 2.4 {
                        Image(nsImage: old).resizable().scaledToFill().frame(width: w, height: h)
                            .scaleEffect(1.1 + 0.3 * melt)
                            .blur(radius: 4 + 70 * melt)
                            .opacity(1 - ss(e / 1.8))
                            .clipped()
                    }
                    ZStack {
                        Circle().fill(accent).frame(width: w * 0.55).offset(x: w * 0.22 * cos(e * 1.3), y: h * 0.18 * sin(e * 1.1))
                        Circle().fill(secondary).frame(width: w * 0.5).offset(x: -w * 0.2 * sin(e * 1.2), y: h * 0.2 * cos(e * 0.9))
                        Circle().fill(Color.white.opacity(0.5)).frame(width: w * 0.3).offset(x: w * 0.1 * sin(e * 2), y: -h * 0.15 * cos(e * 1.5))
                    }
                    .blur(radius: 90).opacity(0.8 * swirl)

                    Color.black.opacity(0.4 * card)

                    VStack(spacing: 16) {
                        CoverArt(track: track, size: min(h * 0.38, 300))
                            .scaleEffect(0.9 + 0.1 * ss((e - 0.7) / 0.8))
                        Text(track.title).font(.system(size: 30, weight: .semibold, design: .serif)).lineLimit(1)
                        Text(track.artist).font(.system(size: 17)).foregroundStyle(Color.white.opacity(0.7)).lineLimit(1)
                    }
                    .padding(.horizontal, 60)
                    .shadow(color: .black.opacity(0.5), radius: 20)
                    .opacity(card)
                }
                .frame(width: w, height: h)
            }
        }
    }
}
