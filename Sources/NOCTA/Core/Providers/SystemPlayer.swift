import Foundation

enum PlayerApp: String, CaseIterable {
    case spotify = "Spotify"
    case appleMusic = "Music"
}

enum PlayerCommand {
    case togglePlayPause, next, previous
    case seek(TimeInterval)
}

struct LiveSnapshot {
    let app: PlayerApp
    let playback: PlaybackSnapshot
}

private final class ScriptBox: @unchecked Sendable { var scripts: [String: NSAppleScript] = [:] }

/// Runs AppleScript inside NOCTA itself (compiled once, answers in a few milliseconds) instead of starting a new
/// osascript process every time, which added a slow, uneven delay to every position reading.
private enum ScriptRunner {
    private static let queue = DispatchQueue(label: "nocta.applescript", qos: .userInitiated)
    private static let box = ScriptBox()

    static func run(_ source: String) async throws -> String { try await runTimed(source).text }

    /// Also says when the script ran, so waiting in line doesn't count as playback time.
    static func runTimed(_ source: String) async throws -> (text: String, at: Date) {
        let local: (text: String, at: Date)? = await withCheckedContinuation { continuation in
            queue.async {
                let script: NSAppleScript?
                if let cached = box.scripts[source] { script = cached } else {
                    script = NSAppleScript(source: source)
                    if let script { box.scripts[source] = script }
                }
                var error: NSDictionary?
                let began = Date()
                if let script, case let result = script.executeAndReturnError(&error), error == nil {
                    // The position is the first of about nine things the script asks for.
                    let middle = began.addingTimeInterval(Date().timeIntervalSince(began) * 0.12)
                    continuation.resume(returning: (text: (result.stringValue ?? "").trimmingCharacters(in: .whitespacesAndNewlines), at: middle))
                } else {
                    continuation.resume(returning: nil)
                }
            }
        }
        if let local { return local }
        let began = Date()
        let text = try await runProcess(source)
        return (text: text, at: began.addingTimeInterval(Date().timeIntervalSince(began) / 2))
    }

    private static func runProcess(_ source: String) async throws -> String {
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .utility).async {
                let process = Process()
                process.executableURL = URL(fileURLWithPath: "/usr/bin/osascript")
                process.arguments = ["-e", source]
                let out = Pipe()
                process.standardOutput = out
                process.standardError = FileHandle.nullDevice
                do {
                    try process.run()
                    let data = out.fileHandleForReading.readDataToEndOfFile()
                    process.waitUntilExit()
                    let text = String(decoding: data, as: UTF8.self).trimmingCharacters(in: .whitespacesAndNewlines)
                    continuation.resume(returning: text)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
}

struct SystemPlayer: MusicProvider {
    let app: PlayerApp
    var displayName: String { app == .spotify ? "Spotify" : "Apple Music" }

    private var readScript: String {
        let duration = app == .spotify ? "(duration of t)" : "(round ((duration of t) * 1000))"
        let url = app == .spotify ? "(spotify url of t)" : "\"\""
        let art = app == .spotify ? "(artwork url of t)" : "\"\""
        return """
        if application "\(app.rawValue)" is running then
            try
                tell application "\(app.rawValue)"
                    set ppos to player position
                    set pstate to player state as text
                    if pstate is "stopped" then return ""
                    set t to current track
                    return (name of t) & "|~|" & (artist of t) & "|~|" & (album of t) & "|~|" & (round (ppos * 1000)) & "|~|" & \(duration) & "|~|" & pstate & "|~|" & \(url) & "|~|" & \(art)
                end tell
            on error number code
                if code is -1743 then return "not allowed"
                return ""
            end try
        end if
        return ""
        """
    }

    func currentPlayback() async throws -> PlaybackSnapshot? {
        let output = try await ScriptRunner.runTimed(readScript)
        if output.text == "not allowed" { throw PlayerError.notAllowed }
        let parts = output.text.components(separatedBy: "|~|")
        guard parts.count == 8,
              let positionMs = Double(parts[3]),
              let durationMs = Double(parts[4]) else { return nil }
        return PlaybackSnapshot(
            title: parts[0],
            artist: parts[1],
            album: parts[2].isEmpty ? nil : parts[2],
            artworkURL: URL(string: parts[7]),
            position: positionMs / 1000,
            duration: durationMs / 1000,
            isPlaying: parts[5] == "playing",
            isSpeech: parts[6].hasPrefix("spotify:ad") || parts[6].hasPrefix("spotify:episode"),
            readAt: output.at
        )
    }

    func send(_ command: PlayerCommand) async {
        let body: String
        switch command {
        case .togglePlayPause: body = "playpause"
        case .next: body = "next track"
        case .previous: body = "previous track"
        case .seek(let seconds): body = "set player position to \(String(format: "%.2f", seconds))"
        }
        _ = try? await ScriptRunner.run("tell application \"\(app.rawValue)\" to \(body)")
    }
}

/// macOS is not letting NOCTA talk to the player (the Automation permission).
enum PlayerError: Error { case notAllowed }

struct PlayerBridge {
    /// Prefers an app that is playing; otherwise returns a paused one; nil if neither has a track.
    /// `blocked` is the player that macOS won't let NOCTA read, if that is why there is nothing.
    func snapshot() async -> (live: LiveSnapshot?, blocked: PlayerApp?) {
        var paused: LiveSnapshot?
        var blocked: PlayerApp?
        for app in PlayerApp.allCases {
            do {
                guard let playback = try await SystemPlayer(app: app).currentPlayback() else { continue }
                let live = LiveSnapshot(app: app, playback: playback)
                if playback.isPlaying { return (live: live, blocked: nil) }
                if paused == nil { paused = live }
            } catch PlayerError.notAllowed {
                if blocked == nil { blocked = app }
            } catch {}
        }
        return (live: paused, blocked: paused == nil ? blocked : nil)
    }

    func send(_ command: PlayerCommand, to app: PlayerApp) async {
        await SystemPlayer(app: app).send(command)
    }
}
