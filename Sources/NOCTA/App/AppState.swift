import SwiftUI
import Combine

@MainActor
final class AppState: ObservableObject {
    @Published var isPlaying = false
    @Published var currentTrackID = UserDefaults.standard.string(forKey: "nocta.currentTrackID") ?? DemoTrack.library[0].id {
        didSet { UserDefaults.standard.set(currentTrackID, forKey: "nocta.currentTrackID") }
    }
    @Published var playbackPosition: TimeInterval = 0
    @Published var selectedStyle = UserDefaults.standard.string(forKey: "nocta.selectedStyle") ?? "Kinetic" {
        didSet { UserDefaults.standard.set(selectedStyle, forKey: "nocta.selectedStyle") }
    }
    @Published var overlayEnabled = false
    @Published var showOnboarding = !UserDefaults.standard.bool(forKey: "nocta.onboardingComplete")
    @Published var isShuffleEnabled = false
    @Published var repeatEnabled = false

    @Published var accentHex = UserDefaults.standard.string(forKey: "nocta.accentHex") ?? "#A98BFF" {
        didSet { UserDefaults.standard.set(accentHex, forKey: "nocta.accentHex") }
    }
    @Published var lyricFontSize = UserDefaults.standard.object(forKey: "nocta.fontSize") as? Double ?? 34.0 {
        didSet { UserDefaults.standard.set(lyricFontSize, forKey: "nocta.fontSize") }
    }
    @Published var overlayOpacity = UserDefaults.standard.object(forKey: "nocta.overlayOpacity") as? Double ?? 0.88 {
        didSet { UserDefaults.standard.set(overlayOpacity, forKey: "nocta.overlayOpacity") }
    }
    @Published var animationEnabled = UserDefaults.standard.object(forKey: "nocta.animationEnabled") as? Bool ?? true {
        didSet { UserDefaults.standard.set(animationEnabled, forKey: "nocta.animationEnabled") }
    }
    @Published var showTrackInfo = UserDefaults.standard.object(forKey: "nocta.showTrackInfo") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showTrackInfo, forKey: "nocta.showTrackInfo") }
    }
    @Published var overlayPosition = UserDefaults.standard.string(forKey: "nocta.overlayPosition") ?? "Bottom" {
        didSet { UserDefaults.standard.set(overlayPosition, forKey: "nocta.overlayPosition") }
    }

    private var playbackTask: Task<Void, Never>?

    var currentTrack: DemoTrack {
        DemoTrack.library.first(where: { $0.id == currentTrackID }) ?? DemoTrack.library[0]
    }

    var currentLine: LyricLine? {
        currentTrack.lyrics.last(where: { $0.startTime <= playbackPosition })
    }

    var currentWordIndex: Int {
        guard let line = currentLine else { return 0 }
        return line.words.lastIndex(where: { $0.startTime <= playbackPosition }) ?? 0
    }

    var currentWord: LyricWord? {
        guard let line = currentLine, line.words.indices.contains(currentWordIndex) else { return nil }
        return line.words[currentWordIndex]
    }

    var nextLine: LyricLine? {
        guard let line = currentLine,
              let index = currentTrack.lyrics.firstIndex(of: line),
              currentTrack.lyrics.indices.contains(index + 1) else { return nil }
        return currentTrack.lyrics[index + 1]
    }

    var progress: Double {
        currentTrack.duration > 0 ? min(1, max(0, playbackPosition / currentTrack.duration)) : 0
    }

    init() {
        playbackTask = nil
    }

    func play() {
        guard !isPlaying else { return }
        if playbackPosition >= currentTrack.duration { playbackPosition = 0 }
        isPlaying = true
        playbackTask?.cancel()
        playbackTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(50))
                guard let self, self.isPlaying else { break }
                self.playbackPosition = min(self.currentTrack.duration, self.playbackPosition + 0.05)
                if self.playbackPosition >= self.currentTrack.duration {
                    self.isPlaying = false
                    break
                }
            }
        }
    }

    func pause() {
        isPlaying = false
        playbackTask?.cancel()
        playbackTask = nil
    }

    func togglePlayback() {
        isPlaying ? pause() : play()
    }

    func seek(to position: TimeInterval) {
        playbackPosition = min(currentTrack.duration, max(0, position))
    }

    func selectTrack(_ track: DemoTrack) {
        pause()
        currentTrackID = track.id
        playbackPosition = 0
        play()
    }

    func nextTrack() {
        let tracks = DemoTrack.library
        guard let index = tracks.firstIndex(where: { $0.id == currentTrackID }) else { return }
        selectTrack(tracks[(index + 1) % tracks.count])
    }

    func previousTrack() {
        if playbackPosition > 3 {
            seek(to: 0)
            return
        }
        let tracks = DemoTrack.library
        guard let index = tracks.firstIndex(where: { $0.id == currentTrackID }) else { return }
        selectTrack(tracks[(index - 1 + tracks.count) % tracks.count])
    }

    func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "nocta.onboardingComplete")
        showOnboarding = false
    }

    deinit { playbackTask?.cancel() }
}
