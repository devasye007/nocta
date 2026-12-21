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

/// Two glowing beams that circle the screen edge forever, passing under the notch.
struct EdgeBeamView: View {
    let geometry: ScreenGeometry
    let accent: Color
    let secondary: Color

    private let period: Double = 7

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { context, _ in
                let path = geometry.edgePath()
                let t = timeline.date.timeIntervalSinceReferenceDate
                let head = (t / period).truncatingRemainder(dividingBy: 1)

                context.stroke(path, with: .color(accent.opacity(0.12)), lineWidth: 1.5)

                let beams: [(Double, Color, Double)] = [(head, accent, 1.0), (head + 0.5, secondary, 0.65)]
                for (position, color, strength) in beams {
                    let pieces = slices(of: path, head: position, length: 0.18)
                    context.drawLayer { layer in
                        layer.addFilter(.blur(radius: 9))
                        for (piece, alpha) in pieces {
                            layer.stroke(piece, with: .color(color.opacity(alpha * strength)), style: StrokeStyle(lineWidth: 10, lineCap: .round))
                        }
                    }
                    for (piece, alpha) in pieces {
                        context.stroke(piece, with: .color(color.opacity(alpha * strength * 0.8)), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        context.stroke(piece, with: .color(Color.white.opacity(alpha * strength)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    }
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
