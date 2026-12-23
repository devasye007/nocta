import AppKit
import SwiftUI

enum CoverMode: String, CaseIterable, Identifiable {
    case original = "Original", microdots = "Microdots", codestyle = "Codestyle", headliner = "Headliner", stitch = "Stitch", scene = "Scene"
    var id: String { rawValue }
}

/// The cover as a small grid of colours, plus the one before it while they change over. A plain value, so the covers can be drawn
/// on a background thread and never hold up the lyrics.
struct CoverGrid: Sendable {
    var pixels: [UInt8] = []
    var previous: [UInt8] = []
    var morphStart: Date?

    private static func ss(_ x: Double) -> Double {
        let c = min(1, max(0, x))
        return c * c * (3 - 2 * c)
    }

    /// The colour of one cell. For a few seconds after a song change it is still turning from the old cover into the new one,
    /// sweeping left to right with a little randomness, and `activity` says how mid-change that cell is (0 to 1 and back).
    func cell(_ c: Int, _ r: Int, at date: Date) -> (red: Double, green: Double, blue: Double, activity: Double)? {
        let cols = CoverLoader.cols, rows = CoverLoader.rows
        let i = (r * cols + c) * 4
        guard pixels.count == cols * rows * 4 else { return nil }
        var red = Double(pixels[i]) / 255, green = Double(pixels[i + 1]) / 255, blue = Double(pixels[i + 2]) / 255
        var activity = 0.0
        if let start = morphStart, previous.count == pixels.count {
            let e = date.timeIntervalSince(start)
            if e < 3.4 {
                let delay = Double(c) / Double(cols) * 0.9 + CoverLoader.hash(i) * 0.5
                let local = Self.ss((e - delay) / 1.1)
                let oldR = Double(previous[i]) / 255, oldG = Double(previous[i + 1]) / 255, oldB = Double(previous[i + 2]) / 255
                red = oldR + (red - oldR) * local
                green = oldG + (green - oldG) * local
                blue = oldB + (blue - oldB) * local
                activity = sin(local * .pi)
            }
        }
        return (red, green, blue, activity)
    }
}

/// Loads the cover once and samples it into a small grid of colours for the Microdots and Codestyle looks.
@MainActor
final class CoverLoader: ObservableObject {
    nonisolated static let cols = 96
    nonisolated static let rows = 54
    @Published private(set) var image: NSImage?
    /// A tiny copy of the cover. Stretched over the screen it looks blurred, without the cost of blurring every frame.
    @Published private(set) var soft: NSImage?
    @Published private(set) var grid = CoverGrid()

    nonisolated static func hash(_ i: Int) -> Double {
        let x = sin(Double(i) * 12.9898) * 43758.5453
        return x - floor(x)
    }

    private var url: URL?

    func load(_ new: URL?) {
        guard new != url else { return }
        url = new
        guard let new else { image = nil; soft = nil; grid = CoverGrid(); return }
        Task {
            guard let (data, _) = try? await URLSession.shared.data(from: new), let loaded = NSImage(data: data), self.url == new else { return }
            self.image = loaded
            if let cg = loaded.cgImage(forProposedRect: nil, context: nil, hints: nil) {
                let before = self.grid.pixels
                self.grid = CoverGrid(pixels: Self.sample(cg), previous: before, morphStart: before.isEmpty ? nil : Date())
                self.soft = Self.shrink(cg)
            }
        }
    }

    private static func shrink(_ cg: CGImage) -> NSImage? {
        let side = 28
        guard let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        context.interpolationQuality = .high
        context.draw(cg, in: CGRect(x: 0, y: 0, width: side, height: side))
        return context.makeImage().map { NSImage(cgImage: $0, size: NSSize(width: side, height: side)) }
    }

    private static func sample(_ cg: CGImage) -> [UInt8] {
        var buffer = [UInt8](repeating: 0, count: cols * rows * 4)
        let space = CGColorSpaceCreateDeviceRGB()
        buffer.withUnsafeMutableBytes { pointer in
            guard let context = CGContext(data: pointer.baseAddress, width: cols, height: rows, bitsPerComponent: 8, bytesPerRow: cols * 4,
                                          space: space, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            context.interpolationQuality = .medium
            let iw = Double(cg.width), ih = Double(cg.height)
            let scale = max(Double(cols) / iw, Double(rows) / ih)
            let dw = iw * scale, dh = ih * scale
            context.draw(cg, in: CGRect(x: (Double(cols) - dw) / 2, y: (Double(rows) - dh) / 2, width: dw, height: dh))
        }
        return buffer
    }
}

/// The cover filling the screen and moving slowly, so every album gets motion artwork, not only the few Apple animates.
struct MotionArtwork: View {
    @ObservedObject var cover: CoverLoader
    let track: DemoTrack
    let beat: BeatEngine?

    private var colors: [Color] {
        let list = track.artworkColors.map { Color(hex: $0) }
        return list.count >= 2 ? list : [Color(hex: "#A98BFF"), Color(hex: "#2A2450")]
    }

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let pulse = beat?.pulse(atWall: t) ?? 0
                let w = geo.size.width, h = geo.size.height
                ZStack {
                    if let image = cover.image {
                        Image(nsImage: image).resizable().scaledToFill().frame(width: w, height: h)
                            .scaleEffect(1.16 + 0.04 * sin(t * 0.13) + 0.012 * pulse)
                            .offset(x: 36 * sin(t * 0.11), y: 24 * cos(t * 0.09))
                            .rotationEffect(.degrees(1.1 * sin(t * 0.07)))
                        Image(nsImage: cover.soft ?? image).resizable().interpolation(.high).scaledToFill().frame(width: w, height: h)
                            .scaleEffect(1.4).offset(x: -52 * sin(t * 0.08), y: 34 * sin(t * 0.12))
                            .opacity(0.45).blendMode(.screen)
                    } else {
                        ZStack {
                            colors[0].opacity(0.5)
                            Circle().fill(colors[1].opacity(0.7)).frame(width: w * 0.7).offset(x: w * 0.2 * sin(t * 0.15), y: h * 0.15 * cos(t * 0.12))
                            Circle().fill(colors[0].opacity(0.8)).frame(width: w * 0.5).offset(x: -w * 0.25 * cos(t * 0.1), y: -h * 0.2 * sin(t * 0.14))
                        }.blur(radius: 80)
                    }
                    LinearGradient(colors: [.clear, Color.white.opacity(0.07), .clear], startPoint: .leading, endPoint: .trailing)
                        .frame(width: w * 0.5).rotationEffect(.degrees(18))
                        .offset(x: (t * 70).truncatingRemainder(dividingBy: w * 1.6) - w * 0.8)
                }
                .frame(width: w, height: h).clipped()
            }
        }
    }
}

/// The cover turned into a field of tiny coloured dots that swell with the music, and scatter and re-form into the next cover.
struct CoverDotsView: View {
    @ObservedObject var cover: CoverLoader
    let beat: BeatEngine?

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            let grid = cover.grid
            let pulse = beat?.pulse(atWall: timeline.date.timeIntervalSinceReferenceDate) ?? 0
            Canvas(rendersAsynchronously: true) { context, size in
                let cols = CoverLoader.cols, rows = CoverLoader.rows
                let t = timeline.date.timeIntervalSinceReferenceDate
                let cw = Double(size.width) / Double(cols), ch = Double(size.height) / Double(rows)
                for r in 0..<rows {
                    for c in 0..<cols {
                        guard let cell = grid.cell(c, r, at: timeline.date) else { return }
                        let lum = 0.299 * cell.red + 0.587 * cell.green + 0.114 * cell.blue
                        let wobble = sin(t * 1.4 + Double(c) * 0.35 + Double(r) * 0.27)
                        let radius = min(cw, ch) * 0.52 * (0.22 + 0.78 * lum) * (1 + 0.16 * wobble + 0.4 * pulse + 0.7 * cell.activity)
                        let scatter = cell.activity * cw * 1.4
                        let x = (Double(c) + 0.5) * cw + wobble * cw * 0.12 + sin(t * 7 + Double(r * 31 + c)) * scatter
                        let y = (Double(r) + 0.5) * ch + wobble * ch * 0.1 + cos(t * 6 + Double(c * 17 + r)) * scatter
                        context.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                                     with: .color(Color(red: cell.red, green: cell.green, blue: cell.blue)))
                    }
                }
            }
        }
    }
}

/// The cover written out in monospaced characters in its own colours; on a song change the code churns and turns into the next cover.
struct CoverCodeView: View {
    @ObservedObject var cover: CoverLoader
    let beat: BeatEngine?
    private let ramp: [String] = [".", ":", "=", "+", "*", "#", "%", "@"]
    private let code: [String] = ["{", "}", "<", "/>", ";", "01", "()", "=>", "[]", "&&", "!=", "$"]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 14.0)) { timeline in
            let grid = cover.grid
            let pulse = beat?.pulse(atWall: timeline.date.timeIntervalSinceReferenceDate) ?? 0
            Canvas(rendersAsynchronously: true) { context, size in
                let cols = CoverLoader.cols, rows = CoverLoader.rows
                let t = timeline.date.timeIntervalSinceReferenceDate
                let cw = Double(size.width) / Double(cols), ch = Double(size.height) / Double(rows)
                let fontSize = ch * 0.95
                var glyphs: [String: GraphicsContext.ResolvedText] = [:]
                for symbol in ramp + code {
                    glyphs[symbol] = context.resolve(Text(symbol).font(.system(size: fontSize, weight: .medium, design: .monospaced)))
                }
                for r in 0..<rows {
                    for c in 0..<cols {
                        guard let cell = grid.cell(c, r, at: timeline.date) else { return }
                        let lum = 0.299 * cell.red + 0.587 * cell.green + 0.114 * cell.blue
                        guard lum > 0.08 || cell.activity > 0.05 else { continue }
                        let h = CoverLoader.hash(r * 131 + c * 17)
                        let symbol: String
                        if cell.activity > 0.05 {
                            symbol = (ramp + code)[Int(h * 100 + t * 22) % (ramp.count + code.count)]
                        } else if Int(t * 2 + h * 8) % 6 == 0 && h > 0.5 {
                            symbol = code[Int(h * 100) % code.count]
                        } else {
                            symbol = ramp[min(ramp.count - 1, Int(lum * Double(ramp.count)))]
                        }
                        guard var glyph = glyphs[symbol] else { continue }
                        let glow = 0.4 * cell.activity
                        glyph.shading = .color(Color(red: min(1, cell.red + glow), green: min(1, cell.green + glow), blue: min(1, cell.blue + glow))
                            .opacity(min(1, 0.55 + 0.45 * lum + 0.3 * pulse + 0.3 * cell.activity)))
                        context.draw(glyph, at: CGPoint(x: (Double(c) + 0.5) * cw, y: (Double(r) + 0.5) * ch), anchor: .center)
                    }
                }
            }
        }
    }
}

/// The cover under huge, slowly sliding headlines of the song title.
struct CoverHeadlinerView: View {
    @ObservedObject var cover: CoverLoader
    let track: DemoTrack
    let beat: BeatEngine?

    var body: some View {
        GeometryReader { geo in
            ZStack {
                MotionArtwork(cover: cover, track: track, beat: beat)
                Color.black.opacity(0.35)
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    let pulse = beat?.pulse(atWall: t) ?? 0
                    let rows = 5
                    let rowHeight = geo.size.height / Double(rows)
                    let size = rowHeight * 0.92
                    let text = track.title.uppercased() + "   "
                    let unit = Double(text.count) * size * 0.62
                    VStack(spacing: 0) {
                        ForEach(0..<rows, id: \.self) { r in
                            let direction: Double = r % 2 == 0 ? 1 : -1
                            let shift = (t * (30 + Double(r) * 7) * direction).truncatingRemainder(dividingBy: unit)
                            HStack(spacing: 0) {
                                ForEach(0..<8, id: \.self) { _ in
                                    Text(text).font(.system(size: size, weight: .black)).fixedSize()
                                }
                            }
                            .frame(width: geo.size.width, height: rowHeight, alignment: .leading)
                            .offset(x: shift - unit)
                            .foregroundStyle(Color.white.opacity(r == rows / 2 ? 0.22 + 0.1 * pulse : 0.1))
                            .clipped()
                        }
                    }
                }
                VStack {
                    Spacer()
                    Text(track.artist).font(.system(size: 22, weight: .semibold)).foregroundStyle(Color.white.opacity(0.55))
                        .padding(.bottom, geo.size.height * 0.3)
                }
            }
        }
    }
}

/// The cover embroidered in cross-stitch: thousands of tiny thread crosses, each about the size of a letter.
struct CoverStitchView: View {
    @ObservedObject var cover: CoverLoader
    let track: DemoTrack
    let beat: BeatEngine?

    var body: some View {
        ZStack {
            Color(red: 0.08, green: 0.075, blue: 0.07)
            TimelineView(.animation(minimumInterval: 1.0 / 15.0)) { timeline in
                let grid = cover.grid
                let pulse = beat?.pulse(atWall: timeline.date.timeIntervalSinceReferenceDate) ?? 0
                Canvas(rendersAsynchronously: true) { context, size in
                    let cols = CoverLoader.cols, rows = CoverLoader.rows
                    let cw = Double(size.width) / Double(cols), ch = Double(size.height) / Double(rows)
                    let inset = 0.2
                    let thread = min(cw, ch) * 0.25
                    for r in 0..<rows {
                        for c in 0..<cols {
                            guard let cell = grid.cell(c, r, at: timeline.date) else { return }
                            let h = CoverLoader.hash(r * 97 + c * 13)
                            let shade = 0.88 + 0.2 * h + 0.25 * cell.activity + 0.1 * pulse
                            let x0 = Double(c) * cw, y0 = Double(r) * ch
                            let lift = cell.activity * ch * 0.35 * (h - 0.5)
                            var cross = Path()
                            cross.move(to: CGPoint(x: x0 + cw * inset, y: y0 + ch * inset + lift))
                            cross.addLine(to: CGPoint(x: x0 + cw * (1 - inset), y: y0 + ch * (1 - inset) + lift))
                            cross.move(to: CGPoint(x: x0 + cw * (1 - inset), y: y0 + ch * inset + lift))
                            cross.addLine(to: CGPoint(x: x0 + cw * inset, y: y0 + ch * (1 - inset) + lift))
                            context.stroke(cross, with: .color(Color(red: min(1, cell.red * shade), green: min(1, cell.green * shade), blue: min(1, cell.blue * shade))),
                                           style: StrokeStyle(lineWidth: thread, lineCap: .round))
                        }
                    }
                }
            }
        }
    }
}
