import AppKit
import SwiftUI

/// Owns the app's objects, the main window and the menu bar item. Built on AppKit so it works the same on macOS 12 and newer.
@MainActor
final class AppShell: NSObject {
    static let shared = AppShell()

    let appState: AppState
    let overlayController: OverlayController
    let fullscreenController: FullscreenController
    private let lockScreen: LockScreenController
    private var window: NSWindow?
    private var statusItem: NSStatusItem?
    private let popover = NSPopover()
    private var started = false

    private override init() {
        let state = AppState()
        appState = state
        overlayController = OverlayController(appState: state)
        fullscreenController = FullscreenController(appState: state)
        lockScreen = LockScreenController(appState: state)
        super.init()
    }

    func start() {
        guard !started else { return }
        started = true

        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = item.button {
            button.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "NOCTA")
            button.target = self
            button.action = #selector(togglePopover)
        }
        statusItem = item

        popover.behavior = .transient
        popover.contentSize = NSSize(width: 250, height: 480)
        popover.contentViewController = NSHostingController(
            rootView: ScrollView(showsIndicators: false) { MenuBarView() }
                .environmentObject(appState)
                .environmentObject(overlayController)
                .environmentObject(fullscreenController)
                .frame(width: 250, height: 480)
        )
        openMainWindow()
    }

    @objc private func togglePopover() {
        guard let button = statusItem?.button else { return }
        if popover.isShown {
            popover.performClose(nil)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }

    func closePopover() { popover.performClose(nil) }

    func openMainWindow() {
        closePopover()
        NSApp.setActivationPolicy(.regular)
        if window == nil {
            let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1040, height: 720),
                                  styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
                                  backing: .buffered, defer: false)
            window.titlebarAppearsTransparent = true
            window.titleVisibility = .hidden
            window.isReleasedWhenClosed = false
            window.contentMinSize = NSSize(width: 850, height: 620)
            window.contentView = NSHostingView(
                rootView: MainContent()
                    .environmentObject(appState)
                    .environmentObject(overlayController)
                    .environmentObject(fullscreenController)
            )
            window.center()
            window.setFrameAutosaveName("NOCTAMain")
            self.window = window
        }
        window?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
}

/// The dashboard plus the first-run sheet.
struct MainContent: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        DashboardView()
            .frame(minWidth: 850, minHeight: 620)
            .sheet(isPresented: $appState.showOnboarding) {
                OnboardingView { appState.completeOnboarding() }
                    .environmentObject(appState)
            }
    }
}
