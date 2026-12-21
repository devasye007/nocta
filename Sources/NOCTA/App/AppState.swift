import SwiftUI
import IOKit.pwr_mgt
import Combine

enum LyricsStatus { case demo, loading, found, notFound, speech }

@MainActor
final class AppState: ObservableObject {
    @Published var isPlaying = false { didSet { updateAwake() } }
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

    @Published var overlayDisplay = UserDefaults.standard.string(forKey: "nocta.overlayDisplay") ?? "main" {
        didSet { UserDefaults.standard.set(overlayDisplay, forKey: "nocta.overlayDisplay") }
    }

    @Published var lyricTypeface = UserDefaults.standard.string(forKey: "nocta.typeface") ?? "Rounded" {
        didSet { UserDefaults.standard.set(lyricTypeface, forKey: "nocta.typeface") }
    }
    @Published var matchAlbumColors = UserDefaults.standard.object(forKey: "nocta.matchAlbumColors") as? Bool ?? true {
        didSet { UserDefaults.standard.set(matchAlbumColors, forKey: "nocta.matchAlbumColors") }
    }

    private var playbackTask: Task<Void, Never>?

    // Live sync with Spotify / Apple Music
    @Published private(set) var liveTrack: DemoTrack?
    @Published private(set) var lyricsStatus: LyricsStatus = .demo
    @Published private var offsets: [String: Double] = (UserDefaults.standard.dictionary(forKey: "nocta.lyricOffsets") as? [String: Double]) ?? [:] {
        didSet { UserDefaults.standard.set(offsets, forKey: "nocta.lyricOffsets") }
    }
    private var liveApp: PlayerApp?
    private var liveKey = ""
    private var liveTask: Task<Void, Never>?
    private var seekTask: Task<Void, Never>?
    private var demoPinned = false
    private var pinnedKey = ""
    private var lastExternalKey = ""
    private var liveColors: [String] = []
    private var holdPlayStateUntil = Date.distantPast
    private var syncGeneration = 0
    private var observers: [NSObjectProtocol] = []
    private let player = PlayerBridge()
    private let lyricsClient = LRCLibClient()

    var isLive: Bool { liveTrack != nil }

    @Published var keepAwake = UserDefaults.standard.bool(forKey: "nocta.keepAwake") {
        didSet { UserDefaults.standard.set(keepAwake, forKey: "nocta.keepAwake"); updateAwake() }
    }
    private var awakeAssertion: IOPMAssertionID = 0
    private var liveArtwork: URL?
    @Published var pinnedStyle = UserDefaults.standard.string(forKey: "nocta.pinnedStyle") ?? "" {
        didSet { UserDefaults.standard.set(pinnedStyle, forKey: "nocta.pinnedStyle") }
    }
    @Published var showOnLockScreen = UserDefaults.standard.bool(forKey: "nocta.showOnLockScreen") {
        didSet { UserDefaults.standard.set(showOnLockScreen, forKey: "nocta.showOnLockScreen") }
    }

    /// Keeps the display on while a song is playing, when the person asked for that.
    private func updateAwake() {
        let wanted = keepAwake && isPlaying
        if wanted, awakeAssertion == 0 {
            IOPMAssertionCreateWithName(kIOPMAssertionTypeNoDisplaySleep as CFString,
                                        IOPMAssertionLevel(kIOPMAssertionLevelOn),
                                        "NOCTA is showing lyrics" as CFString, &awakeAssertion)
        } else if !wanted, awakeAssertion != 0 {
            IOPMAssertionRelease(awakeAssertion)
            awakeAssertion = 0
        }
    }

    var livePlayerName: String? { liveApp?.rawValue }

    @Published var beamUsesCover = UserDefaults.standard.object(forKey: "nocta.beamUsesCover") as? Bool ?? true {
        didSet { UserDefaults.standard.set(beamUsesCover, forKey: "nocta.beamUsesCover") }
    }
    @Published var beamColorHex = UserDefaults.standard.string(forKey: "nocta.beamColorHex") ?? "#FF5C93" {
        didSet { UserDefaults.standard.set(beamColorHex, forKey: "nocta.beamColorHex") }
    }
    @Published var beamIntensity = UserDefaults.standard.object(forKey: "nocta.beamIntensity") as? Double ?? 0.9 {
        didSet { UserDefaults.standard.set(beamIntensity, forKey: "nocta.beamIntensity") }
    }
    @Published var beamWidth = UserDefaults.standard.object(forKey: "nocta.beamWidth") as? Double ?? 4.0 {
        didSet { UserDefaults.standard.set(beamWidth, forKey: "nocta.beamWidth") }
    }
    @Published var beamGlow = UserDefaults.standard.object(forKey: "nocta.beamGlow") as? Double ?? 14.0 {
        didSet { UserDefaults.standard.set(beamGlow, forKey: "nocta.beamGlow") }
    }
    @Published var beamPulse = UserDefaults.standard.object(forKey: "nocta.beamPulse") as? Bool ?? true {
        didSet { UserDefaults.standard.set(beamPulse, forKey: "nocta.beamPulse") }
    }
    @Published var backdropDim = UserDefaults.standard.object(forKey: "nocta.backdropDim") as? Double ?? 0.5 {
        didSet { UserDefaults.standard.set(backdropDim, forKey: "nocta.backdropDim") }
    }
    @Published var beamMode = UserDefaults.standard.string(forKey: "nocta.beamMode") ?? "Travel" {
        didSet { UserDefaults.standard.set(beamMode, forKey: "nocta.beamMode") }
    }
    @Published var coverMode = UserDefaults.standard.string(forKey: "nocta.coverMode") ?? "Original" {
        didSet { UserDefaults.standard.set(coverMode, forKey: "nocta.coverMode") }
    }

    /// A 0...1 kick that peaks as each word starts and fades away, used to make the beam and cover move with the lyrics.
    var beatPulse: Double {
        guard let line = currentLine else { return 0 }
        let start = currentWord?.startTime ?? line.startTime
        return exp(-max(0, lyricPosition - start) * 4.5)
    }

    var typeface: LyricTypeface { LyricTypeface(rawValue: lyricTypeface) ?? .rounded }
    /// Accent colour in use: the chosen one, or the album cover's when "match album colours" is on.
    var effectiveAccentHex: String { matchAlbumColors ? (currentTrack.artworkColors.first ?? accentHex) : accentHex }
    var accent: Color { Color(hex: effectiveAccentHex) }
    var secondaryAccent: Color {
        matchAlbumColors && currentTrack.artworkColors.count > 1 ? Color(hex: currentTrack.artworkColors[1]) : accent.opacity(0.7)
    }

    /// Seconds added to the playback position when looking up lyrics. Positive = lyrics appear earlier.
    var lyricOffset: Double { offsets[currentTrack.id] ?? 0 }
    /// A small lead, because a word that lights up late feels laggier than one that lights up slightly early.
    @Published var lyricLead: Double = UserDefaults.standard.object(forKey: "nocta.lyricLead") as? Double ?? 0.2 {
        didSet { UserDefaults.standard.set(lyricLead, forKey: "nocta.lyricLead") }
    }
    var lyricPosition: TimeInterval { playbackPosition + lyricOffset + lyricLead }

    var statusMessage: String? {
        switch lyricsStatus {
        case .loading: "Finding lyrics…"
        case .notFound: "No synced lyrics found for this song"
        case .speech: "Advertisement or podcast"
        case .demo, .found: nil
        }
    }

    func adjustLyricOffset(by delta: Double) {
        let value = ((lyricOffset + delta) * 10).rounded() / 10
        offsets[currentTrack.id] = abs(value) < 0.05 ? nil : max(-5, min(5, value))
    }

    func resetLyricOffset() { offsets[currentTrack.id] = nil }

    var currentTrack: DemoTrack {
        liveTrack ?? DemoTrack.library.first(where: { $0.id == currentTrackID }) ?? DemoTrack.library[0]
    }

    var currentLine: LyricLine? {
        currentTrack.lyrics.last(where: { $0.startTime <= lyricPosition })
    }

    var currentWordIndex: Int {
        guard let line = currentLine else { return 0 }
        return line.words.lastIndex(where: { $0.startTime <= lyricPosition }) ?? 0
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
        startLiveSync()
    }

    private func startLiveSync() {
        liveTask?.cancel()

        // Spotify and Music announce play/pause the moment it happens, so react instantly instead of waiting for the next poll.
        let center = DistributedNotificationCenter.default()
        for name in ["com.spotify.client.PlaybackStateChanged", "com.apple.Music.playerInfo", "com.apple.iTunes.playerInfo"] {
            let token = center.addObserver(forName: Notification.Name(name), object: nil, queue: .main) { [weak self] note in
                let state = note.userInfo?["Player State"] as? String
                Task { @MainActor in self?.externalPlayerChanged(state: state) }
            }
            observers.append(token)
        }

        liveTask = Task { [weak self] in
            var tick = 0
            var last = Date()
            while !Task.isCancelled {
                guard let self else { return }
                let now = Date()
                let elapsed = now.timeIntervalSince(last)
                last = now
                if tick % 10 == 0 { Task { await self.syncLive() } }   // never stall the clock while osascript runs
                if self.isLive && self.isPlaying {
                    self.playbackPosition = min(self.currentTrack.duration, self.playbackPosition + elapsed)
                }
                tick += 1
                try? await Task.sleep(for: .milliseconds(50))
            }
        }
    }

    private func externalPlayerChanged(state: String?) {
        if let state, isLive, !demoPinned, Date() >= holdPlayStateUntil {
            isPlaying = (state == "Playing")
        }
        Task { await syncLive() }
    }

    private func syncLive() async {
        syncGeneration += 1
        let generation = syncGeneration
        let sentAt = Date()
        let live = await player.snapshot()
        guard generation == syncGeneration else { return }   // a newer sync superseded this one
        let key = live.map { "\($0.playback.title)|\($0.playback.artist)" } ?? ""
        lastExternalKey = key

        if demoPinned {
            if key != pinnedKey { demoPinned = false } else { return }
        }
        guard let live else {
            if liveTrack != nil {
                liveTrack = nil
                liveKey = ""
                liveApp = nil
                lyricsStatus = .demo
                isPlaying = false
                playbackPosition = 0
            }
            return
        }

        playbackTask?.cancel()
        playbackTask = nil
        liveApp = live.app
        let info = live.playback
        if Date() >= holdPlayStateUntil { isPlaying = info.isPlaying }
        // The player reported its position about halfway through the round trip; correct for that, then ease toward it
        // instead of jumping, so the lyrics don't stutter on every poll.
        let measured = info.position + (info.isPlaying ? Date().timeIntervalSince(sentAt) / 2 : 0)
        let drift = measured - playbackPosition
        if !info.isPlaying || key != liveKey || abs(drift) > 0.35 { playbackPosition = measured } else { playbackPosition += drift * 0.3 }

        if key != liveKey {
            liveKey = key
            liveColors = []
            let duration = info.duration ?? 0
            setLive(key: key, info: info, duration: duration, lyrics: [])
            liveArtwork = info.artworkURL
            Task { [weak self] in
                var url = info.artworkURL
                if url == nil { url = await ArtworkLookup.url(title: info.title, artist: info.artist) }
                guard let self, self.liveKey == key, let url else { return }
                self.liveArtwork = url
                let colors = await ArtworkPalette.colors(from: url)
                guard self.liveKey == key, let track = self.liveTrack else { return }
                if !colors.isEmpty { self.liveColors = colors }
                self.liveTrack = DemoTrack(id: track.id, title: track.title, artist: track.artist, album: track.album, duration: track.duration, artworkSymbol: track.artworkSymbol, artworkColors: colors.isEmpty ? track.artworkColors : colors, lyrics: track.lyrics, artworkURL: url)
            }
            if info.isSpeech {
                lyricsStatus = .speech
            } else if let cached = LyricsCache.load(title: info.title, artist: info.artist), !cached.isEmpty {
                setLive(key: key, info: info, duration: duration, lyrics: cached)
                lyricsStatus = .found
            } else {
                lyricsStatus = .loading
                loadLyrics(for: info, key: key, duration: duration)
            }
        } else if let track = liveTrack, track.duration == 0, let duration = info.duration, duration > 0 {
            liveTrack = DemoTrack(id: track.id, title: track.title, artist: track.artist, album: track.album, duration: duration, artworkSymbol: track.artworkSymbol, artworkColors: track.artworkColors, lyrics: track.lyrics, artworkURL: track.artworkURL)
        }
    }

    private func setLive(key: String, info: PlaybackSnapshot, duration: TimeInterval, lyrics: [LyricLine]) {
        liveTrack = DemoTrack(id: "live-\(key)", title: info.title, artist: info.artist, album: info.album ?? "", duration: duration, artworkSymbol: "music.note", artworkColors: liveColors, lyrics: lyrics, artworkURL: info.artworkURL ?? liveArtwork)
    }

    private func loadLyrics(for info: PlaybackSnapshot, key: String, duration: TimeInterval) {
        let client = lyricsClient
        Task { [weak self] in
            var lines = await client.fetch(title: info.title, artist: info.artist, album: info.album, duration: duration)
            if lines.isEmpty {
                // One retry after a short pause, in case the network was briefly unavailable.
                try? await Task.sleep(for: .seconds(4))
                guard let self, self.liveKey == key else { return }
                lines = await client.fetch(title: info.title, artist: info.artist, album: info.album, duration: duration)
            }
            guard let self, self.liveKey == key else { return }
            if lines.isEmpty {
                self.lyricsStatus = .notFound
                return
            }
            LyricsCache.save(lines, title: info.title, artist: info.artist)
            self.setLive(key: key, info: info, duration: duration, lyrics: lines)
            self.lyricsStatus = .found
        }
    }

    private func sendLive(_ command: PlayerCommand) {
        guard let app = liveApp else { return }
        let bridge = player
        Task { await bridge.send(command, to: app) }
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
        if isLive {
            isPlaying.toggle()
            holdPlayStateUntil = Date().addingTimeInterval(1.5)   // don't let a stale poll flip it back
            sendLive(.togglePlayPause)
            return
        }
        isPlaying ? pause() : play()
    }

    func seek(to position: TimeInterval) {
        let target = min(currentTrack.duration, max(0, position))
        playbackPosition = target
        guard isLive else { return }
        seekTask?.cancel()
        seekTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(150))
            guard !Task.isCancelled else { return }
            self?.sendLive(.seek(target))
        }
    }

    func selectTrack(_ track: DemoTrack) {
        demoPinned = true
        pinnedKey = lastExternalKey
        liveTrack = nil
        liveKey = ""
        lyricsStatus = .demo
        pause()
        currentTrackID = track.id
        playbackPosition = 0
        play()
    }

    func nextTrack() {
        if isLive { sendLive(.next); return }
        let tracks = DemoTrack.library
        guard let index = tracks.firstIndex(where: { $0.id == currentTrackID }) else { return }
        selectTrack(tracks[(index + 1) % tracks.count])
    }

    func previousTrack() {
        if isLive { sendLive(.previous); return }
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

    deinit { playbackTask?.cancel(); liveTask?.cancel(); seekTask?.cancel() }
}
