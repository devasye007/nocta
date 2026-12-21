import AppKit
import Combine
import SwiftUI

extension NSScreen {
    /// Stable identifier used to remember which display the overlay lives on.
    var noctaID: String {
        (deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)?.stringValue ?? localizedName
    }
}

@MainActor
final class OverlayController: ObservableObject {
    enum DisplayMode: String { case minimal = "Minimal", control = "Control" }

    @Published private(set) var mode: DisplayMode = .control
    @Published private(set) var isVisible = false
    private weak var appState: AppState?
    private var panel: NSPanel?
    private var cancellables = Set<AnyCancellable>()

    init(appState: AppState) {
        self.appState = appState
        appState.$overlayPosition.dropFirst().receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.reposition() }.store(in: &cancellables)
        appState.$overlayDisplay.dropFirst().receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.reposition() }.store(in: &cancellables)
    }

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
        place(panel, animate: false)
        panel.orderFrontRegardless()
        isVisible = true
        appState.overlayEnabled = true
    }

    private func configure(_ panel: NSPanel) {
        panel.ignoresMouseEvents = mode == .minimal
        panel.isMovableByWindowBackground = false   // dragging is handled by dragMoved() below
    }

    private func targetScreen() -> NSScreen? {
        if let id = appState?.overlayDisplay, id != "main",
           let screen = NSScreen.screens.first(where: { $0.noctaID == id }) { return screen }
        return NSScreen.screens.first ?? NSScreen.main
    }

    /// Puts the panel on the chosen display at the chosen position (Top / Centre / Bottom).
    private func place(_ panel: NSPanel, animate: Bool) {
        let size = mode == .minimal ? NSSize(width: 680, height: 120) : NSSize(width: 680, height: 230)
        let area = targetScreen()?.visibleFrame ?? panel.frame
        let x = area.midX - size.width / 2
        let y: CGFloat
        switch appState?.overlayPosition ?? "Bottom" {
        case "Top": y = area.maxY - size.height - 40
        case "Centre": y = area.midY - size.height / 2
        default: y = area.minY + 100
        }
        panel.setFrame(NSRect(origin: NSPoint(x: x, y: y), size: size), display: true, animate: animate)
    }

    private func reposition() {
        guard let panel, isVisible else { return }
        place(panel, animate: true)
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

    // MARK: Dragging (Control mode)

    private var dragStart: (origin: NSPoint, mouse: NSPoint)?

    func dragMoved() {
        guard let panel, mode == .control else { return }
        let mouse = NSEvent.mouseLocation
        if dragStart == nil { dragStart = (panel.frame.origin, mouse) }
        guard let start = dragStart else { return }
        panel.setFrameOrigin(NSPoint(x: start.origin.x + mouse.x - start.mouse.x, y: start.origin.y + mouse.y - start.mouse.y))
    }

    func dragEnded() { dragStart = nil }

    func hide() {
        panel?.orderOut(nil)
        isVisible = false
        appState?.overlayEnabled = false
    }
}
