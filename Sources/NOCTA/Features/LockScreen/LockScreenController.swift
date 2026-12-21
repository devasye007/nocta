import AppKit
import Combine
import SwiftUI

/// Reaches into SkyLight (a private macOS framework) at run time, so the app still builds and runs if it is missing.
private enum SkyLightBridge {
    private typealias MainConnection = @convention(c) () -> Int32
    private typealias SpaceCreate = @convention(c) (Int32, Int32, CFDictionary?) -> Int32
    private typealias SpaceSetLevel = @convention(c) (Int32, Int32, Int32) -> Int32
    private typealias ShowSpaces = @convention(c) (Int32, CFArray) -> Void
    private typealias AddWindows = @convention(c) (Int32, Int32, CFArray, Int32) -> Void

    private static var space: Int32 = 0

    private static func symbol<T>(_ name: String, as type: T.Type) -> T? {
        guard let handle = dlopen("/System/Library/PrivateFrameworks/SkyLight.framework/SkyLight", RTLD_LAZY),
              let pointer = dlsym(handle, name) else { return nil }
        return unsafeBitCast(pointer, to: type)
    }

    /// Moves the window into a space that sits above the lock screen. Returns false if macOS refused.
    static func putOnLockScreen(windowNumber: Int) -> Bool {
        guard let connection = symbol("SLSMainConnectionID", as: MainConnection.self),
              let create = symbol("SLSSpaceCreate", as: SpaceCreate.self),
              let setLevel = symbol("SLSSpaceSetAbsoluteLevel", as: SpaceSetLevel.self),
              let show = symbol("SLSShowSpaces", as: ShowSpaces.self),
              let add = symbol("SLSSpaceAddWindowsAndRemoveFromSpaces", as: AddWindows.self) else {
            NSLog("NOCTA lock: SkyLight symbols missing")
            return false
        }
        let id = connection()
        if space == 0 {
            space = create(id, 1, nil)
            _ = setLevel(id, space, 2_147_483_647)
        }
        NSLog("NOCTA lock: connection %d, space %d", id, space)
        show(id, [NSNumber(value: space)] as CFArray)
        add(id, space, [NSNumber(value: windowNumber)] as CFArray, 7)
        return true
    }
}

/// Lyrics drawn over the macOS lock screen while the Mac is locked and a song is playing.
@MainActor
final class LockScreenController {
    private weak var appState: AppState?
    private var window: NSWindow?
    private var locked = false
    private var cancellables = Set<AnyCancellable>()

    init(appState: AppState) {
        self.appState = appState
        let center = DistributedNotificationCenter.default()
        center.addObserver(forName: NSNotification.Name("com.apple.screenIsLocked"), object: nil, queue: .main) { [weak self] _ in
            NSLog("NOCTA lock: screenIsLocked received")
            Task { @MainActor in self?.locked = true; self?.refresh() }
        }
        center.addObserver(forName: NSNotification.Name("com.apple.screenIsUnlocked"), object: nil, queue: .main) { [weak self] _ in
            NSLog("NOCTA lock: screenIsUnlocked received")
            Task { @MainActor in self?.locked = false; self?.refresh() }
        }
        appState.$showOnLockScreen.sink { [weak self] _ in
            DispatchQueue.main.async { self?.refresh() }
        }.store(in: &cancellables)
    }

    private func refresh() {
        guard let appState else { return }
        if locked && appState.showOnLockScreen { show() } else { hide() }
    }

    private func show() {
        guard window == nil, let appState, let screen = NSScreen.main ?? NSScreen.screens.first else { return }
        let panel = NSWindow(contentRect: screen.frame, styleMask: [.borderless], backing: .buffered, defer: false)
        panel.setFrame(screen.frame, display: false)
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.ignoresMouseEvents = true
        panel.isReleasedWhenClosed = false
        panel.level = NSWindow.Level(rawValue: Int(CGShieldingWindowLevel()))
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        panel.contentView = NSHostingView(rootView: LockLyricsView().environmentObject(appState))
        panel.orderFrontRegardless()
        let ok = SkyLightBridge.putOnLockScreen(windowNumber: panel.windowNumber)
        NSLog("NOCTA lock: window shown, private space ok = %@", ok ? "yes" : "no")
        window = panel
        // The lock screen takes a moment to appear, so add the window again once it is up.
        for delay in [0.4, 1.0, 2.0] {
            DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self, weak panel] in
                guard let self, let panel, self.window === panel else { return }
                panel.orderFrontRegardless()
                _ = SkyLightBridge.putOnLockScreen(windowNumber: panel.windowNumber)
                NSLog("NOCTA lock: re-added after %.1fs, visible = %@, occlusion visible = %@", delay,
                      panel.isVisible ? "yes" : "no", panel.occlusionState.contains(.visible) ? "yes" : "no")
            }
        }
    }

    private func hide() {
        window?.orderOut(nil)
        window = nil
    }
}

private struct LockLyricsView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        ZStack(alignment: .bottom) {
            LinearGradient(colors: [.clear, Color.black.opacity(0.6)], startPoint: .center, endPoint: .bottom)
            VStack(spacing: 12) {
                if let line = appState.currentLine {
                    LyricLineView(words: line.words, fontSize: 46)
                        .padding(.horizontal, 80)
                        .shadow(color: .black.opacity(0.5), radius: 12)
                }
                Text("NOCTA")
                    .font(.system(size: 13, weight: .bold)).foregroundStyle(Color.white.opacity(0.9))
                    .padding(.horizontal, 12).padding(.vertical, 5).background(Capsule().fill(Color.pink.opacity(0.8)))
                Text("\(appState.currentTrack.title), \(appState.currentTrack.artist)")
                    .font(.system(size: 14, weight: .medium)).foregroundStyle(Color.white.opacity(0.7))
                    .lineLimit(1)
            }
            .padding(.bottom, 120)
        }
        .preferredColorScheme(.dark)
    }
}
