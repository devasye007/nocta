import Foundation

/// Finds the beats in sound as it plays, and how loud each part of it is. Works through the sound in 10 ms steps: a beat is a
/// sudden jump in the bass (a kick) or in the upper mids (a snare, clap or pluck) over what was playing just before. Jumps are
/// measured against how loud the song is, so quiet hi-hats don't count and the volume makes no difference.
struct BeatDetector {
    /// What was heard in one step.
    struct Step {
        var time = 0.0
        /// 1 at a beat, dying away until the next.
        var pulse = 0.0
        /// Bass, low mids, mids, high mids, highs: 0 (silent) to 1 (as loud as this song gets).
        var levels = SIMD8<Float>(repeating: 0)
        var heard = false
    }

    private let rate: Double
    private let size: Int
    private var filled = 0
    // Filters: running averages at rising pitches; the difference between two neighbours is one band.
    private var low = [Double](repeating: 0, count: 5)
    private var follow: [Double]
    private var energy = [Double](repeating: 0, count: 5)
    private var bass = 0.0, under4000 = 0.0, under600 = 0.0
    private var bassEnergy = 0.0, snareEnergy = 0.0, wholeEnergy = 0.0
    private let speed150: Double, speed600: Double, speed4000: Double
    // Memory between steps.
    private var loud = 0.002, started = false
    private var usualBass = 0.0, usualSnare = 0.0
    private var peakBass = 0.35, peakSnare = 0.6
    private var lastBass = 0.0, lastSnare = 0.0
    private var sinceBeat = 9.0, pulse = 0.0
    private var loudest = [Double](repeating: 0.02, count: 5)
    private var smooth = [Double](repeating: 0, count: 5)

    init(rate: Double) {
        self.rate = rate
        size = max(64, Int(rate * 0.01))
        func speed(_ hertz: Double) -> Double { 1 - exp(-2 * Double.pi * hertz / rate) }
        follow = [speed(150), speed(400), speed(1200), speed(4000), 1]
        speed150 = speed(150)
        speed600 = speed(600)
        speed4000 = speed(4000)
    }

    /// Takes one sample; returns a step whenever 10 ms are complete.
    mutating func hear(_ sample: Double) -> Step? {
        var under = 0.0
        for band in 0..<5 {
            low[band] += follow[band] * (sample - low[band])
            let part = low[band] - under
            under = low[band]
            energy[band] += part * part
        }
        bass += speed150 * (low[0] - bass)
        bassEnergy += bass * bass
        under4000 += speed4000 * (sample - under4000)
        under600 += speed600 * (under4000 - under600)
        let snare = under4000 - under600
        snareEnergy += snare * snare
        wholeEnergy += sample * sample
        filled += 1
        guard filled >= size else { return nil }
        return finish()
    }

    private mutating func finish() -> Step {
        let count = Double(filled)
        loud = max(loud * exp(-0.01 / 6), (wholeEnergy / count).squareRoot())
        let quiet = 0.01 * loud + 1e-5
        let nowBass = log(quiet + (bassEnergy / count).squareRoot())
        let nowSnare = log(quiet + (snareEnergy / count).squareRoot())
        if !started { usualBass = nowBass; usualSnare = nowSnare; started = true }
        let jumpBass = max(0, nowBass - usualBass)
        let jumpSnare = max(0, nowSnare - usualSnare)
        let settle = 1 - exp(-0.01 / 0.09)
        usualBass += settle * (nowBass - usualBass)
        usualSnare += settle * (nowSnare - usualSnare)
        let fade = exp(-0.01 / 5)
        peakBass = max(peakBass * fade, jumpBass, 0.35)
        peakSnare = max(peakSnare * fade, jumpSnare, 0.6)
        let kick = jumpBass / peakBass > 0.45 && jumpBass >= lastBass && (bassEnergy / count).squareRoot() > 0.08 * loud
        let snare = jumpSnare / peakSnare > 0.65 && jumpSnare >= lastSnare
        lastBass = jumpBass
        lastSnare = jumpSnare
        sinceBeat += 0.01
        pulse *= exp(-0.01 * 5.6)
        if kick || snare, sinceBeat > 0.2 {
            pulse = max(pulse, 0.55 + 0.45 * min(1, max(jumpBass / peakBass, jumpSnare / peakSnare)))
            sinceBeat = 0
        }

        var step = Step()
        step.pulse = pulse
        for band in 0..<5 {
            let level = (energy[band] / count).squareRoot()
            if level > 0.0004 { step.heard = true }
            loudest[band] = max(loudest[band] * exp(-0.01 / 9), max(level, 0.004))
            let target = level / loudest[band]
            smooth[band] += (target - smooth[band]) * (target > smooth[band] ? 0.55 : 0.10)   // quick up, slow down
            step.levels[band] = Float(smooth[band])
            energy[band] = 0
        }
        bassEnergy = 0
        snareEnergy = 0
        wholeEnergy = 0
        filled = 0
        return step
    }
}
