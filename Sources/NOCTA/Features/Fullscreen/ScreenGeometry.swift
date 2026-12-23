import AppKit
import SwiftUI

/// Screen size plus the camera notch (if any), used to trace the beam along the real screen edge.
struct ScreenGeometry {
    let size: CGSize
    let notchWidth: CGFloat
    let notchHeight: CGFloat
    let cornerRadius: CGFloat

    init(screen: NSScreen) {
        size = screen.frame.size
        cornerRadius = 12
        let inset = screen.safeAreaInsets.top
        if inset > 0, let left = screen.auxiliaryTopLeftArea, let right = screen.auxiliaryTopRightArea {
            notchHeight = inset
            notchWidth = max(0, screen.frame.width - left.width - right.width)
        } else {
            notchHeight = 0
            notchWidth = 0
        }
    }

    /// A closed loop just inside the screen edge, dipping around the notch. Starts at the top-left.
    func edgePath(inset i: CGFloat = 2) -> Path {
        let w = size.width, h = size.height, r = cornerRadius
        var p = Path()
        p.move(to: CGPoint(x: i + r, y: i))

        if notchWidth > 0 {
            let gap: CGFloat = 2
            let left = w / 2 - notchWidth / 2 - gap
            let right = w / 2 + notchWidth / 2 + gap
            let bottom = notchHeight + gap
            let rad = min(10, notchHeight / 2)
            p.addLine(to: CGPoint(x: left, y: i))
            p.addLine(to: CGPoint(x: left, y: bottom - rad))
            p.addQuadCurve(to: CGPoint(x: left + rad, y: bottom), control: CGPoint(x: left, y: bottom))
            p.addLine(to: CGPoint(x: right - rad, y: bottom))
            p.addQuadCurve(to: CGPoint(x: right, y: bottom - rad), control: CGPoint(x: right, y: bottom))
            p.addLine(to: CGPoint(x: right, y: i))
        }

        p.addLine(to: CGPoint(x: w - i - r, y: i))
        p.addQuadCurve(to: CGPoint(x: w - i, y: i + r), control: CGPoint(x: w - i, y: i))
        p.addLine(to: CGPoint(x: w - i, y: h - i - r))
        p.addQuadCurve(to: CGPoint(x: w - i - r, y: h - i), control: CGPoint(x: w - i, y: h - i))
        p.addLine(to: CGPoint(x: i + r, y: h - i))
        p.addQuadCurve(to: CGPoint(x: i, y: h - i - r), control: CGPoint(x: i, y: h - i))
        p.addLine(to: CGPoint(x: i, y: i + r))
        p.addQuadCurve(to: CGPoint(x: i + r, y: i), control: CGPoint(x: i, y: i))
        p.closeSubpath()
        return p
    }
}

enum BeamMode: String, CaseIterable, Identifiable {
    case travel = "Travel", steady = "Steady", dance = "Dance"
    var id: String { rawValue }
    var detail: String {
        switch self {
        case .travel: "Two beams run round the whole screen edge"
        case .steady: "The whole edge stays lit and breathes with the lyrics"
        case .dance: "The edge breaks into pieces that dance on every word"
        }
    }
}

/// The light around the screen edge: travelling beams, a steady glow, or a dancing edge.
struct EdgeBeamView: View {
    let geometry: ScreenGeometry
    let primary: Color
    let secondary: Color
    var intensity: Double = 0.9
    var width: Double = 4
    var glow: Double = 14
    var mode: BeamMode = .travel
    /// The beam follows this beat clock frame by frame; nil means no pulsing.
    var beat: BeatEngine? = nil
    /// How intense the lyric is right now (0...1); strong lines make the beam hit harder.
    var energy: Double = 0.5

    private let period: Double = 7

    /// Strokes pieces with a blurred glow underneath and a bright core on top.
    private func paint(_ context: inout GraphicsContext, _ items: [(Path, Color, Double, Double)], pulse: Double) {
        if glow > 0.5 {
            context.drawLayer { layer in
                layer.addFilter(.blur(radius: glow * (1 + 0.4 * pulse)))
                for (piece, color, alpha, lw) in items {
                    layer.stroke(piece, with: .color(color.opacity(min(1, alpha))), style: StrokeStyle(lineWidth: lw * 2.6, lineCap: .round))
                }
            }
        }
        for (piece, color, alpha, lw) in items {
            context.stroke(piece, with: .color(color.opacity(min(1, alpha * 0.9))), style: StrokeStyle(lineWidth: lw, lineCap: .round))
            context.stroke(piece, with: .color(Color.white.opacity(min(1, alpha))), style: StrokeStyle(lineWidth: max(1, lw * 0.4), lineCap: .round))
        }
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            // Read the beat here, then draw on a background thread so the light never holds up the lyrics.
            let t = timeline.date.timeIntervalSinceReferenceDate
            let strength = 0.6 + 0.8 * energy
            let pulse = min(1.1, (beat?.pulse(atWall: t) ?? 0) * strength)
            let ripple: [Double] = mode == .dance ? (0..<44).map { min(1.1, (beat?.pulse(atWall: t - Double($0) * 0.012) ?? 0) * strength) } : []
            let beats = beat?.beatPosition(atWall: t)
            let tempo = beat?.bpm ?? 0
            Canvas(rendersAsynchronously: true) { context, _ in
                guard intensity > 0.01 else { return }
                let path = geometry.edgePath()
                let boost = 1 + 0.7 * pulse
                let lineWidth = width * (1 + 0.45 * pulse)

                switch mode {
                case .travel:
                    // With a beat grid the beam crosses the screen in whole beats, so it passes a corner on the beat.
                    var head = (t / period).truncatingRemainder(dividingBy: 1)
                    if let beats {
                        let lap = beats / (tempo < 90 ? 8 : 16)
                        head = lap - floor(lap)
                    }
                    context.stroke(path, with: .color(primary.opacity(min(1, 0.14 * intensity))), lineWidth: 1.5)
                    let beams: [(Double, Color, Double)] = [(head, primary, 1.0), (head + 0.5, secondary, 0.65)]
                    for (position, color, strength) in beams {
                        let level = strength * intensity * boost
                        let items = slices(of: path, head: position, length: 0.18).map { ($0.0, color, $0.1 * level, lineWidth) }
                        paint(&context, items, pulse: pulse)
                    }
                case .steady:
                    let breathe = 0.78 + 0.22 * sin(t * 1.1)
                    let level = intensity * (0.9 + 0.1 * breathe) * (0.4 + 0.8 * pulse)
                    paint(&context, [(path, primary, level, lineWidth)], pulse: pulse)
                    context.stroke(path, with: .color(secondary.opacity(min(1, level * 0.35))), style: StrokeStyle(lineWidth: lineWidth * 0.5, dash: [18, 26], dashPhase: CGFloat(t * 30)))
                case .dance:
                    let n = ripple.count
                    var items: [(Path, Color, Double, Double)] = []
                    for i in 0..<n {
                        let wave = 0.5 + 0.5 * sin(t * 3.2 + Double(i) * 0.8 + Double((i * 7) % 5))
                        // Each beat ripples round the edge: every piece shows the beat from a moment earlier than the last.
                        let local = ripple[i]
                        let level = (0.14 + 0.86 * (0.2 * wave + 0.8 * local)) * intensity
                        let piece = path.trimmedPath(from: Double(i) / Double(n), to: Double(i + 1) / Double(n) - 0.002)
                        items.append((piece, i % 2 == 0 ? primary : secondary, level, width * (0.6 + 0.9 * level)))
                    }
                    paint(&context, items, pulse: pulse)
                }
            }
        }
        .allowsHitTesting(false)
    }

    /// Cuts the beam into short pieces that fade out toward the tail, handling the wrap past the loop's start.
    private func slices(of path: Path, head: Double, length: Double) -> [(Path, Double)] {
        let count = 14
        var result: [(Path, Double)] = []
        for k in 0..<count {
            let fade = 1 - Double(k) / Double(count)
            let end = head - length * Double(k) / Double(count)
            let begin = head - length * Double(k + 1) / Double(count)
            let start = begin - floor(begin)
            let stop = start + (end - begin)
            let alpha = fade * fade
            if stop <= 1 {
                result.append((path.trimmedPath(from: start, to: stop), alpha))
            } else {
                result.append((path.trimmedPath(from: start, to: 1), alpha))
                result.append((path.trimmedPath(from: 0, to: stop - 1), alpha))
            }
        }
        return result
    }
}
