import Foundation

/// The ways a line can be filmed.
enum Shot {
    case poster      // a solid block with the key word large
    case giant       // the key word fills the screen, the rest is small print
    case solo        // one word at a time, cut on the voice
    case whisper     // small words alone in a big empty frame
    case echo        // the line repeated down the screen, the copies following the voice
    case depth       // words fly out of the distance and past the camera
    case arc         // words ride a slow wave
    case stairsDown  // each word a step lower
    case stairsUp    // each word a step higher
    case apart       // the line split to opposite ends of the frame
}

/// Everything decided about a line before it is sung.
struct ShotPlan {
    let shot: Shot
    let mood: LineMood
    let key: Int
    let acts: [WordAct?]
    /// How many times this line has been sung already. Repeats come back bigger.
    let repeats: Int
    /// Alternates between lines, so neighbouring shots lean opposite ways.
    let side: Double
}

/// Chooses the shots for a whole song the way an editor would: what the key word does comes first, then the feeling; two
/// neighbouring lines never get the same shot, and a line that comes back (a chorus) keeps the look it had.
enum FeelingDirector {
    static func plan(_ lines: [LyricLine], moods: [LineMood]) -> [ShotPlan] {
        var result: [ShotPlan] = []
        var sung: [String: Int] = [:]
        var looks: [String: Shot] = [:]
        var last: Shot?
        for (index, line) in lines.enumerated() {
            let mood = moods.indices.contains(index) ? moods[index] : .neutral
            let key = LyricMoodAnalyzer.keyIndex(in: line.words, mood: mood)
            let acts = WordAct.acts(for: line.words, mood: mood)
            let text = LyricMoodAnalyzer.clean(line.text)
            let repeats = sung[text] ?? 0
            sung[text] = repeats + 1

            let keyAct = acts.indices.contains(key) ? acts[key] : nil
            let feeling = shots(for: mood.emotion)
            let turned = feeling.indices.map { feeling[($0 + index) % feeling.count] }
            var options = shots(for: keyAct) + turned
            if index > 0, LyricMoodAnalyzer.clean(lines[index - 1].text) == text { options.insert(.echo, at: 0) }
            if let known = looks[text] { options.insert(known, at: 0) }
            let shot = options.first { $0 != last && suits($0, line, key: key) } ?? .poster
            if looks[text] == nil { looks[text] = shot }
            last = shot
            result.append(ShotPlan(shot: shot, mood: mood, key: key, acts: acts, repeats: repeats, side: index % 2 == 0 ? 1 : -1))
        }
        return result
    }

    private static func shots(for act: WordAct?) -> [Shot] {
        guard let act else { return [] }
        switch act {
        case .fall, .down, .drip, .melt: return [.stairsDown, .giant]
        case .rise, .up: return [.stairsUp, .giant]
        case .float, .sway: return [.arc, .depth]
        case .bounce, .spin: return [.arc, .giant]
        case .rush: return [.depth, .poster]
        case .approach, .vanish: return [.depth, .apart]
        case .shrink, .dim: return [.whisper, .apart]
        case .stretch: return [.apart, .giant]
        case .freeze: return [.solo, .whisper]
        case .shatter, .hit, .burn, .rage, .grow: return [.giant, .poster]
        case .beat, .squeeze, .glow, .shiver: return [.giant]
        }
    }

    private static func shots(for emotion: Emotion) -> [Shot] {
        switch emotion {
        case .joy: return [.arc, .poster, .giant]
        case .love: return [.giant, .arc, .whisper, .poster]
        case .sadness: return [.whisper, .stairsDown, .apart, .poster]
        case .anger: return [.poster, .giant, .solo]
        case .calm: return [.whisper, .arc, .depth]
        case .longing: return [.apart, .depth, .whisper]
        case .hype: return [.solo, .poster, .giant, .echo]
        }
    }

    /// Some shots only work for lines of a certain length or speed; reading always comes first.
    private static func suits(_ shot: Shot, _ line: LyricLine, key: Int) -> Bool {
        let count = line.words.count
        guard let first = line.words.first, let last = line.words.last else { return shot == .poster }
        let pace = (last.startTime - first.startTime) / Double(max(1, count - 1))
        switch shot {
        case .poster: return true
        case .giant: return LyricMoodAnalyzer.clean(line.words[key].text).count >= 3 && count <= 9
        case .solo: return count == 1 || (count <= 6 && pace >= 0.32)
        case .whisper: return count <= 9
        case .echo: return count <= 5
        case .depth: return count >= 2 && count <= 8 && pace >= 0.28
        case .arc: return count >= 3 && count <= 7
        case .stairsDown, .stairsUp: return count >= 3 && count <= 6
        case .apart: return count >= 2 && count <= 8
        }
    }
}

/// Keeps the plan for the song being played, so it is worked out once rather than on every frame.
final class FeelingPlanStore {
    private var signature = ""
    private var plans: [ShotPlan] = []

    /// `current` is the line on screen: when the language model finishes reading the song mid-line, that line keeps its shot.
    func plans(for lines: [LyricLine], moods: [LineMood], revision: Int, current: Int) -> [ShotPlan] {
        let song = "\(lines.count)|\(lines.first?.id ?? "")|\(lines.last?.id ?? "")"
        let next = "\(song)|\(revision)"
        guard next != signature else { return plans }
        var fresh = FeelingDirector.plan(lines, moods: moods)
        if signature.hasPrefix(song + "|"), plans.count == fresh.count, current >= 0 {
            for index in max(0, current - 1)...current where plans.indices.contains(index) { fresh[index] = plans[index] }
        }
        plans = fresh
        signature = next
        return plans
    }
}
