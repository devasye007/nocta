import AppKit
import SwiftUI

enum CoverMode: String, CaseIterable, Identifiable {
    case original = "Original", microdots = "Microdots", codestyle = "Codestyle", headliner = "Headliner", stitch = "Stitch", scene = "Scene"
    var id: String { rawValue }
}

/// Loads the cover once and samples it into a small grid of colours for the Microdots and Codestyle looks.
@MainActor
final class CoverLoader: ObservableObject {
    static let cols = 96
    static let rows = 54
    @Published private(set) var image: NSImage?
    @Published private(set) var pixels: [UInt8] = []
    private var url: URL?

    func load(_ new: URL?) {
        guard new != url else { return }
        url = new
        guard let new else { image = nil; pixels = []; return }
        Task {
            guard let (data, _) = try? await URLSession.shared.data(from: new), let loaded = NSImage(data: data), self.url == new else { return }
            self.image = loaded
            if let cg = loaded.cgImage(forProposedRect: nil, context: nil, hints: nil) { self.pixels = Self.sample(cg) }
        }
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
    let pulse: Double

    private var colors: [Color] {
        let list = track.artworkColors.map { Color(hex: $0) }
        return list.count >= 2 ? list : [Color(hex: "#A98BFF"), Color(hex: "#2A2450")]
    }

    var body: some View {
        GeometryReader { geo in
            TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let w = geo.size.width, h = geo.size.height
                ZStack {
                    if let image = cover.image {
                        Image(nsImage: image).resizable().scaledToFill().frame(width: w, height: h)
                            .scaleEffect(1.16 + 0.04 * sin(t * 0.13) + 0.012 * pulse)
                            .offset(x: 36 * sin(t * 0.11), y: 24 * cos(t * 0.09))
                            .rotationEffect(.degrees(1.1 * sin(t * 0.07)))
                        Image(nsImage: image).resizable().scaledToFill().frame(width: w, height: h)
                            .scaleEffect(1.4).offset(x: -52 * sin(t * 0.08), y: 34 * sin(t * 0.12))
                            .blur(radius: 30).opacity(0.45).blendMode(.screen)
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

/// The cover turned into a field of tiny coloured dots that swell with the music.
struct CoverDotsView: View {
    @ObservedObject var cover: CoverLoader
    let pulse: Double

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
            Canvas { context, size in
                let cols = CoverLoader.cols, rows = CoverLoader.rows
                let px = cover.pixels
                guard px.count == cols * rows * 4 else { return }
                let t = timeline.date.timeIntervalSinceReferenceDate
                let cw = Double(size.width) / Double(cols), ch = Double(size.height) / Double(rows)
                for r in 0..<rows {
                    for c in 0..<cols {
                        let i = (r * cols + c) * 4
                        let red = Double(px[i]) / 255, green = Double(px[i + 1]) / 255, blue = Double(px[i + 2]) / 255
                        let lum = 0.299 * red + 0.587 * green + 0.114 * blue
                        let wobble = sin(t * 1.4 + Double(c) * 0.35 + Double(r) * 0.27)
                        let radius = min(cw, ch) * 0.52 * (0.22 + 0.78 * lum) * (1 + 0.16 * wobble + 0.4 * pulse)
                        let x = (Double(c) + 0.5) * cw + wobble * cw * 0.12
                        let y = (Double(r) + 0.5) * ch + wobble * ch * 0.1
                        context.fill(Path(ellipseIn: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2)),
                                     with: .color(Color(red: red, green: green, blue: blue)))
                    }
                }
            }
        }
    }
}

/// The cover written out in monospaced characters, in the cover's own colours.
struct CoverCodeView: View {
    @ObservedObject var cover: CoverLoader
    let pulse: Double
    private let ramp: [String] = [".", ":", "=", "+", "*", "#", "%", "@"]
    private let code: [String] = ["{", "}", "<", "/>", ";", "01", "()", "=>"]

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 12.0)) { timeline in
            Canvas { context, size in
                let cols = CoverLoader.cols, rows = CoverLoader.rows
                let px = cover.pixels
                guard px.count == cols * rows * 4 else { return }
                let t = timeline.date.timeIntervalSinceReferenceDate
                let cw = Double(size.width) / Double(cols), ch = Double(size.height) / Double(rows)
                let fontSize = ch * 0.95
                var glyphs: [String: GraphicsContext.ResolvedText] = [:]
                for symbol in ramp + code {
                    glyphs[symbol] = context.resolve(Text(symbol).font(.system(size: fontSize, weight: .medium, design: .monospaced)))
                }
                for r in 0..<rows {
                    for c in 0..<cols {
                        let i = (r * cols + c) * 4
                        let red = Double(px[i]) / 255, green = Double(px[i + 1]) / 255, blue = Double(px[i + 2]) / 255
                        let lum = 0.299 * red + 0.587 * green + 0.114 * blue
                        guard lum > 0.08 else { continue }
                        let noise = sin(Double(r * 131 + c * 17) * 12.9898) * 43758.5453
                        let hash = noise - floor(noise)
                        let flicker = Int(t * 2 + hash * 8) % 6 == 0
                        let symbol: String
                        if flicker && hash > 0.5 { symbol = code[Int(hash * 100) % code.count] }
                        else { symbol = ramp[min(ramp.count - 1, Int(lum * Double(ramp.count)))] }
                        guard var glyph = glyphs[symbol] else { continue }
                        glyph.shading = .color(Color(red: red, green: green, blue: blue).opacity(min(1, 0.55 + 0.45 * lum + 0.3 * pulse)))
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
    let pulse: Double

    var body: some View {
        GeometryReader { geo in
            ZStack {
                MotionArtwork(cover: cover, track: track, pulse: pulse)
                Color.black.opacity(0.35)
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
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

/// The cover cut into patchwork tiles, each held in place with dashed stitching.
struct CoverStitchView: View {
    @ObservedObject var cover: CoverLoader
    let track: DemoTrack
    let pulse: Double

    var body: some View {
        GeometryReader { geo in
            let cols = 6, rows = 4
            let tw = geo.size.width / Double(cols), th = geo.size.height / Double(rows)
            TimelineView(.animation(minimumInterval: 1.0 / 20.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                ZStack {
                    Color.black
                    ForEach(0..<(cols * rows), id: \.self) { i in
                        let c = i % cols, r = i / cols
                        let phase = t * 0.5 + Double(i) * 0.7
                        tile(c: c, r: r, size: geo.size, tw: tw, th: th, phase: phase, i: i)
                            .position(x: (Double(c) + 0.5) * tw, y: (Double(r) + 0.5) * th)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func tile(c: Int, r: Int, size: CGSize, tw: Double, th: Double, phase: Double, i: Int) -> some View {
        let lift = 1 + 0.025 * sin(phase) + (i % 2 == 0 ? 0.03 * pulse : 0)
        ZStack {
            if let image = cover.image {
                Image(nsImage: image).resizable().scaledToFill().frame(width: size.width, height: size.height)
                    .offset(x: size.width / 2 - (Double(c) + 0.5) * tw, y: size.height / 2 - (Double(r) + 0.5) * th)
                    .scaleEffect(1.0 + 0.03 * sin(phase * 0.7))
            } else {
                Color(white: 0.15 + 0.05 * Double(i % 3))
            }
        }
        .frame(width: tw - 8, height: th - 8)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 7, style: .continuous).inset(by: 6)
            .stroke(Color.white.opacity(0.6), style: StrokeStyle(lineWidth: 1.2, dash: [5, 4])))
        .shadow(color: .black.opacity(0.5), radius: 5, y: 2)
        .scaleEffect(lift)
        .rotationEffect(.degrees(0.8 * sin(phase * 0.6)))
    }
}
