import SwiftUI

/// A stretch of the song with nobody singing.
struct Interlude: Equatable {
    enum Kind { case intro, middle, outro, wholeSong }
    let kind: Kind
    let from: Double
    let to: Double

    /// Shorter rests than this are just breaths; the lyrics stay up.
    static let shortest = 4.5

    static func at(_ position: Double, lines: [LyricLine], duration: Double) -> Interlude? {
        guard let first = lines.first else { return Interlude(kind: .wholeSong, from: 0, to: duration) }
        guard let index = lines.lastIndex(where: { $0.startTime <= position + 0.12 }) else {
            return first.startTime > 1.5 ? Interlude(kind: .intro, from: 0, to: first.startTime) : nil
        }
        let silent = (lines[index].words.last?.endTime ?? lines[index].endTime) + 0.9
        guard position > silent else { return nil }
        guard index + 1 < lines.count else { return Interlude(kind: .outro, from: silent, to: duration) }
        let next = lines[index + 1].startTime
        return next - silent > shortest - 0.9 ? Interlude(kind: .middle, from: silent, to: next) : nil
    }
}

/// What fills the screen when there is only music: ribbons of light riding the beat, the song's name set large at the start (and
/// all the way through a song without lyrics), and three dots that fill up as the next line approaches.
struct InterludeView: View {
    let interlude: Interlude
    let title: String
    let artist: String
    let message: String?
    let accent: Color
    let secondary: Color
    let clock: LyricClock

    private var showsName: Bool { interlude.kind != .middle }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            Canvas { context, size in
                let wall = timeline.date.timeIntervalSinceReferenceDate
                draw(context, size: size, wall: wall, t: wall.truncatingRemainder(dividingBy: 10_000), position: clock.position(at: wall))
            }
        }
        .allowsHitTesting(false)
        .accessibilityElement()
        .accessibilityLabel(showsName ? "\(title), \(artist)" : "Instrumental")
    }

    private func draw(_ context: GraphicsContext, size: CGSize, wall: Double, t: Double, position: Double) {
        let W = Double(size.width), H = Double(size.height)
        guard W > 20, H > 20 else { return }
        let compact = H < 200
        let pulse = clock.beat.pulse(atWall: wall)
        let left = interlude.to - position
        // Clear the frame just before the singer comes in.
        let leaving = interlude.kind == .intro || interlude.kind == .middle ? WordStage.smooth(left / 0.45) : 1
        var c = context
        c.opacity *= WordStage.smooth((position - interlude.from) / 0.8 + (interlude.kind == .wholeSong || interlude.kind == .intro ? 1 : 0)) * leaving
        guard c.opacity > 0.01 else { return }

        let middle = H * (showsName && !compact ? 0.64 : 0.5)
        ribbons(c, W: W, H: H, y: middle, t: t, pulse: pulse, wall: wall)
        if showsName { name(c, W: W, H: H, compact: compact, t: t, wall: wall) }
        if interlude.kind == .middle || interlude.kind == .intro, !compact || interlude.kind == .middle {
            dots(c, x: W / 2, y: compact ? H * 0.5 : H * (showsName ? 0.80 : 0.5), size: min(H * 0.035, 16), left: left, pulse: pulse)
        }
    }

    /// Strings of light, plucked by every beat and settling between them.
    private func ribbons(_ c: GraphicsContext, W: Double, H: Double, y: Double, t: Double, pulse: Double, wall: Double) {
        let colors = [accent, secondary, Color.white, accent, secondary]
        for band in 0..<5 {
            let b = Double(band)
            let hit = clock.beat.pulse(atWall: wall - b * 0.02)
            // Each ribbon is one part of the sound, bass to highs: its loudness opens it, and every beat plucks it.
            let loud = clock.beat.level(band, atWall: wall - b * 0.02) ?? hit
            let height = min(H * 0.34, 220) * (0.05 + 0.34 * loud + 0.42 * hit) * (1 - b * 0.10)
            var path = Path()
            let steps = 90
            for step in 0...steps {
                let u = Double(step) / Double(steps)
                let envelope = pow(sin(u * Double.pi), 1.6)
                let slow = sin(u * (5.0 + b * 1.7) + t * (0.9 + b * 0.23) + b * 1.3)
                let quick = 0.45 * sin(u * (13.0 + b * 3.1) - t * (1.7 + b * 0.31))
                let point = CGPoint(x: u * W, y: y + (slow + quick) * height * envelope)
                if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
            }
            let color = colors[band]
            let strength = (band == 2 ? 0.75 : 0.55) - b * 0.05 + 0.25 * hit
            for (width, share) in [(22.0, 0.05), (10.0, 0.10), (2.2, 1.0)] {
                c.stroke(path, with: .color(color.opacity(min(1, strength * share))), style: StrokeStyle(lineWidth: width * (0.8 + 0.5 * hit), lineCap: .round, lineJoin: .round))
            }
        }
    }

    /// The song's name, each letter lifting as the beat passes through it.
    private func name(_ c: GraphicsContext, W: Double, H: Double, compact: Bool, t: Double, wall: Double) {
        let base = 100.0
        let letters = title.unicodeScalars.allSatisfy { $0.value < 0x0250 || (0x2000...0x206F).contains($0.value) }
            ? title.uppercased().map { String($0) } : [title]
        let drawn = letters.map { c.resolve(Text($0).font(.system(size: base, weight: .black)).foregroundColor(.white)) }
        let widths = drawn.map { Double($0.measure(in: CGSize(width: 10_000, height: 10_000)).width) - 2 }
        let total = max(1, widths.reduce(0, +))
        let scale = min(W * 0.84 / total, H * (compact ? 0.30 : 0.22) / base)
        let y = H * (compact ? 0.42 : 0.38)
        var x = W / 2 - total * scale / 2
        for (index, letter) in drawn.enumerated() {
            let hit = clock.beat.pulse(atWall: wall - Double(index) * 0.028)
            var g = c
            g.translateBy(x: x + widths[index] * scale / 2, y: y - hit * base * scale * 0.09 + sin(t * 1.3 + Double(index) * 0.4) * base * scale * 0.015)
            g.scaleBy(x: scale * (1 + 0.04 * hit), y: scale * (1 + 0.08 * hit))
            var shadow = g
            shadow.opacity *= 0.45
            shadow.translateBy(x: 0, y: 5)
            var dark = letter
            dark.shading = .color(.black)
            shadow.draw(dark, at: .zero, anchor: .center)
            g.draw(letter, at: .zero, anchor: .center)
            x += widths[index] * scale
        }
        let small = min(26, H * (compact ? 0.11 : 0.032))
        c.draw(Text(artist).font(.system(size: small, weight: .semibold)).foregroundColor(Color.white.opacity(0.75)),
               at: CGPoint(x: W / 2, y: y + base * scale * 0.5 + small * 1.1), anchor: .center)
        if let message, !compact {
            c.draw(Text(message).font(.system(size: 14, weight: .medium)).foregroundColor(Color.white.opacity(0.5)), at: CGPoint(x: W / 2, y: H * 0.80), anchor: .center)
        }
    }

    /// Three dots that fill one after another; the last fills as the next line begins.
    private func dots(_ c: GraphicsContext, x: Double, y: Double, size: Double, left: Double, pulse: Double) {
        let length = max(1, interlude.to - interlude.from)
        let done = min(1, max(0, 1 - left / length)) * 3
        let swell = left < 1 ? 1 + 0.35 * WordStage.smooth(1 - left) : 1
        for index in 0..<3 {
            let full = min(1, max(0, done - Double(index)))
            let r = size * (0.62 + 0.38 * full + 0.10 * pulse) * swell
            let at = CGPoint(x: x + (Double(index) - 1) * size * 3.2, y: y)
            c.fill(Path(ellipseIn: CGRect(x: at.x - r * 2, y: at.y - r * 2, width: r * 4, height: r * 4)), with: .color(accent.opacity(0.14 * full)))
            c.fill(Path(ellipseIn: CGRect(x: at.x - r, y: at.y - r, width: r * 2, height: r * 2)), with: .color(Color.white.opacity(0.28 + 0.72 * full)))
        }
    }
}

/// Fills in for the lyrics wherever they are shown, reading the current song itself.
struct InterludeLayer: View {
    @EnvironmentObject private var appState: AppState
    let interlude: Interlude

    var body: some View {
        InterludeView(interlude: interlude, title: appState.currentTrack.title, artist: appState.currentTrack.artist, message: appState.statusMessage,
                      accent: appState.accent, secondary: appState.secondaryAccent,
                      clock: LyricClock(beat: appState.beat, lead: appState.lyricShift))
    }
}
