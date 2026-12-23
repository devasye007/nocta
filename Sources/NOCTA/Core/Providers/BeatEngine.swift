import Foundation

/// A beat clock for the edge light and covers.
///
/// macOS gives an app no access to the audio a player is making without a Screen Recording permission, so NOCTA can't
/// listen to the beat directly. Instead it works the tempo out from the lyrics (singers land on the beat, so line starts
/// fall on a regular grid), locks a beat grid to the song's own clock, and lets you correct it: tap along to set the
/// tempo exactly, and nudge the timing. The grid is evaluated on every frame, so the beam doesn't stutter.
final class BeatEngine: @unchecked Sendable {
    private(set) var bpm: Double = 0
    private var anchor: Double = 0          // song time of one beat
    private var barOffset = 0               // which beat of the bar is the strong one
    private(set) var confidence: Double = 0
    private(set) var tapped = false
    var shift: Double = 0.04                // seconds added to the song time (set by the Timing slider)
    var latency: Double = 0                 // how long the sound takes to reach the ears

    private var trackID = ""
    private var onsets: [Double] = []       // word starts, for a fallback when there is no grid
    private var wall: Double = 0
    private var position: Double = 0
    private var rate: Double = 0
    private var taps: [Double] = []

    var hasGrid: Bool { bpm > 0 }

    // MARK: Clock

    func update(position: Double, playing: Bool, wall: Double) {
        self.position = position
        self.rate = playing ? 1 : 0
        self.wall = wall
    }

    func songTime(atWall w: Double) -> Double { position + (w - wall) * rate + shift - latency }

    // MARK: Track set-up

    func configure(trackID: String, lines: [LyricLine]) {
        self.trackID = trackID
        taps = []
        tapped = false
        onsets = lines.flatMap { $0.words.map(\.startTime) }.sorted()
        if let saved = UserDefaults.standard.array(forKey: "nocta.beat.\(trackID)") as? [Double], saved.count == 3, saved[0] > 0 {
            bpm = saved[0]; anchor = saved[1]; barOffset = Int(saved[2]); confidence = 1; tapped = true
            return
        }
        estimate(from: lines.map(\.startTime).sorted())
    }

    /// Finds the tempo whose beat grid the line starts agree with most (a circular-mean / Rayleigh test over the tempo range).
    private func estimate(from starts: [Double]) {
        bpm = 0; confidence = 0
        guard starts.count >= 8 else { return }
        let n = Double(starts.count)
        var best: (score: Double, bpm: Double, phase: Double, strength: Double)?
        var candidate = 70.0
        while candidate <= 175 {
            let period = 60 / candidate
            var c = 0.0, s = 0.0
            for t in starts {
                let angle = 2 * Double.pi * t / period
                c += cos(angle); s += sin(angle)
            }
            let strength = (c * c + s * s).squareRoot() / n
            // A mild preference for common tempos, so a half or double of the real tempo doesn't win on a tie.
            let prior = exp(-pow(log(candidate / 112), 2) / (2 * 0.4 * 0.4))
            let score = strength * (0.75 + 0.25 * prior)
            if score > (best?.score ?? 0) { best = (score, candidate, atan2(s, c), strength) }
            candidate += 0.05
        }
        guard let best, best.strength >= max(0.6, (8 / n).squareRoot()) else { return }
        let period = 60 / best.bpm
        bpm = best.bpm
        anchor = (best.phase / (2 * Double.pi)) * period
        confidence = best.strength

        // The strong beat is the one most line starts fall on.
        var counts = [Int](repeating: 0, count: 4)
        for t in starts {
            let beat = Int(((t - anchor) / period).rounded())
            counts[((beat % 4) + 4) % 4] += 1
        }
        barOffset = counts.enumerated().max { $0.element < $1.element }?.offset ?? 0
    }

    // MARK: Tapping

    /// Call on each tap in time with the music. Four taps or more set the tempo and the exact beat position.
    func tap(atWall w: Double) {
        let t = songTime(atWall: w) - shift
        if let last = taps.last, t - last > 2.2 || t < last { taps = [] }
        taps.append(t)
        if taps.count > 10 { taps.removeFirst() }
        guard taps.count >= 4 else { return }
        let gaps = zip(taps.dropFirst(), taps).map { $0 - $1 }.sorted()
        let period = gaps[gaps.count / 2]
        guard period > 0.25, period < 1.2 else { return }
        bpm = 60 / period
        anchor = taps.last ?? t
        barOffset = 0
        confidence = 1
        tapped = true
        UserDefaults.standard.set([bpm, anchor, Double(barOffset)], forKey: "nocta.beat.\(trackID)")
    }

    /// Forget a tapped tempo and go back to the one worked out from the lyrics.
    func resetToAutomatic(lines: [LyricLine]) {
        UserDefaults.standard.removeObject(forKey: "nocta.beat.\(trackID)")
        configure(trackID: trackID, lines: lines)
    }

    // MARK: Output

    /// Beats since the grid's anchor (a smoothly rising number), or nil when there is no grid.
    func beatPosition(atWall w: Double) -> Double? {
        guard bpm > 0 else { return nil }
        return (songTime(atWall: w) - anchor) * bpm / 60
    }

    /// 0...1: a hit on every beat that dies away before the next, the strong beat hitting harder.
    func pulse(atWall w: Double) -> Double {
        guard rate > 0 else { return 0 }
        if let b = beatPosition(atWall: w) {
            let whole = floor(b)
            let fraction = b - whole
            let strong = (((Int(whole) - barOffset) % 4) + 4) % 4 == 0
            return exp(-fraction * 5.2) * (strong ? 1 : 0.68)
        }
        // No tempo found: fall back to the start of each word.
        let t = songTime(atWall: w)
        var low = 0, high = onsets.count
        while low < high {
            let mid = (low + high) / 2
            if onsets[mid] <= t { low = mid + 1 } else { high = mid }
        }
        guard low > 0 else { return 0 }
        return exp(-(t - onsets[low - 1]) * 4.5) * 0.85
    }
}
