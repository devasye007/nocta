import AppKit
import SwiftUI

@MainActor
final class OverlayController: ObservableObject {
    enum DisplayMode: String { case minimal = "Minimal", control = "Control" }

    @Published private(set) var mode: DisplayMode = .control
    @Published private(set) var isVisible = false
    private weak var appState: AppState?
    private var panel: NSPanel?

    init(appState: AppState) { self.appState = appState }

    func show() { show(mode: .control) }
    func showMinimal() { show(mode: .minimal) }
    func showControl() { show(mode: .control) }

    func show(mode newMode: DisplayMode) {
        mode = newMode
        guard let appState else { return }
        if let panel {
            configure(panel)
            resize(panel)
            panel.orderFrontRegardless()
            isVisible = true
            appState.overlayEnabled = true
            return
        }
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 680, height: 230),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.contentView = NSHostingView(rootView: LyricsOverlayView()
            .environmentObject(appState)
            .environmentObject(self))
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        configure(panel)
        self.panel = panel
        if let screen = NSScreen.main {
            let frame = screen.visibleFrame
            panel.setFrameOrigin(NSPoint(x: frame.midX - 340, y: frame.minY + 100))
        }
        resize(panel)
        panel.orderFrontRegardless()
        isVisible = true
        appState.overlayEnabled = true
    }

    private func configure(_ panel: NSPanel) {
        panel.ignoresMouseEvents = mode == .minimal
        panel.isMovableByWindowBackground = mode == .control
    }

    private func resize(_ panel: NSPanel) {
        let size = mode == .minimal ? NSSize(width: 680, height: 120) : NSSize(width: 680, height: 230)
        var frame = panel.frame
        let centerX = frame.midX
        let topY = frame.maxY
        frame.size = size
        frame.origin = NSPoint(x: centerX - size.width / 2, y: topY - size.height)
        panel.setFrame(frame, display: true, animate: true)
    }

    func hide() {
        panel?.orderOut(nil)
        isVisible = false
        appState?.overlayEnabled = false
    }
}
