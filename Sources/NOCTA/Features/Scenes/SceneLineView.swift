import SwiftUI

enum SceneKind { case branches, web, constellation }

/// A line drawn as a picture: a branch with a node per word, a spider's web, or a constellation.
struct SceneLineView: View {
    let kind: SceneKind
    let words: [LyricWord]
    let position: TimeInterval
    let fontSize: CGFloat
    let accent: Color
    var performance: LinePerformance? = nil

    private func rnd(_ i: Int, _ salt: Int) -> Double {
        let x = sin(Double(i) * 12.9898 + Double(salt) * 78.233) * 43758.5453
        return x - floor(x)
    }

    var body: some View {
        if let performance {
            let acts = WordAct.acts(for: words, mood: performance.mood)
            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                let now = timeline.date.timeIntervalSinceReferenceDate
                picture(position: performance.clock.position(at: now), now: now, pulse: performance.clock.beat.pulse(atWall: now),
                        acts: performance.animated ? acts : [])
            }
        } else {
            picture(position: position, now: 0, pulse: 0, acts: [])
        }
    }

    /// Draws a word performing its act (or moving with the feeling of the line, when it names no action).
    private func perform(_ context: GraphicsContext, _ label: GraphicsContext.ResolvedText, at point: CGPoint, index: Int, act: WordAct?,
                         age: Double, isActive: Bool, textSize: Double, now: Double, pulse: Double) {
        guard let performance, performance.animated, age >= 0 else {
            context.draw(label, at: point, anchor: .center)
            return
        }
        let t = now.truncatingRemainder(dividingBy: 10_000)
        let area = label.measure(in: CGSize(width: 10_000, height: 10_000))
        var c = context
        guard let act else {
            let m = MoodExpression(mood: performance.mood, keyEmotion: nil, index: index, isActive: isActive, progress: min(1, age / 0.4),
                                   size: CGFloat(textSize), t: t, pulse: pulse, animated: true).motion
            c.translateBy(x: point.x + CGFloat(m.x), y: point.y + CGFloat(m.y))
            c.rotate(by: .degrees(m.rotate))
            c.scaleBy(x: CGFloat(m.scale), y: CGFloat(m.scale))
            c.draw(label, at: .zero, anchor: .center)
            return
        }
        let p = WordStage.pose(act, age: age, t: t, u: textSize, pulse: pulse)
        c.translateBy(x: point.x + CGFloat(p.x), y: point.y + CGFloat(p.y))
        c.rotate(by: .degrees(p.rotation))
        c.scaleBy(x: CGFloat(p.sx), y: CGFloat(p.sy))
        c.opacity *= min(1, max(0, p.alpha))
        if act == .shatter && age >= 0.16 {
            let box = CGRect(x: -area.width / 2, y: -area.height / 2, width: area.width, height: area.height)
            for i in 0..<WordStage.shardCount {
                let s = WordStage.shardPose(i, age: age, u: textSize)
                var piece = c
                piece.translateBy(x: CGFloat(s.x), y: CGFloat(s.y))
                piece.rotate(by: .degrees(s.rotation))
                piece.opacity *= s.alpha
                piece.clip(to: WordStage.shard(i, in: box))
                piece.draw(label, at: .zero, anchor: .center)
            }
        } else {
            c.draw(label, at: .zero, anchor: .center)
        }
        WordStage.particles(c, act, width: Double(area.width), unit: textSize, age: age)
    }

    private func picture(position: Double, now: Double, pulse: Double, acts: [WordAct?]) -> some View {
        Canvas { context, size in
            let n = words.count
            guard n > 0 else { return }
            let w = Double(size.width), h = Double(size.height)
            let active = words.lastIndex(where: { $0.startTime <= position }) ?? -1
            let span = max(0.05, words[max(0, active)].endTime - words[max(0, active)].startTime)
            let progress = active >= 0 ? min(1, max(0, (position - words[active].startTime) / span)) : 0
            let chars = Double(words.reduce(0) { $0 + $1.text.count })
            let textSize = min(Double(fontSize) * 0.5, max(9, (w - 60) / max(1, chars * 0.62 + Double(n))))
            let points = layout(n: n, w: w, h: h)

            // The path: lit up to the active word, drawing itself towards the next.
            var drawn = Path()
            if n > 1 {
                switch kind {
                case .web:
                    for i in 0..<n {
                        var spoke = Path(); spoke.move(to: CGPoint(x: w / 2, y: h / 2)); spoke.addLine(to: points[i])
                        context.stroke(spoke, with: .color(Color.white.opacity(0.1)), lineWidth: 1)
                    }
                    for i in 0..<n { // rings
                        var ring = Path()
                        ring.move(to: points[i]); ring.addLine(to: points[(i + 1) % n])
                        context.stroke(ring, with: .color(Color.white.opacity(0.12)), lineWidth: 1)
                    }
                default:
                    var base = Path(); base.move(to: points[0])
                    for p in points.dropFirst() { base.addLine(to: p) }
                    context.stroke(base, with: .color(Color.white.opacity(0.14)), lineWidth: 1.5)
                }
                if active >= 0 {
                    drawn.move(to: points[0])
                    for i in 1...max(1, min(active, n - 1)) where active >= 1 { drawn.addLine(to: points[i]) }
                    if active < n - 1 {
                        let a = points[active], b = points[active + 1]
                        drawn.addLine(to: CGPoint(x: a.x + (b.x - a.x) * progress, y: a.y + (b.y - a.y) * progress))
                    }
                    context.drawLayer { layer in
                        layer.addFilter(.blur(radius: 5))
                        layer.stroke(drawn, with: .color(accent.opacity(0.7)), lineWidth: 4)
                    }
                    context.stroke(drawn, with: .color(accent), lineWidth: 2)
                }
            }

            for i in 0..<n {
                let lit = i <= active
                let p = points[i]
                let r = lit ? 5.5 : 3.5
                if lit {
                    context.fill(Path(ellipseIn: CGRect(x: p.x - 12, y: p.y - 12, width: 24, height: 24)), with: .color(accent.opacity(i == active ? 0.5 : 0.22)))
                }
                context.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)), with: .color(lit ? Color.white : Color.white.opacity(0.35)))
                let act: WordAct? = acts.indices.contains(i) ? acts[i] : nil
                let ink: Color = lit ? WordStage.tint(act) : Color.white.opacity(0.4)
                let label = context.resolve(Text(words[i].text).font(.system(size: textSize, weight: i == active ? .bold : .medium)).foregroundColor(ink))
                let above = kind != .web && i % 2 == 1
                let dy = kind == .web ? (p.y < h / 2 ? -textSize * 1.1 : textSize * 1.1) : (above ? -textSize * 1.3 : textSize * 1.3)
                perform(context, label, at: CGPoint(x: p.x, y: p.y + dy), index: i, act: act,
                        age: position - words[i].startTime, isActive: i == active, textSize: textSize, now: now, pulse: pulse)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: kind == .web ? fontSize * 3.6 : fontSize * 2.6)
    }

    private func layout(n: Int, w: Double, h: Double) -> [CGPoint] {
        let pad = 40.0
        switch kind {
        case .branches:
            return (0..<n).map { i in
                let x = n == 1 ? w / 2 : pad + (w - 2 * pad) * Double(i) / Double(n - 1)
                return CGPoint(x: x, y: h / 2 + sin(Double(i) * 0.9) * h * 0.18)
            }
        case .constellation:
            return (0..<n).map { i in
                let x = n == 1 ? w / 2 : pad + (w - 2 * pad) * Double(i) / Double(n - 1)
                return CGPoint(x: x, y: h * (0.28 + 0.44 * rnd(i, 3)))
            }
        case .web:
            return (0..<n).map { i in
                let angle = Double(i) / Double(n) * 2 * Double.pi - Double.pi / 2
                return CGPoint(x: w / 2 + cos(angle) * (w / 2 - pad - 30), y: h / 2 + sin(angle) * (h / 2 - 26))
            }
        }
    }
}
