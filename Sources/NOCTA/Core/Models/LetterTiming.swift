import Foundation

/// When each letter of a word is sung. Words are shown whole; this keeps what moves inside them (a karaoke fill, a held note, typing)
/// in step with the voice.
extension LyricWord {
    /// Points the voice is known to pass: (letters sung so far, time). Real syllable times where the lyrics have them.
    private var points: [(letter: Double, time: Double)] {
        guard let marks, marks.count >= 4 else { return [(0, startTime)] }
        return stride(from: 0, to: marks.count - 1, by: 2).map { (marks[$0], marks[$0 + 1]) }
    }

    /// The moment letter `index` of `count` starts. `count` can differ from the text's length when a word is drawn as one shape.
    func time(ofLetter index: Int, of count: Int) -> Double {
        let length = Double(max(1, text.count))
        let at = Double(index) / Double(max(1, count)) * length
        let known = points
        var step = 0
        while step + 1 < known.count, known[step + 1].letter <= at { step += 1 }
        let from = known[step]
        let last = step + 1 >= known.count
        let toLetter = last ? length : known[step + 1].letter
        let toTime = last ? endTime : known[step + 1].time
        let letters = max(1, toLetter - from.letter)
        // A held note is held on its vowel: the letters arrive at speaking speed at most, not smeared over the whole note.
        let span = max(0.02, min(toTime - from.time, 0.12 + 0.13 * letters))
        return from.time + span * (at - from.letter) / letters
    }

    /// How many letters have been sung at `position`, with the part of the one being sung now.
    func lettersSung(at position: Double) -> Double {
        let count = max(1, text.count)
        guard position > startTime else { return 0 }
        for index in 0..<count {
            let begins = time(ofLetter: index, of: count)
            guard position >= begins else { return Double(index) }
            let ends = index + 1 < count ? time(ofLetter: index + 1, of: count) : begins + 0.07
            if position < ends { return Double(index) + (position - begins) / max(0.01, ends - begins) }
        }
        return Double(count)
    }

    func progress(at position: Double) -> Double { lettersSung(at: position) / Double(max(1, text.count)) }
}
