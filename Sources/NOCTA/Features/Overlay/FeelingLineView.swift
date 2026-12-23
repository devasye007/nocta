import SwiftUI

/// The "Feeling" style, filmed rather than typeset. `FeelingDirector` picks a shot for every line; this draws it with a moving
/// camera, brings words in on the voice, takes each line out in a way that suits it, and leaves the frame empty when nobody sings.
struct FeelingLineView: View {
    let lines: [LyricLine]
    /// One per line; empty until the song has been read.
    let moods: [LineMood]
    let revision: Int
    let fontSize: CGFloat
    let animated: Bool
    let clock: LyricClock
    let fillsScreen: Bool
    @State private var store = FeelingPlanStore()

    var body: some View {
        let start = clock.position(at: Date.timeIntervalSinceReferenceDate)
        let now = lines.lastIndex(where: { $0.startTime <= start + 0.1 }) ?? -1
        let plans = store.plans(for: lines, moods: moods, revision: revision, current: now)
        TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
            Canvas { context, size in
                let wall = timeline.date.timeIntervalSinceReferenceDate
                paint(context, size: size, plans: plans, position: clock.position(at: wall),
                      t: wall.truncatingRemainder(dividingBy: 10_000), pulse: clock.beat.pulse(atWall: wall))
            }
        }
        .frame(minHeight: fontSize * 1.5, idealHeight: fontSize * 5, maxHeight: fillsScreen ? .infinity : fontSize * 5.5)
        .accessibilityElement()
        .accessibilityLabel(lines.indices.contains(now) ? lines[now].text : "")
    }

    private func paint(_ context: GraphicsContext, size: CGSize, plans: [ShotPlan], position: Double, t: Double, pulse: Double) {
        guard let index = lines.lastIndex(where: { $0.startTime <= position + 0.1 }), plans.count == lines.count else { return }
        func scene(_ i: Int) -> FeelingPainter {
            FeelingPainter(words: lines[i].words, plan: plans[i], exact: lines[i].exact == true, fontSize: fontSize, animated: animated,
                           position: position, t: t, pulse: pulse)
        }
        // The line that just ended leaves while the new one starts.
        let since = position + 0.1 - lines[index].startTime
        if index > 0, animated, since < 0.36 { scene(index - 1).draw(context, size: size, exit: max(0.001, since / 0.36)) }
        scene(index).draw(context, size: size, exit: 0)
    }
}

private struct FeelingPainter {
    let words: [LyricWord]
    let plan: ShotPlan
    let exact: Bool
    let fontSize: CGFloat
    let animated: Bool
    let position: Double
    let t: Double
    let pulse: Double

    private var mood: LineMood { plan.mood }
    private var key: Int { plan.key }
    private var acts: [WordAct?] { plan.acts }

    private struct Glyph {
        var text: GraphicsContext.ResolvedText
        let size: CGSize
        let x: CGFloat          // centre, measured from the start of the word
    }

    private struct Piece {
        let index: Int
        let glyphs: [Glyph]
        let width: CGFloat
        let height: CGFloat
    }

    private struct Move {
        var x = 0.0, y = 0.0, scale = 1.0, rotation = 0.0, alpha = 1.0
    }

    /// Where a word stands in the shot.
    private struct Place {
        let index: Int
        var x: CGFloat
        var y: CGFloat
        var scale: CGFloat
        var angle: Double = 0
        var alpha: Double = 1
        /// How visible it is before it is sung.
        var ghost: Double = 0.13
    }

    // MARK: Lettering

    /// Loud feelings are set as a solid block, every row stretched to the same width.
    private var block: Bool { mood.emotion == .anger || mood.emotion == .hype }

    /// One face for every feeling: heavy, tight capitals. The feeling shows in the layout, colour and movement instead.
    private var face: Font { .system(size: fontSize, weight: .black, design: .default) }
    private let letterGap: CGFloat = -0.02

    private var keyScale: CGFloat {
        switch mood.emotion {
        case .joy, .love: return 1.9
        case .anger, .hype: return 2.1
        case .sadness, .calm, .longing: return 1.65
        }
    }

    private func color(_ index: Int, active: Bool) -> Color {
        if acts[index] == .burn { return Color(hex: "#FFB169") }
        if acts[index] == .shiver || acts[index] == .rage { return WordStage.tint(acts[index]) }
        if index == key { return mood.emotion.pastel }
        if mood.emotion == .hype && index % 2 == 1 { return mood.emotion.pastel }
        return Color.white.opacity(active ? 1 : 0.88)
    }

    /// Letters move one by one, except in scripts whose letters join up or combine (Hindi, Arabic...), which move as whole words.
    private func letters(of text: String) -> [String] {
        let simple = text.unicodeScalars.allSatisfy { $0.value < 0x0250 || (0x2000...0x206F).contains($0.value) }
        return simple ? text.map { String($0) } : [text]
    }

    // MARK: Layout

    private func piece(_ context: GraphicsContext, _ index: Int) -> Piece {
        let raw = words[index].text.uppercased()
        let face = self.face
        let gap = fontSize * letterGap
        var x: CGFloat = 0
        var height: CGFloat = 0
        var glyphs: [Glyph] = []
        for letter in letters(of: raw) {
            let resolved = context.resolve(Text(letter).font(face))
            let size = resolved.measure(in: CGSize(width: 10_000, height: 10_000))
            glyphs.append(Glyph(text: resolved, size: size, x: x + size.width / 2))
            x += size.width + gap
            height = max(height, size.height)
        }
        return Piece(index: index, glyphs: glyphs, width: max(1, x - gap), height: height)
    }

    private var space: CGFloat { fontSize * (block ? 0.24 : 0.28) }

    private func wrap(_ part: [Int], most: Int) -> [[Int]] {
        guard !part.isEmpty else { return [] }
        let count = (part.count + most - 1) / most
        let each = (part.count + count - 1) / count
        return stride(from: 0, to: part.count, by: each).map { Array(part[$0..<min($0 + each, part.count)]) }
    }

    private func width(_ row: [Int], _ pieces: [Piece]) -> CGFloat {
        var total: CGFloat = space * CGFloat(max(0, row.count - 1))
        for index in row { total += pieces[index].width }
        return max(1, total)
    }

    /// Lays a row of words out around a centre point.
    private func place(_ row: [Int], _ pieces: [Piece], scale: CGFloat, x middle: CGFloat, y: CGFloat) -> [Place] {
        var x = middle - width(row, pieces) * scale / 2
        var result: [Place] = []
        for index in row {
            let w = pieces[index].width * scale
            result.append(Place(index: index, x: x + w / 2, y: y, scale: scale))
            x += w + space * scale
        }
        return result
    }

    /// The word that matters gets a row to itself; the rest wraps above and below it.
    private func poster(_ pieces: [Piece], size: CGSize, single: Bool) -> [Place] {
        let all = Array(words.indices)
        let most = block ? 3 : 5
        let layout = single || all.count < 3 ? [all] : wrap(Array(all[..<key]), most: most) + [[key]] + wrap(Array(all[(key + 1)...]), most: most)

        func factor(_ index: Int) -> CGFloat { index == key ? (single ? 1.2 : keyScale) : 1 }
        func natural(_ row: [Int]) -> CGFloat {
            var total: CGFloat = space * CGFloat(max(0, row.count - 1))
            for index in row { total += pieces[index].width * factor(index) }
            return max(1, total)
        }

        var widest: CGFloat = 1
        for row in layout { widest = max(widest, natural(row)) }
        let leading: CGFloat = block ? 0.8 : 0.92
        var stretch: [CGFloat] = []
        var heights: [CGFloat] = []
        var total: CGFloat = 0
        for row in layout {
            var s: CGFloat = 1
            if block && !single { s = min(2.2, max(0.7, widest / natural(row))) }
            var tallest: CGFloat = 1
            for index in row { tallest = max(tallest, pieces[index].height * factor(index)) }
            stretch.append(s)
            heights.append(tallest * s * leading)
            total += tallest * s * leading
        }
        let fit = min(1.5, size.width * 0.86 / widest, size.height * 0.8 / total)
        var result: [Place] = []
        var y = (size.height - total * fit) / 2
        for r in layout.indices {
            var x: CGFloat = size.width / 2 - natural(layout[r]) * stretch[r] * fit / 2
            for index in layout[r] {
                let scale = factor(index) * stretch[r] * fit
                let w = pieces[index].width * scale
                result.append(Place(index: index, x: x + w / 2, y: y + heights[r] * fit / 2, scale: scale))
                x += w + space * stretch[r] * fit
            }
            y += heights[r] * fit
        }
        return result
    }

    /// Stands every word in its place for the chosen shot.
    private func compose(_ pieces: [Piece], size: CGSize) -> [Place] {
        let W = size.width, H = size.height
        let all = Array(words.indices)
        let line = pieces[0].height
        switch plan.shot {
        case .poster:
            return poster(pieces, size: size, single: false)

        case .giant:
            let big = min(W * 0.9 / pieces[key].width, H * 0.5 / line)
            var result = [Place(index: key, x: W / 2, y: H / 2, scale: big)]
            let before = Array(all[..<key]), after = Array(all[(key + 1)...])
            let reach = line * big * 0.40
            if !before.isEmpty {
                let s = min(1.05, W * 0.8 / width(before, pieces), H * 0.15 / line)
                result += place(before, pieces, scale: s, x: W / 2, y: H / 2 - reach - line * s * 0.5)
            }
            if !after.isEmpty {
                let s = min(1.05, W * 0.8 / width(after, pieces), H * 0.15 / line)
                result += place(after, pieces, scale: s, x: W / 2, y: H / 2 + reach + line * s * 0.5)
            }
            return result

        case .solo:
            return all.map { index in
                let scale = min(3.4, W * 0.84 / pieces[index].width, H * 0.5 / line)
                let begun = position - words[index].startTime
                let over = index + 1 < words.count && position >= words[index + 1].startTime
                return Place(index: index, x: W / 2, y: H / 2, scale: scale, alpha: begun >= 0 && !over ? 1 : 0, ghost: 0)
            }

        case .whisper:
            let rows = wrap(all, most: 4)
            var widest: CGFloat = 1
            for row in rows { widest = max(widest, width(row, pieces)) }
            let scale = min(0.95, W * 0.5 / widest, H * 0.34 / (line * CGFloat(rows.count)))
            let x = W * (0.5 + 0.17 * CGFloat(plan.side))
            var y = H * 0.6 - line * scale * CGFloat(rows.count - 1) / 2
            var result: [Place] = []
            for row in rows {
                result += place(row, pieces, scale: scale, x: x, y: y)
                y += line * scale * 0.95
            }
            return result

        case .echo:
            return place(all, pieces, scale: min(2, W * 0.9 / width(all, pieces), H * 0.2 / line), x: W / 2, y: H / 2)

        case .depth:
            return all.map { index in
                let base = min(2.6, W * 0.7 / pieces[index].width, H * 0.38 / line)
                let age = position - words[index].startTime
                let stay = index + 1 < words.count ? max(0.24, words[index + 1].startTime - words[index].startTime) : .infinity
                var zoom = 1.0, alpha = 1.0
                if age < 0 {
                    zoom = 1 / (1 - age * 2.6)
                    alpha = age > -1.1 ? 0.45 * (1 + age / 1.1) : 0
                } else if age > stay {
                    let past = age - stay
                    zoom = 1 + past * 2.2 + past * past * 14
                    alpha = 1 - smooth(past / 0.32)
                }
                // Off-centre in the distance, square to the camera as it is sung.
                let far = age < 0 ? min(1, -age) : 0
                let dx = (random(index, 41) - 0.5) * Double(W) * 0.5 * far
                let dy = (random(index, 43) - 0.5) * Double(H) * 0.5 * far
                return Place(index: index, x: W / 2 + CGFloat(dx), y: H / 2 + CGFloat(dy), scale: base * CGFloat(zoom),
                             alpha: age < 0 ? 1 : alpha, ghost: alpha)
            }

        case .arc:
            let scale = min(1.7, W * 0.84 / width(all, pieces), H * 0.3 / line)
            var result = place(all, pieces, scale: scale, x: W / 2, y: H / 2)
            let height = Double(min(H * 0.13, line * scale * 0.7))
            for i in result.indices {
                let phase = Double(result[i].x / W) * Double.pi * 1.7 + (animated ? t * 0.7 : 0)
                result[i].y += CGFloat(sin(phase) * height)
                result[i].angle = atan(cos(phase) * height * Double.pi * 1.7 / Double(W)) * 180 / Double.pi
            }
            return result

        case .stairsDown, .stairsUp:
            let scale = min(1.6, W * 0.84 / width(all, pieces), H * 0.24 / line)
            var result = place(all, pieces, scale: scale, x: W / 2, y: H / 2)
            let step = min(H * 0.6 / CGFloat(max(1, all.count - 1)), line * scale * 0.72)
            let sign: CGFloat = plan.shot == .stairsDown ? 1 : -1
            for i in result.indices { result[i].y += sign * step * (CGFloat(i) - CGFloat(all.count - 1) / 2) }
            return result

        case .apart:
            let cut = key > 0 ? key : max(1, all.count / 2)
            var result: [Place] = []
            for (part, right) in [(Array(all[..<cut]), false), (Array(all[cut...]), true)] {
                let rows = wrap(part, most: 2)
                var widest: CGFloat = 1
                for row in rows { widest = max(widest, width(row, pieces)) }
                let scale = min(1.15, W * 0.34 / widest, H * 0.36 / (line * CGFloat(max(1, rows.count))))
                var y = H * (right ? 0.62 : 0.36) - line * scale * 0.92 * CGFloat(rows.count - 1) / 2
                for row in rows {
                    let half = width(row, pieces) * scale / 2
                    result += place(row, pieces, scale: scale, x: right ? W * 0.93 - half : W * 0.07 + half, y: y)
                    y += line * scale * 0.92
                }
            }
            return result
        }
    }

    // MARK: Camera

    /// `exit` runs from 0 (on screen) to 1 (gone).
    func draw(_ context: GraphicsContext, size: CGSize, exit: Double) {
        guard let first = words.first, let last = words.last, words.indices.contains(key), size.width > 10, size.height > 10 else { return }
        let pieces = words.indices.map { piece(context, $0) }
        let compact = size.height < fontSize * 2.6
        let places = compact ? poster(pieces, size: size, single: true) : compose(pieces, size: size)
        let W = Double(size.width), H = Double(size.height)
        let age = max(0, position - first.startTime)
        let length = max(1, last.endTime - first.startTime)

        // When the singer stops, the frame empties.
        let alone = 1 - smooth((position - last.endTime - 1.6) / 1.2)
        guard alone > 0.01 else { return }

        var camera = context
        camera.opacity *= alone * pow(1 - exit, 1.6)
        if animated && !compact {
            var zoom = 1.0, x = 0.0, y = 0.0, roll = 0.0
            let through = min(1.4, age / length)
            switch mood.emotion {
            case .love, .calm: zoom = 1 + 0.06 * through                       // a slow push in
            case .sadness, .longing: zoom = 1.07 - 0.07 * through              // drawing away
            case .joy:
                roll = sin(t * 1.3) * 1.2
                zoom = 1 + 0.02 * pulse
            case .anger:                                                       // hand-held, off level
                x = (sin(t * 7.3) + sin(t * 11.1)) * W * 0.0022
                y = (cos(t * 8.7) + sin(t * 13.7)) * H * 0.003
                roll = plan.side * 1.6
                zoom = 1 + 0.05 * through + 0.035 * pulse
            case .hype:                                                        // punches on the beat
                roll = plan.side * 2.2
                zoom = 1 + 0.06 * pulse
            }
            zoom *= 1 + min(0.12, 0.04 * Double(plan.repeats))                 // a chorus comes back closer
            if exit > 0 {
                let k = exit * exit
                switch mood.emotion {
                case .anger: zoom *= 1 + 1.4 * k
                case .hype: zoom *= 1 + 0.7 * k
                case .joy: y -= H * 0.22 * k
                case .love: zoom *= 1 + 0.12 * k
                case .calm: y -= H * 0.05 * k
                case .sadness: y += H * 0.14 * k
                case .longing: zoom *= 1 - 0.35 * k
                }
            }
            camera.translateBy(x: CGFloat(W / 2 + x), y: CGFloat(H / 2 + y))
            camera.rotate(by: .degrees(roll))
            camera.scaleBy(x: CGFloat(zoom), y: CGFloat(zoom))
            camera.translateBy(x: CGFloat(-W / 2), y: CGFloat(-H / 2))
        }

        if !compact, plan.shot == .echo { echoes(camera, places, pieces) }
        camera.drawLayer { frame in
            for place in places { draw(frame, piece: pieces[place.index], place: place) }
        }
    }

    /// Copies of the line above and below that repeat each word a moment after the singer.
    private func echoes(_ context: GraphicsContext, _ places: [Place], _ pieces: [Piece]) {
        guard let first = places.first else { return }
        let gap = pieces[0].height * first.scale * 0.84
        for ring in 1...(plan.repeats > 1 ? 4 : 3) {
            let strength = (0.42 - 0.09 * Double(ring)) * (0.6 + 0.5 * pulse)
            for side in [-1.0, 1.0] {
                var row = context
                row.translateBy(x: CGFloat(sin(t * 0.7 + Double(ring)) * side * 14), y: CGFloat(side * Double(ring)) * gap)
                for place in places where position - words[place.index].startTime > Double(ring) * 0.11 {
                    let piece = pieces[place.index]
                    for glyph in piece.glyphs {
                        var resolved = glyph.text
                        resolved.shading = .color(mood.emotion.pastel)
                        stamp(row, resolved, x: Double(place.x + (glyph.x - piece.width / 2) * place.scale),
                              move: Move(y: Double(place.y), alpha: strength), scale: place.scale)
                    }
                }
            }
        }
    }

    // MARK: Drawing a word

    private func draw(_ context: GraphicsContext, piece: Piece, place: Place) {
        guard place.alpha > 0.01 else { return }
        let index = piece.index
        let scale = place.scale
        let word = words[index]
        let isKey = index == key
        let active = position >= word.startTime && (index == words.count - 1 || position < words[index + 1].startTime)
        let act = animated ? acts[index] : nil
        let unit = Double(fontSize * scale)
        let wordAge = position - word.startTime
        // The word arrives whole, the moment it is sung; the tiny ripple across its letters is over in a blink.
        let stagger = min(0.018, max(0.05, word.endTime - word.startTime) * 0.3 / Double(max(1, piece.glyphs.count)))
        func letterAge(_ i: Int) -> Double { wordAge - Double(i) * stagger }
        let whole = wordMove(act, age: wordAge, unit: unit)
        let tint = color(index, active: active)

        var layer = context
        layer.translateBy(x: place.x + CGFloat(whole.x), y: place.y + CGFloat(whole.y))
        layer.rotate(by: .degrees(whole.rotation + place.angle))
        // A held note swells for as long as it is held.
        let held = word.endTime - word.startTime
        let swell = exact && animated && held > 0.8 && wordAge > 0 ? CGFloat(1 + 0.14 * smooth(wordAge / held)) : 1
        layer.scaleBy(x: CGFloat(whole.sx) * swell, y: CGFloat(whole.sy) * swell)
        layer.opacity *= whole.alpha * place.alpha

        // Not sung yet: a faint trace, so the line can still be read ahead.
        var ghost = layer
        ghost.opacity *= place.ghost

        func paintLetters(_ inner: GraphicsContext) {
            for (i, glyph) in piece.glyphs.enumerated() {
                let age = letterAge(i)
                guard age >= 0 else { continue }
                let x = Double((glyph.x - piece.width / 2) * scale)
                let m = move(letter: i, of: piece.glyphs.count, word: index, act: act, age: age, unit: unit, isKey: isKey)
                var resolved = glyph.text
                // A cheap dark edge keeps the word readable over any cover.
                resolved.shading = .color(.black)
                var edge = m
                edge.y += unit * 0.025 + 1
                edge.alpha *= 0.4
                if act != .shatter { stamp(inner, resolved, x: x, move: edge, scale: scale) }
                resolved.shading = .color(tint)

                // Speed and distance leave copies behind.
                let trails = act == .rush && age < 0.6 ? 3 : (animated && mood.emotion == .longing && active ? 2 : 0)
                if trails > 0 {
                    for k in 1...trails {
                        var copy = m
                        copy.x -= Double(k) * unit * (act == .rush ? 0.32 : 0.07)
                        copy.alpha *= 0.3 / Double(k)
                        stamp(inner, resolved, x: x, move: copy, scale: scale)
                    }
                }
                if act == .shatter, age > 0.25 {
                    halves(inner, resolved, glyph: glyph, x: x, move: m, scale: scale, open: smooth((age - 0.25) / 0.5), unit: unit)
                } else {
                    stamp(inner, resolved, x: x, move: m, scale: scale)
                }
            }
        }
        if wordAge >= 0 {
            // Glows are the costly part, so only the word being sung and the key word get one.
            if active || (isKey && plan.shot != .echo) {
                let radius: Double = (isKey ? 13.0 : 8.0) + 14.0 * pulse * mood.arousal
                var glowing = layer
                glowing.addFilter(.shadow(color: mood.emotion.color.opacity(isKey ? 0.85 : 0.55), radius: CGFloat(radius)))
                glowing.drawLayer { inner in paintLetters(inner) }
            } else {
                paintLetters(layer)
            }
        }
        for (i, glyph) in piece.glyphs.enumerated() where place.ghost > 0.01 && letterAge(i) < 0 {
            var resolved = glyph.text
            resolved.shading = .color(.white)
            stamp(ghost, resolved, x: Double((glyph.x - piece.width / 2) * scale), move: Move(), scale: scale)
        }
        if wordAge >= 0, let act { WordStage.particles(layer, act, width: Double(piece.width * scale), unit: unit, age: wordAge) }
    }

    private func stamp(_ context: GraphicsContext, _ text: GraphicsContext.ResolvedText, x: Double, move: Move, scale: CGFloat) {
        guard move.alpha > 0.01, move.scale > 0.01 else { return }
        var c = context
        c.opacity *= min(1, move.alpha)
        c.translateBy(x: CGFloat(x + move.x), y: CGFloat(move.y))
        c.rotate(by: .degrees(move.rotation))
        c.scaleBy(x: scale * CGFloat(move.scale), y: scale * CGFloat(move.scale))
        c.draw(text, at: .zero, anchor: .center)
    }

    /// A letter cut across the middle with its two halves sliding apart.
    private func halves(_ context: GraphicsContext, _ text: GraphicsContext.ResolvedText, glyph: Glyph, x: Double, move: Move, scale: CGFloat, open: Double, unit: Double) {
        for side in [-1.0, 1.0] {
            var c = context
            c.opacity *= min(1, max(0, move.alpha))
            c.translateBy(x: CGFloat(x + move.x + side * open * unit * 0.11), y: CGFloat(move.y + side * open * unit * 0.06))
            c.rotate(by: .degrees(move.rotation + side * open * 9))
            c.scaleBy(x: scale, y: scale)
            let w = glyph.size.width * 1.6, h = glyph.size.height
            var cut = Path()
            cut.move(to: CGPoint(x: -w / 2, y: h * 0.08))
            cut.addLine(to: CGPoint(x: w / 2, y: -h * 0.08))
            cut.addLine(to: CGPoint(x: w / 2, y: CGFloat(side) * h))
            cut.addLine(to: CGPoint(x: -w / 2, y: CGFloat(side) * h))
            cut.closeSubpath()
            c.clip(to: cut)
            c.draw(text, at: .zero, anchor: .center)
        }
    }

    // MARK: Movement

    private func smooth(_ x: Double) -> Double { WordStage.smooth(x) }
    private func out(_ x: Double) -> Double { WordStage.out(x) }
    /// Eases in past the target and settles back.
    private func pop(_ x: Double) -> Double { let c = min(1, max(0, x)) - 1; return 1 + 2.7 * c * c * c + 1.7 * c * c }
    private func random(_ a: Int, _ b: Int) -> Double { WordStage.random(a, b) }

    /// Movement of the word as one thing, for acts the letters don't perform one by one.
    private func wordMove(_ act: WordAct?, age: Double, unit: Double) -> WordPose {
        guard animated, let act else { return WordPose() }
        switch act {
        case .fall, .rise, .burn, .drip, .shatter, .rush, .shiver, .float, .freeze, .spin, .vanish: return WordPose()
        default: return WordStage.pose(act, age: age, t: t, u: unit, pulse: pulse)
        }
    }

    /// Movement of one letter: how it arrives and lives in this feeling, then what its word makes it do.
    private func move(letter i: Int, of count: Int, word: Int, act: WordAct?, age: Double, unit: Double, isKey: Bool) -> Move {
        var m = Move()
        guard animated else { return m }
        let n = Double(i)
        let r = random(i, word)
        let force = 0.5 + mood.arousal

        switch mood.emotion {
        case .joy:
            m.scale = max(0, pop(age / 0.42))
            let bob: Double = sin(t * 4 + n * 0.6 + Double(word))
            m.y = (1 - out(age / 0.35)) * unit * 0.45 + bob * unit * 0.035 * force
            m.rotation = sin(t * 3 + n + Double(word)) * 2.5
        case .love:
            m.alpha = out(age / 0.2)
            m.scale = 0.7 + 0.3 * out(age / 0.6) + 0.06 * pulse
            m.y = sin(t * 1.5 + n * 0.3) * unit * 0.02
        case .sadness:
            let droop = smooth((age - 1.1) / 2.6)
            m.alpha = out(age / 0.25) * (1 - 0.3 * droop)
            m.y = -(1 - out(age / 1.1)) * unit * 0.25 + droop * unit * (0.04 + 0.16 * r)
            m.rotation = droop * (r - 0.5) * 18
        case .anger:
            let hit = 1 - min(1, age / 0.11)
            let shake = (exp(-age * 3) + 0.2 + 0.7 * pulse) * force
            m.scale = 1 + hit * hit * 1.5
            m.x = sin(t * 57 + n * 9) * unit * 0.016 * shake
            m.y = cos(t * 63 + n * 7) * unit * 0.014 * shake
            m.rotation = sin(t * 47 + n * 5) * 1.6 * shake
        case .calm:
            m.alpha = out(age / 0.28)
            let swell: Double = sin(t * 1.1 + n * 0.38 + Double(word))
            m.y = (1 - out(age / 1.2)) * unit * 0.15 + swell * unit * 0.045
        case .longing:
            let apart = smooth((age - 0.7) / 3.5)
            m.alpha = out(age / 0.25) * (1 - 0.35 * apart)
            m.x = apart * (n - Double(count - 1) / 2) * unit * 0.055
            m.y = sin(t * 0.8 + n * 0.3) * unit * 0.02
        case .hype:
            let hit = 1 - min(1, age / 0.13)
            m.scale = 1 + hit * hit * 0.9 + 0.1 * pulse * force
            let jump: Double = i % 2 == 0 ? 1.0 : 0.3
            let tilt: Double = word % 2 == 0 ? 3.0 : -3.0
            m.y = -pulse * unit * 0.06 * jump * force
            m.rotation = tilt * pulse
        }

        guard let act else { return m }
        switch act {
        case .fall:
            m.y += smooth((age - 0.2) / 1.1) * unit * (0.12 + 0.28 * r)
            m.rotation += smooth((age - 0.2) / 1.1) * (r - 0.5) * 50
        case .rise:
            let climb: Double = n / Double(max(1, count - 1))
            m.y -= smooth(age / 1.4) * unit * (0.05 + 0.22 * climb)
        case .burn:
            m.y += sin(t * 17 + n * 2.1) * unit * 0.012
            m.alpha *= 0.82 + 0.18 * sin(t * 23 + n * 3.7)
        case .drip:
            m.y += smooth((age - 0.3) / 2) * unit * 0.1 * r
        case .rush:
            m.x -= (1 - out(age / 0.4)) * unit * 3
        case .shiver:
            m.x += sin(t * 74 + n * 3) * unit * 0.012
        case .float:
            let hover: Double = sin(t * 1.6 + n * 0.5)
            m.y += hover * unit * 0.05 - smooth(age / 2) * unit * 0.12
        case .freeze:
            // Everything around it keeps moving; this word stands still.
            m = Move()
        case .spin:
            m.rotation += (1 - out(age / 0.9)) * -360
        case .vanish:
            let away = smooth((age - 0.5 - r * 0.6) / 1.1)
            m.alpha *= 1 - 0.82 * away
            m.y -= away * unit * 0.14
            m.x += away * unit * 0.1 * r
        case .shatter:
            // The letters crack in half (see `halves`), then come loose and drop by different amounts.
            let loose = smooth((age - 0.35) / 0.9)
            m.y += loose * unit * 0.4 * r
            m.x += loose * (r - 0.5) * unit * 0.12
            m.rotation += loose * (r - 0.5) * 70
        default:
            break   // moves as a whole word (see `wordMove`)
        }
        return m
    }
}
