import AppKit
import SwiftUI

private final class FullscreenWindow: NSWindow {
    var onEscape: (() -> Void)?
    var onSpace: (() -> Void)?
    var onArrow: ((Int) -> Void)?

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }

    // Let the window cover the menu bar and notch area instead of being pushed below them.
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }

    override func cancelOperation(_ sender: Any?) { onEscape?() }

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 53: onEscape?()   // esc
        case 49: onSpace?()    // space
        case 123: onArrow?(-1) // left
        case 124: onArrow?(1)  // right
        default: super.keyDown(with: event)
        }
    }
}

@MainActor
final class FullscreenController: ObservableObject {
    @Published private(set) var isActive = false
    private weak var appState: AppState?
    private var window: FullscreenWindow?
    private var keyMonitor: Any?
    private var mouseMonitor: Any?

    init(appState: AppState) { self.appState = appState }

    func toggle() { isActive ? hide() : show() }

    func show() {
        guard let appState, window == nil, let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        let window = FullscreenWindow(contentRect: screen.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        window.setFrame(screen.frame, display: false)
        window.level = .normal
        window.isOpaque = true
        window.backgroundColor = .black
        window.hasShadow = false
        window.acceptsMouseMovedEvents = true
        window.isReleasedWhenClosed = false
        window.collectionBehavior = [.fullScreenAuxiliary]
        // Hide the menu bar and Dock while this app is in front; other apps can still come on top of the window.
        NSApp.presentationOptions = [.hideDock, .hideMenuBar]
        window.onEscape = { [weak self] in self?.hide() }
        window.onSpace = { [weak appState] in appState?.togglePlayback() }
        window.onArrow = { [weak appState] direction in
            guard let appState else { return }
            appState.seek(to: min(max(0, appState.playbackPosition + Double(direction) * 5), appState.currentTrack.duration))
        }
        window.contentView = NSHostingView(
            rootView: FullscreenLyricsView(geometry: ScreenGeometry(screen: screen), onClose: { [weak self] in self?.hide() })
                .environmentObject(appState)
        )
        window.makeKeyAndOrderFront(nil)
        // A local monitor sees the key press before any SwiftUI control can swallow it.
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self, weak appState] event in
            guard let self, self.window != nil, let appState else { return event }
            switch event.keyCode {
            case 53:
                Task { @MainActor in self.hide() }
                return nil
            case 49:
                Task { @MainActor in appState.togglePlayback() }
                return nil
            case 123, 124:
                let delta = event.keyCode == 124 ? 5.0 : -5.0
                Task { @MainActor in
                    appState.seek(to: min(max(0, appState.playbackPosition + delta), appState.currentTrack.duration))
                }
                return nil
            default:
                return event
            }
        }
        mouseMonitor = NSEvent.addLocalMonitorForEvents(matching: [.mouseMoved, .leftMouseDown]) { event in
            NotificationCenter.default.post(name: .noctaMouseMoved, object: nil)
            return event
        }
        NSApp.activate(ignoringOtherApps: true)
        self.window = window
        isActive = true
    }

    func hide() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
        if let mouseMonitor { NSEvent.removeMonitor(mouseMonitor) }
        mouseMonitor = nil
        NSApp.presentationOptions = []
        window?.orderOut(nil)
        window = nil
        isActive = false
    }
}
