import Foundation
import NaturalLanguage
import SwiftUI

/// The feeling of a line of lyrics, used to tint and steer the visuals.
enum Emotion: String, CaseIterable {
    case joy, love, sadness, anger, calm, longing, hype

    var title: String {
        switch self {
        case .joy: "Joyful"
        case .love: "Romantic"
        case .sadness: "Heartbroken"
        case .anger: "Intense"
        case .calm: "Calm"
        case .longing: "Longing"
        case .hype: "Electric"
        }
    }

    var hex: String {
        switch self {
        case .joy: "#FFC857"
        case .love: "#FF5C93"
        case .sadness: "#4A6FD6"
        case .anger: "#FF3B30"
        case .calm: "#3FC5B8"
        case .longing: "#8E6BFF"
        case .hype: "#FF6A3D"
        }
    }

    var color: Color { Color(hex: hex) }
}

struct LineMood: Equatable {
    /// -1 (dark, sad) ... +1 (bright, happy)
    var valence: Double
    /// 0 (still) ... 1 (intense)
    var arousal: Double
    var emotion: Emotion
    /// The word that carries the meaning, and what words should do, when the language model has read the line.
    var keyWord: String? = nil
    var acts: [String: WordAct] = [:]
    /// Where the line takes place, when the language model could tell.
    var scene: LyricTheme? = nil

    static let neutral = LineMood(valence: 0, arousal: 0.35, emotion: .calm)
}

/// Reads the feeling of each lyric line: Apple's on-device sentiment model, plus a word list for emotions and energy
/// (the model alone is too coarse for short, poetic lines).
enum LyricMoodAnalyzer {
    private static let positive: Set<String> = ["love", "happy", "joy", "smile", "smiling", "laugh", "alive", "free", "freedom", "shine", "shining", "bright", "golden", "sun", "sunshine", "beautiful", "perfect", "dream", "dreams", "good", "best", "heaven", "paradise", "dance", "dancing", "celebrate", "party", "kiss", "hold", "together", "forever", "light", "glow", "warm", "sweet", "wonderful", "amazing", "hope", "win", "gold", "sunrise", "fly", "flying"]
    private static let negative: Set<String> = ["cry", "crying", "tears", "tear", "alone", "lonely", "pain", "hurt", "hurts", "broken", "break", "goodbye", "gone", "lost", "lose", "dead", "die", "dying", "death", "dark", "darkness", "hate", "empty", "cold", "fall", "falling", "fear", "afraid", "sorry", "regret", "miss", "missing", "blue", "rain", "storm", "never", "nothing", "leave", "left", "sad", "sorrow", "bleed", "scars", "demons", "hell", "drown", "drowning"]
    private static let highEnergy: Set<String> = ["fire", "burn", "burning", "run", "running", "jump", "scream", "screaming", "loud", "wild", "crazy", "fight", "war", "rage", "angry", "kill", "shout", "explode", "thunder", "lightning", "party", "dance", "dancing", "move", "bass", "beat", "drop", "hands", "tonight", "go", "now", "fast", "electric", "power", "rise", "heart"]
    private static let lowEnergy: Set<String> = ["slow", "quiet", "soft", "softly", "sleep", "dream", "calm", "still", "breathe", "whisper", "gentle", "drift", "drifting", "float", "floating", "silence", "rest", "peace", "easy", "lazy", "fade", "moon", "stars", "night"]

    private static let emotionWords: [Emotion: Set<String>] = [
        .love: ["love", "loving", "heart", "kiss", "baby", "darling", "lover", "romance", "desire", "touch", "mine", "yours", "adore", "babe", "hold", "beautiful", "pyaar", "pyar", "ishq", "mohabbat", "dil", "jaan", "sanam", "प्यार", "इश्क़", "इश्क", "दिल", "मोहब्बत"],
        .sadness: ["dard", "aansu", "gham", "tanha", "tanhai", "judai", "akela", "toota", "दर्द", "आँसू", "तन्हा", "जुदाई", "cry", "crying", "tears", "alone", "lonely", "pain", "hurt", "broken", "goodbye", "gone", "lost", "empty", "sorrow", "sad", "regret", "grief", "rain", "blue", "bleed", "die", "dying"],
        .anger: ["hate", "rage", "angry", "fight", "war", "kill", "burn", "fire", "scream", "lies", "liar", "revenge", "enemy", "damn", "hell", "destroy", "blame"],
        .joy: ["happy", "joy", "smile", "laugh", "sunshine", "sun", "celebrate", "alive", "free", "freedom", "good", "wonderful", "shine", "golden", "summer", "bright", "sunrise", "khushi", "muskaan", "ख़ुशी", "खुशी"],
        .calm: ["calm", "quiet", "soft", "gentle", "peace", "breathe", "ocean", "sea", "float", "drift", "still", "slow", "silence", "easy", "water", "waves"],
        .longing: ["yaad", "yaadein", "intezaar", "kaash", "याद", "इंतज़ार", "काश", "miss", "missing", "wish", "wishing", "remember", "memory", "memories", "maybe", "someday", "wait", "waiting", "far", "away", "distance", "again", "yesterday", "dream", "dreams"],
        .hype: ["dance", "dancing", "party", "club", "jump", "crowd", "bass", "beat", "drop", "tonight", "loud", "wild", "crazy", "hands", "move", "energy", "electric"]
    ]

    private static let vague: Set<String> = ["away", "again", "far", "hold", "go", "now", "good", "still", "slow", "easy", "night", "move", "turn", "if", "could", "dream", "dreams", "feel", "light", "up", "heart", "free", "alive"]

    /// The feeling a single word carries by itself ("tears" is sad, "fire" is angry...), or nil for ordinary words.
    static func keyEmotion(of text: String) -> Emotion? {
        guard let word = tokens(text).first, word.count > 2, !vague.contains(word) else { return nil }
        for emotion in Emotion.allCases where emotionWords[emotion]?.contains(word) == true { return emotion }
        if negative.contains(word) { return .sadness }
        if positive.contains(word) { return .joy }
        if highEnergy.contains(word) { return .hype }
        return nil
    }

    /// A word lowercased with its punctuation removed.
    static func clean(_ text: String) -> String { tokens(text).joined() }

    private static let filler: Set<String> = ["the", "a", "an", "and", "or", "but", "of", "to", "in", "on", "at", "is", "it", "its", "i", "im", "ive", "you", "your", "youre", "me", "my", "we", "he", "she", "they", "that", "this", "with", "for", "be", "was", "are", "so", "do", "dont", "oh", "ooh", "yeah", "hey", "na", "la", "just", "when", "what", "if", "all", "can", "ill", "from", "like", "ki", "ka", "ke", "hai", "main", "tu", "mein", "se", "ko"]

    /// Which word of a line to build the picture around.
    static func keyIndex(in words: [LyricWord], mood: LineMood) -> Int {
        let cleaned = words.map { clean($0.text) }
        if let key = mood.keyWord, let index = cleaned.lastIndex(of: clean(key)) { return index }
        if let index = words.lastIndex(where: { keyEmotion(of: $0.text) == mood.emotion }) { return index }
        if let index = words.lastIndex(where: { keyEmotion(of: $0.text) != nil || WordAct.of($0.text) != nil }) { return index }
        let candidates = cleaned.indices.filter { !filler.contains(cleaned[$0]) }
        return candidates.max { cleaned[$0].count < cleaned[$1].count } ?? max(0, words.count - 1)
    }

    private static func tokens(_ text: String) -> [String] {
        text.lowercased().components(separatedBy: CharacterSet.letters.inverted).filter { !$0.isEmpty }
    }

    private static func sentiment(_ text: String) -> Double {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return 0 }
        let tagger = NLTagger(tagSchemes: [.sentimentScore])
        tagger.string = trimmed
        let tag = tagger.tag(at: trimmed.startIndex, unit: .paragraph, scheme: .sentimentScore).0
        return max(-1, min(1, Double(tag?.rawValue ?? "0") ?? 0))
    }

    static func analyze(_ lines: [LyricLine]) -> [LineMood] {
        guard !lines.isEmpty else { return [] }
        let texts = lines.map(\.text)
        var result: [LineMood] = []
        for (index, line) in lines.enumerated() {
            let words = tokens(texts[index])
            let count = Double(max(1, words.count))

            // Valence: the language model on this line and on its stanza (three lines), plus the word list.
            let own = sentiment(texts[index])
            let window = (max(0, index - 1)...min(lines.count - 1, index + 1)).map { texts[$0] }.joined(separator: " ")
            let stanza = sentiment(window)
            let goodWords = Double(words.filter { positive.contains($0) }.count)
            let badWords = Double(words.filter { negative.contains($0) }.count)
            let lexicon = (goodWords - badWords) / count
            let valence = max(-1, min(1, own * 0.45 + stanza * 0.25 + lexicon * 1.1))

            // Arousal: energetic words, exclamation, how fast the line is sung, and how strongly it feels either way.
            let loud = Double(words.filter { highEnergy.contains($0) }.count) / count
            let soft = Double(words.filter { lowEnergy.contains($0) }.count) / count
            let duration = max(0.6, line.endTime - line.startTime)
            let pace = min(1, Double(words.count) / duration / 3.0)
            let shout = texts[index].contains("!") ? 0.18 : 0
            let arousal = max(0, min(1, 0.28 + loud * 0.9 - soft * 0.5 + pace * 0.28 + shout + abs(valence) * 0.18))

            // Emotion: whichever list the words hit most, otherwise read it from the valence/arousal plane.
            var bestEmotion: Emotion?
            var bestHits = 0
            for emotion in Emotion.allCases {
                let list = emotionWords[emotion] ?? []
                let hits = words.filter { list.contains($0) }.count
                if hits > bestHits { bestEmotion = emotion; bestHits = hits }
            }
            let emotion: Emotion
            if let bestEmotion {
                emotion = bestEmotion
            } else if valence > 0.2 {
                emotion = arousal > 0.55 ? .hype : .joy
            } else if valence < -0.2 {
                emotion = arousal > 0.6 ? .anger : .sadness
            } else {
                emotion = arousal > 0.55 ? .hype : (arousal < 0.3 ? .calm : .longing)
            }
            result.append(LineMood(valence: valence, arousal: arousal, emotion: emotion))
        }
        return result
    }
}
