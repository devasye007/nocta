import MetalKit
import SwiftUI

/// Compiles the scene shaders once, in the background, for the whole app.
@MainActor
final class SceneEngine: ObservableObject {
    enum State { case idle, loading, ready, failed }
    static let shared = SceneEngine()

    @Published private(set) var state: State = .idle
    let device = MTLCreateSystemDefaultDevice()
    private(set) var queue: MTLCommandQueue?
    private(set) var pipeline: MTLRenderPipelineState?

    func start() {
        guard state == .idle else { return }
        guard let device, let queue = device.makeCommandQueue() else { state = .failed; return }
        self.queue = queue
        state = .loading
        Task.detached(priority: .userInitiated) {
            let result = SceneEngine.build(on: device)
            await MainActor.run {
                self.pipeline = result
                self.state = result == nil ? .failed : .ready
            }
        }
    }

    /// A plain (not async) function on purpose: inside a Task, Swift would choose Metal's async versions of these calls.
    nonisolated private static func build(on device: MTLDevice) -> MTLRenderPipelineState? {
        do {
            let library = try device.makeLibrary(source: SceneShaders.source, options: nil)
            let descriptor = MTLRenderPipelineDescriptor()
            descriptor.vertexFunction = library.makeFunction(name: "noctaScreen")
            descriptor.fragmentFunction = library.makeFunction(name: "main_")
            descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm
            return try device.makeRenderPipelineState(descriptor: descriptor)
        } catch {
            print("NOCTA scenes could not be built: \(error)")
            return nil
        }
    }
}

/// Draws the current scene on the graphics chip and melts into the next one. The picture is drawn smaller than the screen and
/// its size follows how long each frame really takes, so the lyrics always get the time they need.
final class SceneRenderer: NSObject, MTKViewDelegate {
    var target = 0
    var beat: BeatEngine?
    private var from = 0
    private var to = 0
    private var blendStart: Double?
    private var started = false
    private var scale: CGFloat = 0.55
    private var frameTime = 0.0
    private var lastResize = 0.0
    private let blendLength = 1.8

    private let pipeline: MTLRenderPipelineState
    private let queue: MTLCommandQueue

    init(pipeline: MTLRenderPipelineState, queue: MTLCommandQueue) {
        self.pipeline = pipeline
        self.queue = queue
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard view.bounds.width > 10 else { return }
        let now = CACurrentMediaTime()
        fit(view, now: now)

        if !started { from = target; to = target; started = true }
        var blend = 0.0
        if let start = blendStart {
            let k = min(1, (now - start) / blendLength)
            blend = k * k * (3 - 2 * k)
            if k >= 1 { from = to; blendStart = nil; blend = 0 }
        }
        if blendStart == nil, target != from { to = target; blendStart = now }

        guard let pass = view.currentRenderPassDescriptor, let drawable = view.currentDrawable,
              let buffer = queue.makeCommandBuffer(), let encoder = buffer.makeRenderCommandEncoder(descriptor: pass) else { return }
        let pulse = beat?.pulse(atWall: Date.timeIntervalSinceReferenceDate) ?? 0
        var values: [SIMD4<Float>] = [
            SIMD4(Float(view.drawableSize.width), Float(view.drawableSize.height), Float(now.truncatingRemainder(dividingBy: 3600)), Float(pulse)),
            SIMD4(Float(from), Float(to), Float(blend), 0.5)
        ]
        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBytes(&values, length: MemoryLayout<SIMD4<Float>>.stride * 2, index: 0)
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

    /// Aims for about 7 ms a frame.
    private func fit(_ view: MTKView, now: Double) {
        if now - lastResize > 1.2, frameTime > 0 {
            var next = scale
            if frameTime > 0.009 { next = max(0.28, scale * 0.82) } else if frameTime < 0.004 { next = min(0.9, scale * 1.12) }
            if next != scale { scale = next; frameTime = 0 }
            lastResize = now
        }
        let size = CGSize(width: max(64, (view.bounds.width * scale).rounded()), height: max(64, (view.bounds.height * scale).rounded()))
        if view.drawableSize != size { view.drawableSize = size }
    }
}

struct SceneBackdrop: NSViewRepresentable {
    let scene: Int
    let beat: BeatEngine?
    let pipeline: MTLRenderPipelineState
    let queue: MTLCommandQueue

    func makeCoordinator() -> SceneRenderer { SceneRenderer(pipeline: pipeline, queue: queue) }

    func makeNSView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: queue.device)
        view.colorPixelFormat = .bgra8Unorm
        view.framebufferOnly = true
        view.autoResizeDrawable = false
        view.preferredFramesPerSecond = 30
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)
        view.layer?.isOpaque = true
        view.delegate = context.coordinator
        context.coordinator.target = scene
        context.coordinator.beat = beat
        return view
    }

    func updateNSView(_ view: MTKView, context: Context) {
        context.coordinator.target = scene
        context.coordinator.beat = beat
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
