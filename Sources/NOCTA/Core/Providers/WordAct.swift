import Foundation

/// What a word physically does on screen, so "falling" falls, "broken" breaks apart and "downhill" tips downhill.
enum WordAct: String, Codable, CaseIterable {
    case fall, rise, down, up, burn, drip, melt, shatter, hit, rush, shiver, rage, beat, squeeze, shrink, grow, stretch
    case glow, dim, sway, bounce, float, freeze, spin, approach, vanish

    private static let vocabulary: [WordAct: String] = [
        .fall: "fall fell fallen drop sink sank low lower under beneath below collapse ground floor gravity heavy bury stumble trip tumble gir gira girna",
        .rise: "rise rose risen high higher highest fly flew flight climb lift wing above heaven top tower soar launch raise wake woke awake sunrise jet plane rocket udd udta udaan",
        .down: "down downhill hill slope slide slip lean downtown downward bend bow neeche",
        .up: "up uphill upward mountain stairs ladder upar",
        .burn: "fire burn burnt flame heat hot blaze ash ashes smoke hell fever lit ignite spark torch summer aag jal jalna",
        .drip: "cry cried tear rain bleed bled weep wept drown wet pour river flood storm drink drunk whiskey wine aansu barsaat baarish rona roya",
        .melt: "melt slow slowly sweat honey sweet soft softly tired lazy drug high weak wax butter",
        .shatter: "break broke broken shatter crash crack torn tore ruin destroy destroyed smash fracture pieces apart divide split burst explode bomb glass wreck shattered toota tuta tut tod toda",
        .hit: "hit punch knock slam bang kick fight fought war shot shoot gun bullet strike struck stab knife boom push throw threw",
        .rush: "run ran fast faster race chase drive drove ride rode hurry rush car road highway quick speed train wind go went escape bhaag chal",
        .shiver: "cold ice freeze froze frozen shake shook shiver afraid scared fear nervous tremble winter snow december ghost haunt monster darr thand",
        .rage: "hate angry anger rage mad damn scream shout yell liar lie lied enemy devil evil kill killed revenge crazy insane wild gussa",
        .beat: "heart heartbeat love alive life live baby darling dil pyaar pyar ishq mohabbat dhadkan jaan zindagi",
        .squeeze: "hold held hug touch close closer together kiss tight us arms hand hands embrace pressure paas saath gale",
        .shrink: "alone lonely small little less whisper quiet silence silent hide hid nothing empty nobody tiny shy lonesome hollow tanha akela khamoshi",
        .grow: "loud louder big bigger biggest everything world power powerful strong stronger huge giant king queen god more most believe universe duniya",
        .stretch: "long far forever always distance miles wide reach endless infinity ever never space across years eternity hamesha",
        .glow: "light shine shone star sun sunshine gold golden bright glow diamond moon beautiful pretty magic shimmer sparkle perfect neon city morning day roshni chand sitara sitare",
        .dim: "dark darkness night midnight shadow black blind blackout tonight blue raat andhera",
        .sway: "dance swing move groove music beat rhythm wave sing sang song sea ocean boat play melody nach nacho gaana",
        .bounce: "jump happy laugh joy smile fun party celebrate yeah hop bounce hey alright friday khushi",
        .float: "dream float cloud sky drift breathe breath air sleep slept fall-asleep imagine balloon feather angel wish khwab sapna aasman",
        .freeze: "stop wait still stay stuck stand stood remain pause ruk intezaar thehar",
        .spin: "turn spin spun round around dizzy circle roll twist head mind confused whirl",
        .approach: "come came coming find found arrive here near meet met start begin began born open hello see saw look remember aaja aao",
        .vanish: "gone disappear fade lost lose leave left goodbye forget forgot away dead die died death end over without miss missing past alvida judai yaad maut"
    ]

    private static let table: [String: WordAct] = {
        var result: [String: WordAct] = [:]
        for act in allCases {
            for word in (vocabulary[act] ?? "").split(separator: " ") where result[String(word)] == nil { result[String(word)] = act }
        }
        return result
    }()

    /// The action a word names, also recognising its other forms ("breaking", "stars", "danced", "runnin'").
    static func of(_ text: String) -> WordAct? {
        let word = LyricMoodAnalyzer.clean(text)
        guard word.count > 1 else { return nil }
        if let act = table[word] { return act }
        for ending in ["ing", "in", "ed", "es", "er", "ly", "s", "d", "y"] where word.hasSuffix(ending) && word.count - ending.count >= 3 {
            let stem = String(word.dropLast(ending.count))
            if let act = table[stem] ?? table[stem + "e"] { return act }
            if let last = stem.last, stem.dropLast().last == last, let act = table[String(stem.dropLast())] { return act }
        }
        return nil
    }

    /// What each word of a line does. Words that name an action always perform it; the language model fills in the rest.
    static func acts(for words: [LyricWord], mood: LineMood) -> [WordAct?] {
        words.map { of($0.text) ?? mood.acts[LyricMoodAnalyzer.clean($0.text)] }
    }
}
