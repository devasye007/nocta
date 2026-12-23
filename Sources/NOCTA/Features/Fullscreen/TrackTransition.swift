import AppKit
import SwiftUI

/// When the song changes, the old cover melts into a swirl of colour that clears to the new cover, all behind the lyrics.
struct TrackTransitionView: View {
    let start: Date
    let old: NSImage?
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
                let w = geo.size.width, h = geo.size.height
                ZStack {
                    if let old, e < 2.4 {
                        // Blurred small and stretched back up: the same look for a fraction of the work.
                        Image(nsImage: old).resizable().scaledToFill().frame(width: w / 8, height: h / 8)
                            .blur(radius: 0.5 + 8.5 * melt)
                            .drawingGroup()
                            .scaleEffect(8 * (1.1 + 0.3 * melt))
                            .frame(width: w, height: h)
                            .opacity(1 - ss(e / 1.8))
                            .clipped()
                    }
                    ZStack {
                        Circle().fill(accent).frame(width: w * 0.55 / 8).offset(x: w * 0.22 / 8 * cos(e * 1.3), y: h * 0.18 / 8 * sin(e * 1.1))
                        Circle().fill(secondary).frame(width: w * 0.5 / 8).offset(x: -w * 0.2 / 8 * sin(e * 1.2), y: h * 0.2 / 8 * cos(e * 0.9))
                        Circle().fill(Color.white.opacity(0.5)).frame(width: w * 0.3 / 8).offset(x: w * 0.1 / 8 * sin(e * 2), y: -h * 0.15 / 8 * cos(e * 1.5))
                    }
                    .frame(width: w / 8, height: h / 8)
                    .blur(radius: 11)
                    .drawingGroup()
                    .scaleEffect(8)
                    .frame(width: w, height: h)
                    .opacity(0.8 * swirl)
                }
                .frame(width: w, height: h)
            }
        }
    }
}
