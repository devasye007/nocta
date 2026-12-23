import SwiftUI

/// Imagery NOCTA can conjure from the words of a lyric.
enum LyricTheme: String, CaseIterable, Hashable {
    case night, rain, fire, love, ocean, sun, city, dance, snow, storm

    /// Its number in the scene shaders.
    var shader: Int {
        switch self {
        case .night: 0
        case .rain: 1
        case .fire: 2
        case .love: 3
        case .ocean: 4
        case .sun: 5
        case .city: 6
        case .dance: 7
        case .snow: 8
        case .storm: 9
        }
    }

    var keywords: Set<String> {
        switch self {
        case .night: ["night", "nights", "midnight", "moon", "moonlight", "star", "stars", "dark", "darkness", "sky", "dream", "dreams", "dreaming", "sleep", "shadow", "shadows", "evening", "tonight", "universe", "space", "planet", "mountain", "mountains", "lake", "chand", "raat", "sitare", "khwab"]
        case .rain: ["rain", "raining", "tears", "tear", "cry", "crying", "pour", "pouring", "drops", "weep", "window", "umbrella", "wet", "baarish", "barsaat", "aansu"]
        case .fire: ["fire", "burn", "burning", "flame", "flames", "heat", "hot", "spark", "sparks", "smoke", "ashes", "blaze", "inferno", "hell", "devil", "lit", "aag", "jal"]
        case .love: ["love", "loving", "heart", "hearts", "kiss", "kisses", "baby", "darling", "lover", "romance", "desire", "touch", "rose", "roses", "flower", "flowers", "candle", "candles", "dil", "pyaar", "pyar", "ishq", "mohabbat"]
        case .ocean: ["ocean", "sea", "wave", "waves", "water", "drown", "swim", "shore", "river", "tide", "sail", "beach", "deep", "island", "boat", "ship", "samundar"]
        case .sun: ["sun", "sunshine", "sunlight", "gold", "golden", "light", "shine", "shining", "morning", "daylight", "summer", "bright", "glow", "horizon", "sunrise", "dawn", "sunset", "cloud", "clouds", "heaven", "fly", "flying", "angel", "suraj", "aasman"]
        case .city: ["city", "street", "streets", "car", "cars", "drive", "driving", "road", "highway", "neon", "lights", "town", "downtown", "ride", "taxi", "traffic", "corner", "york", "paris", "london", "tokyo", "mumbai", "delhi"]
        case .dance: ["dance", "dancing", "party", "club", "jump", "move", "moving", "crowd", "floor", "rhythm", "beat", "bass", "groove", "music", "sing", "sound", "hands", "stage", "dj", "radio", "song", "nach", "nacho"]
        case .snow: ["snow", "snowing", "winter", "ice", "icy", "cold", "frozen", "freeze", "freezing", "december", "christmas", "frost"]
        case .storm: ["storm", "storms", "thunder", "lightning", "hurricane", "tornado", "flood", "wreck", "shipwreck", "toofan"]
        }
    }
}

enum LyricThemeDetector {
    static func themes(in text: String) -> Set<LyricTheme> {
        let words = Set(text.lowercased().components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty })
        return Set(LyricTheme.allCases.filter { !words.isDisjoint(with: $0.keywords) })
    }
}

/// Smoothly fades each theme in and out as the lyric changes.
final class VisualsModel {
    var intensity: [LyricTheme: Double] = [:]
    private var lastTime: TimeInterval = 0

    func step(now: TimeInterval, targets: [LyricTheme: Double]) {
        let dt = lastTime == 0 ? 0 : min(0.2, now - lastTime)
        lastTime = now
        for theme in LyricTheme.allCases {
            let current = intensity[theme] ?? 0
            let target = targets[theme] ?? 0
            intensity[theme] = current + (target - current) * min(1, dt * 1.6)
        }
    }
}

struct LyricVisualsView: View {
    let model: VisualsModel
    let targets: [LyricTheme: Double]
    let accent: Color
    let secondary: Color

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas(rendersAsynchronously: true) { context, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                model.step(now: t, targets: targets)
                let painter = VisualsPainter(size: size, t: t, accent: accent, secondary: secondary)
                painter.atmosphere(&context)
                for theme in LyricTheme.allCases {
                    let amount = model.intensity[theme] ?? 0
                    guard amount > 0.01 else { continue }
                    switch theme {
                    case .night: painter.night(&context, amount)
                    case .snow, .storm, .rain: painter.rain(&context, amount)
                    case .fire: painter.fire(&context, amount)
                    case .love: painter.love(&context, amount)
                    case .ocean: painter.ocean(&context, amount)
                    case .sun: painter.sun(&context, amount)
                    case .city: painter.city(&context, amount)
                    case .dance: painter.dance(&context, amount)
                    }
                }
                painter.vignette(&context)
            }
        }
        .allowsHitTesting(false)
    }
}

private func rnd(_ i: Int, _ salt: Int) -> Double {
    let x = sin(Double(i) * 12.9898 + Double(salt) * 78.233) * 43758.5453
    return x - floor(x)
}

private func wrap(_ x: Double, _ m: Double) -> Double {
    let r = x.truncatingRemainder(dividingBy: m)
    return r < 0 ? r + m : r
}

private struct VisualsPainter {
    let size: CGSize
    let t: Double
    let accent: Color
    let secondary: Color

    private var w: Double { Double(size.width) }
    private var h: Double { Double(size.height) }
    private var screen: Path { Path(CGRect(x: 0, y: 0, width: w, height: h)) }

    private func dot(_ x: Double, _ y: Double, _ r: Double) -> Path {
        Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2))
    }

    private func pt(_ x: Double, _ y: Double) -> CGPoint { CGPoint(x: x, y: y) }

    private func wash(_ c: inout GraphicsContext, top: Color, bottom: Color) {
        c.fill(screen, with: .linearGradient(Gradient(colors: [top, bottom]), startPoint: pt(0, 0), endPoint: pt(0, h)))
    }

    /// A soft round light: bright core fading to nothing.
    private func glow(_ c: inout GraphicsContext, _ x: Double, _ y: Double, _ r: Double, _ color: Color, _ alpha: Double) {
        let gradient = Gradient(colors: [color.opacity(alpha), color.opacity(alpha * 0.35), color.opacity(0)])
        c.fill(dot(x, y, r), with: .radialGradient(gradient, center: pt(x, y), startRadius: 0, endRadius: r))
    }

    private func wedge(from origin: CGPoint, angle: Double, spread: Double, reach: Double) -> Path {
        var p = Path()
        p.move(to: origin)
        p.addLine(to: pt(Double(origin.x) + cos(angle - spread) * reach, Double(origin.y) + sin(angle - spread) * reach))
        p.addLine(to: pt(Double(origin.x) + cos(angle + spread) * reach, Double(origin.y) + sin(angle + spread) * reach))
        p.closeSubpath()
        return p
    }

    // MARK: Always on

    /// Slow colour fog plus out-of-focus lights drifting at different depths.
    func atmosphere(_ c: inout GraphicsContext) {
        for i in 0..<5 {
            let k = Double(i)
            let x = w * (0.5 + 0.45 * sin(t * 0.05 + k * 1.7))
            let y = h * (0.5 + 0.4 * cos(t * 0.04 + k * 2.3))
            glow(&c, x, y, min(w, h) * (0.55 + 0.1 * Double(i % 3)), i % 2 == 0 ? accent : secondary, 0.13)
        }
        for i in 0..<36 {
            let depth = rnd(i, 7)
            let x = wrap(rnd(i, 1) * w + t * (3 + 9 * depth) + sin(t * 0.2 + rnd(i, 6) * 6) * 20, w + 120) - 60
            let y = h - wrap(rnd(i, 2) * h + t * (6 + 26 * depth), h + 120) + 60
            let pulse = 0.7 + 0.3 * sin(t * 0.7 + rnd(i, 4) * 6)
            glow(&c, x, y, 6 + 26 * depth * depth, i % 3 == 0 ? secondary : accent, (0.05 + 0.10 * depth) * pulse)
        }
    }

    func vignette(_ c: inout GraphicsContext) {
        let gradient = Gradient(colors: [Color.clear, Color.black.opacity(0.55)])
        c.fill(screen, with: .radialGradient(gradient, center: pt(w / 2, h / 2), startRadius: min(w, h) * 0.45, endRadius: max(w, h) * 0.78))
    }

    // MARK: Night — milky way, parallax stars, shooting star, cloud-veiled moon

    func night(_ c: inout GraphicsContext, _ a: Double) {
        wash(&c, top: Color(red: 0.02, green: 0.03, blue: 0.12).opacity(0.85 * a), bottom: Color(red: 0.08, green: 0.05, blue: 0.22).opacity(0.5 * a))

        c.drawLayer { layer in
            layer.addFilter(.blur(radius: 40))
            var band = Path()
            band.move(to: pt(-w * 0.1, h * 0.75))
            band.addCurve(to: pt(w * 1.1, h * 0.1), control1: pt(w * 0.3, h * 0.55), control2: pt(w * 0.6, h * 0.3))
            layer.stroke(band, with: .color(Color(red: 0.65, green: 0.6, blue: 1).opacity(0.16 * a)), style: StrokeStyle(lineWidth: h * 0.22, lineCap: .round))
        }

        for i in 0..<170 {
            let depth = rnd(i, 7)
            let x = wrap(rnd(i, 1) * w + t * (1.5 + 5 * depth), w)
            let y = rnd(i, 2) * h * 0.9
            let twinkle = 0.55 + 0.45 * sin(t * (0.8 + 2.2 * rnd(i, 3)) + rnd(i, 4) * 6.28)
            let tone = rnd(i, 5)
            let tint = tone > 0.7 ? Color(red: 1, green: 0.85, blue: 0.7) : (tone < 0.3 ? Color(red: 0.75, green: 0.85, blue: 1) : Color.white)
            c.fill(dot(x, y, 0.5 + 1.6 * depth), with: .color(tint.opacity(a * (0.3 + 0.7 * twinkle) * (0.4 + 0.6 * depth))))
            if depth > 0.9 { glow(&c, x, y, 10, tint, 0.3 * a * twinkle) }
        }

        let cycle = 9.0
        let phase = wrap(t, cycle) / cycle
        if phase < 0.1 {
            let p = phase / 0.1
            let sx = w * 0.12, sy = h * 0.08, ex = w * 0.5, ey = h * 0.38
            let hx = sx + (ex - sx) * p, hy = sy + (ey - sy) * p
            let tx = hx - (ex - sx) * 0.18, ty = hy - (ey - sy) * 0.18
            var streak = Path()
            streak.move(to: pt(tx, ty))
            streak.addLine(to: pt(hx, hy))
            let strength = sin(p * Double.pi) * 0.9 * a
            c.stroke(streak, with: .linearGradient(Gradient(colors: [Color.clear, Color.white.opacity(strength)]), startPoint: pt(tx, ty), endPoint: pt(hx, hy)), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }

        let cx = w * 0.8, cy = h * 0.22, r = min(w, h) * 0.065
        glow(&c, cx, cy, r * 5, Color(red: 0.7, green: 0.8, blue: 1), 0.22 * a)
        c.drawLayer { layer in
            layer.opacity = a
            let disc = dot(cx, cy, r)
            let tone = Gradient(colors: [Color(red: 1, green: 0.98, blue: 0.92), Color(red: 0.8, green: 0.83, blue: 0.9)])
            layer.fill(disc, with: .radialGradient(tone, center: pt(cx - r * 0.3, cy - r * 0.3), startRadius: 0, endRadius: r * 1.3))
            for k in 0..<7 {
                let angle = rnd(k, 1) * 6.28, dist = rnd(k, 2) * r * 0.7
                layer.fill(dot(cx + cos(angle) * dist, cy + sin(angle) * dist, r * (0.07 + 0.1 * rnd(k, 3))), with: .color(Color(red: 0.55, green: 0.6, blue: 0.72).opacity(0.28)))
            }
            layer.clip(to: disc)
            layer.fill(dot(cx + r * 0.55, cy, r), with: .color(Color.black.opacity(0.32)))
        }
        c.drawLayer { layer in
            layer.addFilter(.blur(radius: 18))
            for k in 0..<3 {
                let x = wrap(t * (6 + 3 * Double(k)) + Double(k) * w * 0.4, w * 1.3) - w * 0.15
                let y = cy + (Double(k) - 1) * r * 0.9
                layer.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r * 6, height: r * 0.8)), with: .color(Color(red: 0.08, green: 0.1, blue: 0.2).opacity(0.5 * a)))
            }
        }
    }

    // MARK: Rain — depth layers, mist, ground splashes, a soft distant flash

    func rain(_ c: inout GraphicsContext, _ a: Double) {
        wash(&c, top: Color(red: 0.05, green: 0.08, blue: 0.14).opacity(0.75 * a), bottom: Color(red: 0.12, green: 0.16, blue: 0.24).opacity(0.55 * a))
        for i in 0..<4 {
            let x = wrap(w * 0.25 * Double(i) + t * 18, w * 1.4) - w * 0.2
            glow(&c, x, h * 0.85, w * 0.35, Color(red: 0.6, green: 0.7, blue: 0.85), 0.10 * a)
        }
        for i in 0..<170 {
            let depth = rnd(i, 7)
            let length = 12 + 46 * depth
            let x = rnd(i, 1) * w * 1.2 - w * 0.1
            let y = wrap(rnd(i, 2) * h * 1.3 + t * (450 + 900 * depth), h * 1.3) - h * 0.15
            var drop = Path()
            drop.move(to: pt(x, y))
            drop.addLine(to: pt(x - length * 0.18, y + length))
            c.stroke(drop, with: .color(Color(red: 0.75, green: 0.88, blue: 1).opacity(a * (0.10 + 0.35 * depth))), lineWidth: 0.6 + 1.4 * depth)
        }
        for i in 0..<14 {
            let cycle = 0.9 + rnd(i, 3) * 0.8
            let phase = wrap(t + rnd(i, 2) * 10, cycle) / cycle
            let x = rnd(i, 1) * w
            let y = h * (0.9 + 0.08 * rnd(i, 4))
            let radius = 4 + 26 * phase
            let ring = Path(ellipseIn: CGRect(x: x - radius, y: y - radius * 0.28, width: radius * 2, height: radius * 0.56))
            c.stroke(ring, with: .color(Color.white.opacity(a * 0.35 * (1 - phase))), lineWidth: 1)
        }
        let flashPhase = wrap(t, 12) / 4.0
        if flashPhase < 1 {
            let flash = pow(sin(flashPhase * Double.pi), 3)
            c.fill(screen, with: .color(Color(red: 0.8, green: 0.85, blue: 1).opacity(0.12 * a * flash)))
        }
    }

    // MARK: Fire — flickering glow, additive flame tongues, glowing embers

    func fire(_ c: inout GraphicsContext, _ a: Double) {
        let flicker = 0.85 + 0.15 * sin(t * 7.3) * sin(t * 3.1) + 0.04 * sin(t * 13)
        c.fill(screen, with: .linearGradient(
            Gradient(colors: [Color.clear, Color(red: 0.6, green: 0.1, blue: 0.02).opacity(0.35 * a * flicker), Color(red: 1, green: 0.4, blue: 0.05).opacity(0.5 * a * flicker)]),
            startPoint: pt(0, h * 0.35), endPoint: pt(0, h)))
        c.drawLayer { layer in
            layer.addFilter(.blur(radius: 14))
            layer.blendMode = .plusLighter
            let count = 12
            for k in 0..<count {
                let kk = Double(k)
                let bx = w * (kk + 0.5) / Double(count)
                let sway = sin(t * 2.1 + kk * 1.7) * 28
                let height = h * (0.18 + 0.16 * (0.5 + 0.5 * sin(t * 3.3 + kk * 2.4))) * flicker
                let width = w / Double(count) * 1.1
                var flame = Path()
                flame.move(to: pt(bx - width / 2, h + 10))
                flame.addQuadCurve(to: pt(bx + sway, h - height), control: pt(bx - width * 0.45 + sway * 0.3, h - height * 0.5))
                flame.addQuadCurve(to: pt(bx + width / 2, h + 10), control: pt(bx + width * 0.45 + sway * 0.3, h - height * 0.5))
                flame.closeSubpath()
                let tongue = Gradient(colors: [Color(red: 1, green: 0.85, blue: 0.3).opacity(0.55 * a), Color(red: 1, green: 0.35, blue: 0.05).opacity(0.4 * a), Color.clear])
                layer.fill(flame, with: .linearGradient(tongue, startPoint: pt(bx, h), endPoint: pt(bx, h - height)))
            }
        }
        for i in 0..<80 {
            let span = h * 1.1
            let travelled = wrap(rnd(i, 2) * span + t * (40 + 90 * rnd(i, 3)), span)
            let y = h - travelled
            let x = rnd(i, 1) * w + sin(t * 1.5 + rnd(i, 4) * 6) * 24
            let life = 1 - travelled / span
            let sparkle = 0.6 + 0.4 * sin(t * 9 + rnd(i, 6) * 20)
            let color = Color(red: 1, green: 0.45 + 0.4 * rnd(i, 5), blue: 0.12)
            glow(&c, x, y, 9, color, 0.5 * a * life * sparkle)
            c.fill(dot(x, y, 1 + 1.6 * rnd(i, 8)), with: .color(Color(red: 1, green: 0.9, blue: 0.6).opacity(a * life * sparkle)))
        }
    }

    // MARK: Love — warm bokeh and glossy, softly beating hearts

    private func heart(_ x: Double, _ y: Double, _ s: Double) -> Path {
        var path = Path()
        let steps = 48
        for k in 0...steps {
            let th = Double(k) / Double(steps) * 2 * Double.pi
            let hx = 16 * pow(sin(th), 3)
            let hy = 13 * cos(th) - 5 * cos(2 * th) - 2 * cos(3 * th) - cos(4 * th)
            let p = pt(x + hx * s / 34, y - hy * s / 34)
            if k == 0 { path.move(to: p) } else { path.addLine(to: p) }
        }
        path.closeSubpath()
        return path
    }

    func love(_ c: inout GraphicsContext, _ a: Double) {
        wash(&c, top: Color(red: 0.35, green: 0.05, blue: 0.2).opacity(0.5 * a), bottom: Color(red: 0.15, green: 0.02, blue: 0.12).opacity(0.5 * a))
        for i in 0..<26 {
            let depth = rnd(i, 7)
            let x = wrap(rnd(i, 1) * w + t * (4 + 10 * depth), w + 160) - 80
            let y = h - wrap(rnd(i, 2) * h + t * (10 + 24 * depth), h + 160) + 80
            let pulse = 0.7 + 0.3 * sin(t * 0.9 + rnd(i, 4) * 6)
            let color = i % 2 == 0 ? Color(red: 1, green: 0.45, blue: 0.6) : Color(red: 1, green: 0.75, blue: 0.5)
            glow(&c, x, y, 20 + 70 * depth, color, 0.16 * a * pulse)
        }
        for i in 0..<16 {
            let depth = rnd(i, 7)
            let span = h * 1.3
            let travelled = wrap(rnd(i, 2) * span + t * (24 + 36 * depth), span)
            let x = rnd(i, 1) * w + sin(t * 0.8 + rnd(i, 4) * 6) * 18
            let y = h + 40 - travelled
            let beat = 1 + 0.08 * pow(max(0, sin(t * 3 + rnd(i, 5) * 6)), 8)
            let size = (16 + 34 * depth) * beat
            let fade = a * (0.25 + 0.5 * depth) * (1 - travelled / span)
            let body = Gradient(colors: [Color(red: 1, green: 0.62, blue: 0.72), Color(red: 0.9, green: 0.15, blue: 0.35)])
            glow(&c, x, y, size * 1.4, Color(red: 1, green: 0.3, blue: 0.5), 0.25 * fade)
            c.fill(heart(x, y, size), with: .radialGradient(body, center: pt(x - size * 0.12, y - size * 0.15), startRadius: 0, endRadius: size * 0.7))
            c.fill(dot(x - size * 0.16, y - size * 0.12, size * 0.06), with: .color(Color.white.opacity(0.55 * fade)))
        }
    }

    // MARK: Ocean — light shafts, layered swell with foam, surface glitter

    func ocean(_ c: inout GraphicsContext, _ a: Double) {
        wash(&c, top: Color(red: 0.02, green: 0.1, blue: 0.2).opacity(0.7 * a), bottom: Color(red: 0.02, green: 0.25, blue: 0.38).opacity(0.7 * a))
        c.drawLayer { layer in
            layer.addFilter(.blur(radius: 30))
            layer.blendMode = .plusLighter
            for k in 0..<6 {
                let kk = Double(k)
                let x0 = w * (0.1 + 0.16 * kk) + sin(t * 0.3 + kk) * 60
                var shaft = Path()
                shaft.move(to: pt(x0 - 30, 0))
                shaft.addLine(to: pt(x0 + 30, 0))
                shaft.addLine(to: pt(x0 + 140 + sin(t * 0.2 + kk) * 40, h * 0.85))
                shaft.addLine(to: pt(x0 - 100, h * 0.85))
                shaft.closeSubpath()
                layer.fill(shaft, with: .color(Color(red: 0.4, green: 0.8, blue: 1).opacity(0.06 * a)))
            }
        }
        for layer in 0..<5 {
            let k = Double(layer)
            let base = h * (0.66 + 0.06 * k)
            let wavelength = 140 + 50 * k
            let amplitude = 14 + 4 * k
            var points: [CGPoint] = []
            var x = 0.0
            while x <= w + 8 {
                let swell = sin(x / wavelength + t * (0.7 + 0.25 * k)) * amplitude
                let ripple = sin(x / (wavelength * 0.43) - t * 0.9) * amplitude * 0.25
                points.append(pt(x, base + swell + ripple))
                x += 8
            }
            var body = Path()
            body.move(to: pt(0, h))
            for p in points { body.addLine(to: p) }
            body.addLine(to: pt(w, h))
            body.closeSubpath()
            let water = Gradient(colors: [Color(red: 0.25, green: 0.65, blue: 0.85).opacity(a * (0.16 + 0.04 * k)), Color(red: 0.02, green: 0.15, blue: 0.3).opacity(a * 0.3)])
            c.fill(body, with: .linearGradient(water, startPoint: pt(0, base - amplitude), endPoint: pt(0, h)))
            var crest = Path()
            if let first = points.first {
                crest.move(to: first)
                for p in points.dropFirst() { crest.addLine(to: p) }
            }
            c.stroke(crest, with: .color(Color.white.opacity(a * 0.16)), lineWidth: 1.5)
        }
        for i in 0..<60 {
            let glitter = max(0, sin(t * (2 + 3 * rnd(i, 3)) + rnd(i, 4) * 20))
            let strength = pow(glitter, 3)
            c.fill(dot(rnd(i, 1) * w, h * (0.68 + 0.3 * rnd(i, 2)), 1 + 2 * rnd(i, 5)), with: .color(Color.white.opacity(a * 0.7 * strength)))
        }
    }

    // MARK: Sun — bloom, god rays, lens flare, drifting motes

    func sun(_ c: inout GraphicsContext, _ a: Double) {
        let sx = w * 0.7, sy = h * 0.28 + sin(t * 0.2) * 8
        let origin = pt(sx, sy)
        wash(&c, top: Color(red: 1, green: 0.5, blue: 0.2).opacity(0.14 * a), bottom: Color(red: 1, green: 0.75, blue: 0.4).opacity(0.20 * a))
        glow(&c, sx, sy, h * 0.9, Color(red: 1, green: 0.78, blue: 0.4), 0.45 * a)
        c.drawLayer { layer in
            layer.addFilter(.blur(radius: 16))
            layer.blendMode = .plusLighter
            for i in 0..<14 {
                let angle = Double(i) / 14 * 2 * Double.pi + t * 0.03
                let pulse = 0.6 + 0.4 * sin(t * 0.6 + Double(i) * 1.9)
                layer.fill(wedge(from: origin, angle: angle, spread: 0.035 + 0.02 * rnd(i, 2), reach: h * 1.6), with: .color(Color(red: 1, green: 0.88, blue: 0.55).opacity(0.10 * a * pulse)))
            }
            layer.fill(Path(ellipseIn: CGRect(x: sx - w * 0.4, y: sy - 3, width: w * 0.8, height: 6)), with: .color(Color(red: 1, green: 0.9, blue: 0.7).opacity(0.35 * a)))
        }
        let disc = Gradient(colors: [Color.white, Color(red: 1, green: 0.93, blue: 0.6), Color(red: 1, green: 0.75, blue: 0.3).opacity(0)])
        c.fill(dot(sx, sy, h * 0.045), with: .radialGradient(disc, center: origin, startRadius: 0, endRadius: h * 0.045))
        let flareColors = [Color(red: 1, green: 0.6, blue: 0.3), Color(red: 0.5, green: 0.8, blue: 1), Color(red: 1, green: 0.8, blue: 0.4), Color(red: 0.9, green: 0.5, blue: 1)]
        for (k, color) in flareColors.enumerated() {
            let f = 0.45 + 0.5 * Double(k)
            glow(&c, sx + (w / 2 - sx) * f, sy + (h / 2 - sy) * f, 18 + 14 * Double(k), color, 0.14 * a)
        }
        for i in 0..<40 {
            let x = wrap(rnd(i, 1) * w + t * (5 + 8 * rnd(i, 3)), w)
            let y = wrap(rnd(i, 2) * h - t * (4 + 6 * rnd(i, 4)), h)
            let twinkle = 0.5 + 0.5 * sin(t * 1.3 + rnd(i, 5) * 9)
            c.fill(dot(x, y, 0.8 + 1.4 * rnd(i, 6)), with: .color(Color(red: 1, green: 0.95, blue: 0.8).opacity(0.5 * a * twinkle)))
        }
    }

    // MARK: City — glowing skyline, traffic bokeh, headlight streaks rushing past

    func city(_ c: inout GraphicsContext, _ a: Double) {
        let horizon = h * 0.62
        wash(&c, top: Color(red: 0.03, green: 0.02, blue: 0.10).opacity(0.7 * a), bottom: Color(red: 0.30, green: 0.08, blue: 0.32).opacity(0.5 * a))
        glow(&c, w * 0.5, horizon, w * 0.6, Color(red: 1, green: 0.3, blue: 0.7), 0.2 * a)

        var x = -20.0
        var i = 0
        while x < w {
            let width = 40 + 70 * rnd(i, 1)
            let height = 60 + 220 * rnd(i, 2) * rnd(i, 2) + 40
            let top = horizon - height * 0.55
            c.fill(Path(CGRect(x: x, y: top, width: width, height: horizon + 8 - top)), with: .color(Color(red: 0.02, green: 0.02, blue: 0.05).opacity(0.95 * a)))
            let columns = max(1, Int(width / 11))
            let rows = max(1, Int((horizon - top) / 14))
            for row in 0..<rows {
                for col in 0..<columns {
                    let key = i * 100 + row * 10 + col
                    if rnd(key, 3) > 0.55, sin(t * 0.25 + rnd(key, 4) * 40) > -0.3 {
                        let window = CGRect(x: x + 4 + Double(col) * 11, y: top + 6 + Double(row) * 14, width: 5, height: 7)
                        c.fill(Path(window), with: .color(Color(red: 1, green: 0.85, blue: 0.55).opacity(0.55 * a)))
                    }
                }
            }
            x += width + 3 + 8 * rnd(i, 5)
            i += 1
        }

        c.fill(Path(CGRect(x: 0, y: horizon + 8, width: w, height: h - horizon - 8)),
               with: .linearGradient(Gradient(colors: [Color(red: 0.05, green: 0.03, blue: 0.08).opacity(0.9 * a), Color(red: 0.01, green: 0.01, blue: 0.03).opacity(0.95 * a)]),
                                     startPoint: pt(0, horizon), endPoint: pt(0, h)))

        for k in 0..<14 {
            let depth = rnd(k, 7)
            let bx = wrap(rnd(k, 1) * w + t * (10 + 40 * depth), w + 200) - 100
            let by = horizon + rnd(k, 2) * h * 0.2
            let color = k % 3 == 0 ? Color(red: 1, green: 0.2, blue: 0.2) : (k % 3 == 1 ? Color(red: 1, green: 0.85, blue: 0.5) : Color(red: 0.4, green: 0.9, blue: 1))
            glow(&c, bx, by, 14 + 40 * depth, color, 0.28 * a)
        }

        let vanish = pt(w * 0.5, horizon + (h - horizon) * 0.15)
        for k in 0..<40 {
            let side = rnd(k, 1) < 0.5 ? 0.0 : 1.0
            let angle = 0.12 * Double.pi + rnd(k, 2) * 0.76 * Double.pi
            let z = wrap(t * (0.25 + 0.3 * rnd(k, 3)) + rnd(k, 4), 1)
            let distance = z * z * h * 1.25
            let dx = cos(angle), dy = sin(angle)
            let head = pt(Double(vanish.x) + dx * distance, Double(vanish.y) + dy * distance)
            let tail = pt(Double(vanish.x) + dx * distance * 0.78, Double(vanish.y) + dy * distance * 0.78)
            let color = side < 0.5 ? Color(red: 1, green: 0.25, blue: 0.25) : Color(red: 1, green: 0.95, blue: 0.8)
            var streak = Path()
            streak.move(to: tail)
            streak.addLine(to: head)
            c.stroke(streak, with: .linearGradient(Gradient(colors: [color.opacity(0), color.opacity(a * 0.85 * z)]), startPoint: tail, endPoint: head), style: StrokeStyle(lineWidth: 1 + 3.5 * z, lineCap: .round))
        }
    }

    // MARK: Dance — sweeping club beams, beat-pulsed floor glow, confetti sparkle

    func dance(_ c: inout GraphicsContext, _ a: Double) {
        c.fill(screen, with: .color(Color.black.opacity(0.35 * a)))
        c.drawLayer { layer in
            layer.addFilter(.blur(radius: 22))
            layer.blendMode = .plusLighter
            for k in 0..<6 {
                let kk = Double(k)
                let ox = w * (kk + 0.5) / 6
                let sweep = sin(t * (0.7 + 0.15 * kk) + kk * 1.3) * 0.55
                let hue = wrap(t * 0.05 + kk * 0.17, 1)
                let beam = wedge(from: pt(ox, -10), angle: Double.pi / 2 + sweep, spread: 0.07, reach: h * 1.4)
                layer.fill(beam, with: .color(Color(hue: hue, saturation: 0.8, brightness: 1).opacity(0.24 * a)))
            }
        }
        let beat = pow(max(0, sin(t * 2 * Double.pi * 2)), 6)
        glow(&c, w / 2, h, w * 0.5, accent, (0.15 + 0.22 * beat) * a)
        let center = pt(w / 2, h / 2)
        for i in 0..<3 {
            let phase = wrap(t * 0.5 + Double(i) / 3, 1)
            let radius = phase * min(w, h) * 0.7
            let ring = Path(ellipseIn: CGRect(x: Double(center.x) - radius, y: Double(center.y) - radius, width: radius * 2, height: radius * 2))
            c.stroke(ring, with: .color(accent.opacity(a * (1 - phase) * 0.3)), lineWidth: 1.5 + 3 * (1 - phase))
        }
        for i in 0..<40 {
            let flicker = pow(max(0, sin(t * (3 + 5 * rnd(i, 3)) + rnd(i, 4) * 30)), 4)
            c.fill(dot(rnd(i, 1) * w, rnd(i, 2) * h, 1.2 + 2 * rnd(i, 5)), with: .color(Color(hue: rnd(i, 6), saturation: 0.6, brightness: 1).opacity(a * 0.8 * flicker)))
        }
    }
}
