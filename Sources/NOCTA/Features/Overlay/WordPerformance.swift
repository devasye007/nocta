import AppKit
import SwiftUI

/// Song time on any frame, smoother than the 20-times-a-second player position.
struct LyricClock {
    let beat: BeatEngine
    let lead: Double
    /// Set by the built-in preview, which runs on its own clock.
    var fixed: Double? = nil

    func position(at wall: Double) -> Double { fixed ?? (beat.songTime(atWall: wall) - beat.shift + lead) }
}

/// Everything a style needs to let its words act.
struct LinePerformance {
    let mood: LineMood
    let clock: LyricClock
    let animated: Bool
}

/// How a word sits at one moment of its act.
struct WordPose {
    var x = 0.0, y = 0.0, sx = 1.0, sy = 1.0, rotation = 0.0, alpha = 1.0, blur = 0.0
}

/// The acts themselves, shared by every lyric style.
enum WordStage {
    static func smooth(_ x: Double) -> Double { let c = min(1, max(0, x)); return c * c * (3 - 2 * c) }
    static func out(_ x: Double) -> Double { let c = 1 - min(1, max(0, x)); return 1 - c * c * c }
    static func random(_ a: Int, _ b: Int) -> Double {
        let v = sin(Double(a) * 12.9898 + Double(b) * 78.233 + 4.1) * 43758.5453
        return v - floor(v)
    }

    /// `age` is seconds since the word was sung, `u` the letter size, `t` a running clock.
    static func pose(_ act: WordAct, age: Double, t: Double, u: Double, pulse: Double) -> WordPose {
        var p = WordPose()
        guard age >= 0 else { return p }
        switch act {
        case .fall:
            let k = smooth((age - 0.1) / 0.7)
            let settle = exp(-max(0, age - 0.8) * 4) * sin(max(0, age - 0.8) * 18)
            p.y = u * (0.42 * k + 0.05 * settle)
            p.rotation = 13 * k + 5 * settle
        case .rise:
            let k = smooth(age / 0.9)
            p.y = -u * 0.38 * k + sin(t * 2) * u * 0.02
            p.rotation = -4 * k
        case .down, .up:
            // Tips onto the slope, then slides (or climbs) along it.
            let side: Double = act == .down ? 1 : -1
            let k = smooth(age / 0.5)
            let along = smooth((age - 0.4) / 2.2) * u * 0.32
            p.rotation = side * 16 * k
            p.x = along
            p.y = side * (along * 0.29 + u * 0.06 * k)
        case .burn:
            p.y = sin(t * 17) * u * 0.014
            p.sy = 1 + 0.04 * sin(t * 21)
            p.alpha = 0.86 + 0.14 * sin(t * 26)
        case .drip:
            let k = smooth((age - 0.2) / 1.8)
            p.y = u * 0.12 * k
            p.sy = 1 + 0.12 * k
        case .melt:
            let k = smooth(age / 2)
            p.sy = 1 + 0.32 * k
            p.sx = 1 - 0.06 * k
            p.y = u * 0.17 * k
        case .shatter:
            if age < 0.16 { p.x = sin(t * 95) * u * 0.035 }
        case .hit:
            let blow = 1 - min(1, age / 0.12)
            let recoil = exp(-age * 5)
            p.sx = 1 + 0.8 * blow * blow
            p.sy = p.sx
            p.x = sin(age * 42) * u * 0.12 * recoil
            p.rotation = sin(age * 36) * 9 * recoil
        case .rush:
            p.x = -(1 - out(age / 0.45)) * u * 3.2
        case .shiver:
            p.x = sin(t * 74) * u * 0.022
            p.rotation = sin(t * 61) * 1.4
        case .rage:
            let force = 0.6 + 0.8 * pulse
            p.x = sin(t * 57) * u * 0.03 * force
            p.y = cos(t * 49) * u * 0.025 * force
            p.rotation = sin(t * 43) * 3 * force
            p.sx = 1.06 + 0.06 * pulse
            p.sy = p.sx
        case .beat:
            // Two quick thumps, like a heartbeat.
            let phase = age.truncatingRemainder(dividingBy: 0.95)
            let first = (phase - 0.10) / 0.06
            let second = (phase - 0.32) / 0.07
            p.sx = 1 + 0.15 * exp(-first * first) + 0.09 * exp(-second * second)
            p.sy = p.sx
        case .squeeze:
            let k = out(age / 0.35)
            p.sx = 1 - 0.13 * k + 0.02 * sin(t * 3)
            p.sy = 1 + 0.06 * k
        case .shrink:
            p.sx = 1 - 0.42 * smooth(age / 1.1)
            p.sy = p.sx
            p.alpha = 1 - 0.2 * smooth(age / 1.1)
        case .grow:
            p.sx = 0.75 + 0.43 * out(age / 0.5) + 0.05 * pulse
            p.sy = p.sx
        case .stretch:
            p.sx = 0.55 + 0.6 * out(age / 0.9)
        case .glow:
            p.sx = 1.03 + 0.03 * sin(t * 3)
            p.sy = p.sx
        case .dim:
            // The lights flicker, then go down.
            if age < 0.55 { p.alpha = sin(age * 48) > 0 ? 1 : 0.3 } else { p.alpha = 1 - 0.45 * smooth((age - 0.55) / 0.5) }
        case .sway:
            p.rotation = sin(t * 4.2) * 7
            p.x = sin(t * 4.2) * u * 0.05
        case .bounce:
            let arc = abs(sin(age * 5.6))
            let life = max(0.25, exp(-age * 0.6))
            let squash = 1 - min(1, arc * 3)
            p.y = -arc * u * 0.34 * life
            p.sy = 1 - 0.16 * squash * life
            p.sx = 1 + 0.1 * squash * life
        case .float:
            let k = smooth(age / 1.6)
            p.y = -u * 0.17 * k + sin(t * 1.7) * u * 0.06
            p.x = sin(t * 1.1) * u * 0.05
            p.rotation = sin(t * 1.3) * 3
        case .freeze:
            break   // everything else moves; this word stands still
        case .spin:
            p.rotation = -(1 - out(age / 0.9)) * 360
        case .approach:
            p.sx = 0.15 + 0.85 * out(age / 0.7)
            p.sy = p.sx
            p.alpha = out(age / 0.35)
        case .vanish:
            let k = smooth((age - 0.35) / 1.3)
            p.alpha = 1 - 0.8 * k
            p.blur = u * 0.07 * k
            p.y = -u * 0.14 * k
            p.x = u * 0.1 * k
        }
        return p
    }

    static func tint(_ act: WordAct?) -> Color {
        switch act {
        case .burn: return Color(hex: "#FFB169")
        case .shiver: return Color(hex: "#CFEFFF")
        case .rage: return Color(hex: "#FF9A8F")
        default: return Color.white
        }
    }

    // MARK: Breaking

    static let shardCount = 8

    /// One jagged piece of a word (four across, two down). The outer edges reach past the word so its glow isn't cut.
    static func shard(_ i: Int, in rect: CGRect) -> Path {
        let column = i % 4, row = i / 4
        func corner(_ c: Int, _ r: Int) -> CGPoint {
            var fx = Double(c) / 4 + (random(c, r + 20) - 0.5) * 0.16
            var fy = 0.5 + (random(c, 31) - 0.5) * 0.36
            if c == 0 { fx = -0.4 }
            if c == 4 { fx = 1.4 }
            if r == 0 { fy = -0.4 }
            if r == 2 { fy = 1.4 }
            return CGPoint(x: Double(rect.minX) + fx * Double(rect.width), y: Double(rect.minY) + fy * Double(rect.height))
        }
        var path = Path()
        path.move(to: corner(column, row))
        path.addLine(to: corner(column + 1, row))
        path.addLine(to: corner(column + 1, row + 1))
        path.addLine(to: corner(column, row + 1))
        path.closeSubpath()
        return path
    }

    /// Where a piece has got to: it cracks loose, then the lower pieces drop away while the rest hang broken.
    static func shardPose(_ i: Int, age: Double, u: Double) -> WordPose {
        var p = WordPose()
        let column = Double(i % 4) - 1.5
        let lower = i >= 4
        let crack = out((age - 0.16) / 0.3)
        let since = max(0, age - 0.4 - 0.25 * random(i, 5))
        p.x = column * u * 0.11 * crack + (random(i, 6) - 0.5) * u * 0.1 * crack
        p.y = (lower ? 0.07 : -0.07) * u * crack
        p.rotation = (random(i, 7) - 0.5) * 26 * crack
        if lower && i % 2 == 0 {
            p.y += min(u * 1.6, u * 1.9 * since * since)
            p.rotation += (random(i, 8) - 0.5) * 220 * min(1, since)
            p.alpha = 1 - smooth((since - 0.35) / 0.6)
        } else {
            p.y += u * 0.1 * smooth(since) * random(i, 9)
        }
        return p
    }

    // MARK: Sparks, drops and glints

    /// Drawn around the middle of the word.
    static func particles(_ context: GraphicsContext, _ act: WordAct, width: Double, unit: Double, age: Double) {
        guard act == .burn || act == .drip || act == .glow, age >= 0 else { return }
        let fadeIn = smooth(age / 0.4)
        for i in 0..<14 {
            let speed = 0.6 + 0.7 * random(i, 1)
            let clock = age * speed + random(i, 2)
            let life = clock - floor(clock)
            let x = (random(i, Int(floor(clock)) + 3) - 0.5) * width
            var c = context
            switch act {
            case .burn:
                let y = -unit * (0.05 + 0.75 * life)
                let r = unit * 0.03 * (1 - life) + 0.5
                let drift = x + sin(clock * 9) * unit * 0.05
                c.opacity *= (1 - life) * fadeIn
                c.fill(Path(ellipseIn: CGRect(x: drift - r, y: y - r, width: r * 2, height: r * 2)),
                       with: .color(i % 3 == 0 ? Color(hex: "#FFE08A") : Color(hex: "#FF7A2F")))
            case .drip:
                guard i < 8 else { continue }
                let y = unit * (0.25 + 0.8 * life * life)
                let w = unit * 0.045
                c.opacity *= (1 - life) * 0.9 * fadeIn
                c.fill(Path(ellipseIn: CGRect(x: x - w / 2, y: y, width: w, height: w * (1.3 + 1.6 * life))), with: .color(Color(hex: "#9CC8FF")))
            default:
                let y = (random(i, Int(floor(clock)) + 9) - 0.5) * unit * 0.95
                let r = unit * 0.09 * sin(life * Double.pi)
                var star = Path()
                star.move(to: CGPoint(x: x, y: y - r))
                star.addQuadCurve(to: CGPoint(x: x + r, y: y), control: CGPoint(x: x, y: y))
                star.addQuadCurve(to: CGPoint(x: x, y: y + r), control: CGPoint(x: x, y: y))
                star.addQuadCurve(to: CGPoint(x: x - r, y: y), control: CGPoint(x: x, y: y))
                star.addQuadCurve(to: CGPoint(x: x, y: y - r), control: CGPoint(x: x, y: y))
                c.opacity *= fadeIn
                c.fill(star, with: .color(Color(hex: "#FFF3C4")))
            }
        }
    }
}

private struct Shard: Shape {
    let index: Int
    func path(in rect: CGRect) -> Path { WordStage.shard(index, in: rect) }
}

/// Makes any word view perform its act, whatever style drew it.
struct WordActing: ViewModifier {
    let act: WordAct?
    let age: Double
    let t: Double
    let size: CGFloat
    let pulse: Double

    @ViewBuilder
    func body(content: Content) -> some View {
        if let act {
            let p = WordStage.pose(act, age: age, t: t, u: Double(size), pulse: pulse)
            let broken = act == .shatter && age >= 0.16
            ZStack {
                content.opacity(broken ? 0 : 1)
                if broken {
                    ForEach(0..<WordStage.shardCount, id: \.self) { i in
                        let s = WordStage.shardPose(i, age: age, u: Double(size))
                        content
                            .clipShape(Shard(index: i))
                            .rotationEffect(.degrees(s.rotation))
                            .offset(x: CGFloat(s.x), y: CGFloat(s.y))
                            .opacity(s.alpha)
                    }
                }
            }
            .colorMultiply(age >= 0 ? WordStage.tint(act) : Color.white)
            .background {
                if act == .rush && age >= 0 && age < 0.7 {
                    ZStack {
                        content.opacity(0.28).offset(x: -size * 0.35)
                        content.opacity(0.14).offset(x: -size * 0.7)
                    }
                    .opacity(1 - age / 0.7)
                }
            }
            .shadow(color: Color(hex: "#FFF3C4").opacity(act == .glow && age >= 0 ? 0.8 : 0), radius: size * 0.3)
            .blur(radius: CGFloat(p.blur))
            .opacity(p.alpha)
            .scaleEffect(x: CGFloat(p.sx), y: CGFloat(p.sy))
            .rotationEffect(.degrees(p.rotation))
            .offset(x: CGFloat(p.x), y: CGFloat(p.y))
            .overlay {
                if age >= 0, act == .burn || act == .drip || act == .glow {
                    Canvas { context, area in
                        var c = context
                        c.translateBy(x: area.width / 2, y: area.height / 2)
                        WordStage.particles(c, act, width: Double(area.width - size * 2), unit: Double(size), age: age)
                    }
                    .padding(-size)
                    .allowsHitTesting(false)
                }
            }
        } else {
            content
        }
    }
}

/// A line of ordinary text whose words act as they are sung, used by the Native designs. It wraps like normal text.
struct ActingText: View {
    let words: [LyricWord]
    let performance: LinePerformance
    let size: CGFloat
    let weight: NSFont.Weight
    let maxWidth: CGFloat
    /// How visible a word is before it is sung.
    let waiting: Double
    var suffix: String? = nil

    private var swiftWeight: Font.Weight { weight == .semibold ? .semibold : .regular }

    /// Word positions split into rows that fit `maxWidth`.
    private var rows: [[Int]] {
        let font = NSFont.systemFont(ofSize: size, weight: weight)
        let gap = size * 0.27
        var result: [[Int]] = [[]]
        var used: CGFloat = 0
        for index in words.indices {
            let width = ceil((words[index].text as NSString).size(withAttributes: [.font: font]).width)
            if used > 0, used + gap + width > maxWidth {
                result.append([])
                used = 0
            }
            used += (used > 0 ? gap : 0) + width
            result[result.count - 1].append(index)
        }
        return result
    }

    var body: some View {
        let split = rows
        let acts = WordAct.acts(for: words, mood: performance.mood)
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            let now = timeline.date.timeIntervalSinceReferenceDate
            let position = performance.clock.position(at: now)
            let pulse = performance.clock.beat.pulse(atWall: now)
            let active = words.lastIndex(where: { $0.startTime <= position }) ?? -1
            VStack(alignment: .leading, spacing: size * 0.12) {
                ForEach(split.indices, id: \.self) { r in
                    HStack(spacing: size * 0.27) {
                        ForEach(split[r], id: \.self) { index in
                            word(index, act: acts[index], active: index == active, age: position - words[index].startTime, now: now, pulse: pulse)
                        }
                        if r == split.count - 1, let suffix { Text(suffix).font(.system(size: size)).fixedSize() }
                    }
                }
            }
        }
    }

    private func word(_ index: Int, act: WordAct?, active: Bool, age: Double, now: Double, pulse: Double) -> some View {
        let item = words[index]
        let progress = min(1, max(0, age / max(0.05, item.endTime - item.startTime)))
        return Text(item.text)
            .font(.system(size: size, weight: swiftWeight))
            .foregroundColor(Color.white.opacity(age >= 0 ? 1 : waiting))
            .fixedSize()
            .modifier(MoodExpression(mood: performance.mood, keyEmotion: nil, index: index, isActive: active, progress: progress, size: size,
                                     t: now, pulse: pulse, animated: performance.animated && act == nil && age >= 0, glows: false))
            .modifier(WordActing(act: performance.animated ? act : nil, age: age, t: now.truncatingRemainder(dividingBy: 10_000), size: size, pulse: pulse))
    }
}
