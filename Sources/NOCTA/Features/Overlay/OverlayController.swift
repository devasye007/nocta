import AppKit
import SwiftUI

@MainActor
final class OverlayController: ObservableObject {
    enum DisplayMode: String {
        case minimal = "Minimal"
        case control = "Control"
    }

    @Published private(set) var mode: DisplayMode = .control
    @Published private(set) var isVisible = false

    @Published var currentWordIndex = 1

    let demoWords = ["Waiting", "in", "the", "car", "…"]
    let demoTrack = "Midnight City"
    let demoArtist = "M83"

    private var panel: NSPanel?

    func show() {
        show(mode: .control)
    }

    func showMinimal() {
        show(mode: .minimal)
    }

    func showControl() {
        show(mode: .control)
    }

    func show(mode newMode: DisplayMode) {
        mode = newMode

        if let panel {
            configure(panel)
            resize(panel)
            panel.orderFrontRegardless()
            isVisible = true
            return
        }

        let newPanel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 680, height: 230),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )

        newPanel.contentView = NSHostingView(
            rootView: LyricsOverlayView()
                .environmentObject(self)
        )

        newPanel.isFloatingPanel = true
        newPanel.level = .floating
        newPanel.backgroundColor = .clear
        newPanel.isOpaque = false
        newPanel.hasShadow = false
        newPanel.collectionBehavior = [
            .canJoinAllSpaces,
            .fullScreenAuxiliary
        ]

        configure(newPanel)
        resize(newPanel)


        if let screen = NSScreen.main {
            let frame = screen.visibleFrame
            newPanel.setFrameOrigin(
                NSPoint(
                    x: frame.midX - 340,
                    y: frame.minY + 100
                )
            )
        }

        panel = newPanel
        newPanel.orderFrontRegardless()
        isVisible = true
    }

    private func configure(_ panel: NSPanel) {
        panel.ignoresMouseEvents = mode == .minimal
        panel.isMovableByWindowBackground = mode == .control
    }

    private func resize(_ panel: NSPanel) {
        let size: NSSize = mode == .minimal
            ? NSSize(width: 680, height: 110)
            : NSSize(width: 680, height: 230)

        var frame = panel.frame
        let centerX = frame.midX
        let topY = frame.maxY

        frame.size = size
        frame.origin.x = centerX - size.width / 2
        frame.origin.y = topY - size.height

        panel.setFrame(frame, display: true, animate: true)
    }

    func hide() {
        panel?.orderOut(nil)
        isVisible = false
    }
}
