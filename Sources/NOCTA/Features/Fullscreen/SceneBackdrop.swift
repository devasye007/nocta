import AppKit
import MetalKit
import SwiftUI

/// Compiles the pictures behind the lyrics once, in the background, for the whole app.
@MainActor
final class SceneEngine: ObservableObject {
    enum State { case idle, loading, ready, failed }
    static let shared = SceneEngine()

    @Published private(set) var state: State = .idle
    @Published private(set) var coverState: State = .idle
    let device = MTLCreateSystemDefaultDevice()
    private(set) var queue: MTLCommandQueue?
    private(set) var pipeline: MTLRenderPipelineState?
    private(set) var coverPipeline: MTLRenderPipelineState?

    func start() {
        guard state == .idle else { return }
        guard let device, let queue = device.makeCommandQueue() else { state = .failed; coverState = .failed; return }
        self.queue = queue
        state = .loading
        coverState = .loading
        Task.detached(priority: .userInitiated) {
            // The covers are small and ready almost at once; the scenes take a moment longer.
            let covers = SceneEngine.build(CoverShaders.source, on: device)
            await MainActor.run {
                self.coverPipeline = covers
                self.coverState = covers == nil ? .failed : .ready
            }
            let scenes = SceneEngine.build(SceneShaders.source, on: device)
            await MainActor.run {
                self.pipeline = scenes
                self.state = scenes == nil ? .failed : .ready
            }
        }
    }

    /// A plain (not async) function on purpose: inside a Task, Swift would choose Metal's async versions of these calls.
    nonisolated private static func build(_ source: String, on device: MTLDevice) -> MTLRenderPipelineState? {
        do {
            let library = try device.makeLibrary(source: source, options: nil)
            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = library.makeFunction(name: "noctaScreen")
            descriptor.fragmentFunction = library.makeFunction(name: "main_")
            descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            return try device.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            print("NOCTA picture could not be built: \(error)")
            return nil
        }
    }
}

/// Draws one full-screen picture on the graphics chip, 30 times a second. It is drawn smaller than the screen when needed, and its
/// size follows how long each frame really takes, so the lyrics always get the time they need.
class PictureRenderer: NSObject, MTKViewDelegate {
    var beat: BeatEngine?
    let pipeline: MTLRenderPipelineState
    let queue: MTLCommandQueue
    private var scale: CGFloat
    private let largest: CGFloat
    private var frameTime = 0.0
    private var lastResize = 0.0

    init(pipeline: MTLRenderPipelineState, queue: MTLCommandQueue, scale: CGFloat, largest: CGFloat) {
        self.pipeline = pipeline
        self.queue = queue
        self.scale = scale
        self.largest = largest
    }

    /// Hands the picture its values. `frame` is width, height, time and beat.
    func encode(_ encoder: MTLRenderCommandEncoder, frame: SIMD4<Float>, now: Double) {}

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard view.bounds.width > 10 else { return }
        let now = CACurrentMediaTime()
        fit(view, now: now)
        guard let pass = view.currentRenderPassDescriptor, let drawable = view.currentDrawable,
              let buffer = queue.makeCommandBuffer(), let encoder = buffer.makeRenderCommandEncoder(descriptor: pass) else { return }
        let pulse = beat?.pulse(atWall: Date.timeIntervalSinceReferenceDate) ?? 0
        let frame = SIMD4<Float>(Float(view.drawableSize.width), Float(view.drawableSize.height), Float(now.truncatingRemainder(dividingBy: 3600)), Float(pulse))
        encoder.setRenderPipelineState(pipeline)
        encode(encoder, frame: frame, now: now)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
        buffer.present(drawable)
        buffer.addCompletedHandler { [weak self] done in
            let spent = done.gpuEndTime - done.gpuStartTime
            DispatchQueue.main.async { self?.note(spent) }
        }
        buffer.commit()
    }

    private func note(_ spent: Double) {
        guard spent > 0, spent < 1 else { return }
        frameTime = frameTime == 0 ? spent : frameTime * 0.9 + spent * 0.1
    }

    /// Aims for about 6 ms a frame.
    private func fit(_ view: MTKView, now: Double) {
        if now - lastResize > 1.2, frameTime > 0 {
            var next = scale
            if frameTime > 0.008 { next = max(0.28, scale * 0.82) } else if frameTime < 0.0035 { next = min(largest, scale * 1.12) }
            if next != scale { scale = next; frameTime = 0 }
            lastResize = now
        }
        let size = CGSize(width: max(64, (view.bounds.width * scale).rounded()), height: max(64, (view.bounds.height * scale).rounded()))
        if view.drawableSize != size { view.drawableSize = size }
    }

    func makeView() -> MTKView {
        let view = MTKView(frame: .zero, device: queue.device)
        view.colorPixelFormat = .bgra8Unorm
        view.framebufferOnly = true
        view.autoResizeDrawable = false
        view.preferredFramesPerSecond = 30
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        view.layer?.isOpaque = true
        view.delegate = self
        return view
    }
}

/// The scene of the current line, melting into the next one.
final class SceneRenderer: PictureRenderer {
    var target = 0
    private var from = 0
    private var to = 0
    private var blendStart: Double?
    private var started = false

    override func encode(_ encoder: MTLRenderCommandEncoder, frame: SIMD4<Float>, now: Double) {
        if !started { from = target; to = target; started = true }
        var blend = 0.0
        if let start = blendStart {
            let k = min(1, (now - start) / 1.8)
            blend = k * k * (3 - 2 * k)
            if k >= 1 { from = to; blendStart = nil; blend = 0 }
        }
        if blendStart == nil, target != from { to = target; blendStart = now }
        var values: [SIMD4<Float>] = [frame, SIMD4<Float>(Float(from), Float(to), Float(blend), 0.5)]
        encoder.setFragmentBytes(&values, length: MemoryLayout<SIMD4<Float>>.stride * 2, index: 0)
    }
}

struct SceneBackdrop: NSViewRepresentable {
    let scene: Int
    let beat: BeatEngine?
    let pipeline: MTLRenderPipelineState
    let queue: MTLCommandQueue

    func makeCoordinator() -> SceneRenderer { SceneRenderer(pipeline: pipeline, queue: queue, scale: 0.55, largest: 0.9) }

    func makeNSView(context: Context) -> MTKView {
        context.coordinator.target = scene
        context.coordinator.beat = beat
        return context.coordinator.makeView()
    }

    func updateNSView(_ view: MTKView, context: Context) {
        context.coordinator.target = scene
        context.coordinator.beat = beat
    }
}

/// The album cover: filling the screen, or as dots, code or cross-stitch. On a song change the old cover turns into the new one.
final class CoverRenderer: PictureRenderer {
    var look = 0
    var tones: (SIMD4<Float>, SIMD4<Float>) = (SIMD4<Float>(0.6, 0.5, 1, 1), SIMD4<Float>(0.2, 0.15, 0.3, 1))
    private var image: NSImage?
    private var old: MTLTexture?
    private var fresh: MTLTexture?
    private var changed = -100.0
    private lazy var blank: MTLTexture? = {
        let texture = queue.device.makeTexture(descriptor: MTLTextureDescriptor.texture2DDescriptor(pixelFormat: .rgba8Unorm, width: 1, height: 1, mipmapped: false))
        texture?.replace(region: MTLRegionMake2D(0, 0, 1, 1), mipmapLevel: 0, withBytes: [UInt8](repeating: 0, count: 4), bytesPerRow: 4)
        return texture
    }()
    private lazy var glyphs: MTLTexture? = drawGlyphs().flatMap { load($0) }
    private lazy var sampler: MTLSamplerState? = {
        let descriptor = MTLSamplerDescriptor()
        descriptor.minFilter = .linear
        descriptor.magFilter = .linear
        descriptor.mipFilter = .linear
        descriptor.sAddressMode = .mirrorRepeat
        descriptor.tAddressMode = .mirrorRepeat
        return queue.device.makeSamplerState(descriptor: descriptor)
    }()

    func show(_ next: NSImage?) {
        guard next !== image else { return }
        let first = image == nil && fresh == nil
        image = next
        old = fresh
        fresh = next?.cgImage(forProposedRect: nil, context: nil, hints: nil).flatMap { load($0) }
        changed = first ? -100 : CACurrentMediaTime()
    }

    private func load(_ picture: CGImage) -> MTLTexture? {
        try? MTKTextureLoader(device: queue.device).newTexture(cgImage: picture, options: [.generateMipmaps: true, .SRGB: false])
    }

    /// Every character of the Codestyle look in one strip, in the order the shader expects.
    private func drawGlyphs() -> CGImage? {
        let marks = [".", ":", "=", "+", "*", "#", "%", "@", "{", "}", "<", "/>", ";", "01", "()", "=>", "[]", "&&", "!=", "$"]
        let side = 64
        guard let context = CGContext(data: nil, width: marks.count * side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
        for (index, mark) in marks.enumerated() {
            let text = NSAttributedString(string: mark, attributes: [
                .font: NSFont.monospacedSystemFont(ofSize: mark.count > 1 ? 44 : 60, weight: .semibold), .foregroundColor: NSColor.white
            ])
            let size = text.size()
            text.draw(at: NSPoint(x: CGFloat(index * side) + (CGFloat(side) - size.width) / 2, y: (CGFloat(side) - size.height) / 2))
        }
        NSGraphicsContext.restoreGraphicsState()
        return context.makeImage()
    }

    override func encode(_ encoder: MTLRenderCommandEncoder, frame: SIMD4<Float>, now: Double) {
        let state = SIMD4<Float>(Float(min(1000, now - changed)), Float(look), old == nil ? 0 : 1, fresh == nil ? 0 : 1)
        var values: [SIMD4<Float>] = [frame, state, tones.0, tones.1]
        encoder.setFragmentBytes(&values, length: MemoryLayout<SIMD4<Float>>.stride * 4, index: 0)
        encoder.setFragmentTexture(old ?? blank, index: 0)
        encoder.setFragmentTexture(fresh ?? blank, index: 1)
        encoder.setFragmentTexture(glyphs ?? blank, index: 2)
        encoder.setFragmentSamplerState(sampler, index: 0)
    }
}

struct CoverBackdrop: NSViewRepresentable {
    let mode: CoverMode
    @ObservedObject var cover: CoverLoader
    let tones: [String]
    let beat: BeatEngine?
    let pipeline: MTLRenderPipelineState
    let queue: MTLCommandQueue

    func makeCoordinator() -> CoverRenderer { CoverRenderer(pipeline: pipeline, queue: queue, scale: 1, largest: 1.4) }

    private func update(_ renderer: CoverRenderer) {
        switch mode {
        case .microdots: renderer.look = 1
        case .codestyle: renderer.look = 2
        case .headliner: renderer.look = 3
        case .stitch: renderer.look = 4
        case .original, .scene: renderer.look = 0
        }
        renderer.beat = beat
        func tone(_ hex: String) -> SIMD4<Float> {
            let color = NSColor(Color(hex: hex)).usingColorSpace(.sRGB) ?? .gray
            return SIMD4<Float>(Float(color.redComponent), Float(color.greenComponent), Float(color.blueComponent), 1)
        }
        if let first = tones.first { renderer.tones = (tone(first), tone(tones.count > 1 ? tones[1] : first)) }
        renderer.show(cover.image)
    }

    func makeNSView(context: Context) -> MTKView {
        update(context.coordinator)
        return context.coordinator.makeView()
    }

    func updateNSView(_ view: MTKView, context: Context) { update(context.coordinator) }
}

/// Huge headlines of the song title sliding slowly across the Headliner cover. Each row is laid out once and then only moved.
struct HeadlineRows: View {
    let title: String

    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                ForEach(0..<5, id: \.self) { row in
                    HeadlineRow(text: title.uppercased() + "   ", size: geo.size.height / 5 * 0.92, width: geo.size.width,
                                speed: 30 + Double(row) * 7, backwards: row % 2 == 1)
                        .frame(width: geo.size.width, height: geo.size.height / 5, alignment: .leading)
                        .opacity(row == 2 ? 0.26 : 0.1)
                        .clipped()
                }
            }
        }
        .id(title)
    }
}

private struct HeadlineRow: View {
    let text: String
    let size: CGFloat
    let width: CGFloat
    let speed: Double
    let backwards: Bool
    @State private var moved = false

    var body: some View {
        let one = max(1, (text as NSString).size(withAttributes: [.font: NSFont.systemFont(ofSize: size, weight: .black)]).width)
        let copies = min(40, Int(width / one) + 2)
        Text(String(repeating: text, count: copies)).font(.system(size: size, weight: .black)).foregroundColor(.white).fixedSize()
            .offset(x: moved == backwards ? 0 : -one)
            .onAppear { withAnimation(.linear(duration: Double(one) / speed).repeatForever(autoreverses: false)) { moved = true } }
    }
}

/// Decides where each line takes place. Words that name something win, then what the language model saw in the line; a line that
/// names nothing stays where the last one was, so the picture doesn't jump about.
enum SceneDirector {
    static func plan(_ lines: [LyricLine], moods: [LineMood]) -> [LyricTheme] {
        let named: [LyricTheme?] = lines.indices.map { index in
            strongest(in: lines[index].text) ?? (moods.indices.contains(index) ? moods[index].scene : nil)
        }
        var here = named.compactMap { $0 }.first ?? overall(moods)
        return named.map { next in
            if let next { here = next }
            return here
        }
    }

    private static func strongest(in text: String) -> LyricTheme? {
        let words = text.lowercased().components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty }
        var best: (theme: LyricTheme, hits: Int)?
        for theme in LyricTheme.allCases {
            let hits = words.filter { theme.keywords.contains($0) }.count
            if hits > (best?.hits ?? 0) { best = (theme, hits) }
        }
        return best?.theme
    }

    /// For a song that names no place at all: the one that suits its commonest feeling.
    private static func overall(_ moods: [LineMood]) -> LyricTheme {
        let counts = Dictionary(grouping: moods, by: \.emotion).mapValues(\.count)
        switch counts.max(by: { $0.value < $1.value })?.key {
        case .joy: return .sun
        case .love: return .love
        case .sadness: return .rain
        case .anger: return .fire
        case .calm: return .ocean
        case .hype: return .dance
        case .longing, .none: return .night
        }
    }
}

final class ScenePlanStore {
    private var signature = ""
    private var plan: [LyricTheme] = []

    func scene(for lines: [LyricLine], moods: [LineMood], revision: Int, at index: Int) -> LyricTheme {
        let next = "\(lines.count)|\(lines.first?.id ?? "")|\(lines.last?.id ?? "")|\(revision)"
        if next != signature { plan = SceneDirector.plan(lines, moods: moods); signature = next }
        return plan.indices.contains(index) ? plan[index] : (plan.first ?? .night)
    }
}
