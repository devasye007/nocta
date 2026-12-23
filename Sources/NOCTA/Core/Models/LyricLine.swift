import Foundation

struct LyricWord: Identifiable, Equatable, Codable {
    var id: String { "\(text)-\(startTime)" }
    let text: String
    let startTime: TimeInterval
    let endTime: TimeInterval
    /// Real times inside the word, as letter, time, letter, time... (see `LetterTiming`).
    var marks: [Double]? = nil
}

struct LyricLine: Identifiable, Equatable, Codable {
    var id: String { "\(startTime)-\(words.first?.text ?? "")" }
    let startTime: TimeInterval
    let endTime: TimeInterval
    let words: [LyricWord]
    /// True when the word times are real ones rather than estimates.
    var exact: Bool? = nil
    /// Who to credit, when it isn't LRCLIB.
    var source: String? = nil

    var text: String { words.map(\.text).joined(separator: " ") }
}

struct DemoTrack: Identifiable, Equatable {
    let id: String
    let title: String
    let artist: String
    let album: String
    let duration: TimeInterval
    let artworkSymbol: String
    let artworkColors: [String]
    let lyrics: [LyricLine]
    var artworkURL: URL? = nil

    static let library: [DemoTrack] = [
        DemoTrack(id: "midnight", title: "Midnight City", artist: "M83", album: "Hurry Up, We're Dreaming", duration: 210, artworkSymbol: "moon.stars.fill", artworkColors: ["#6250A5", "#183D59"], lyrics: makeLyrics(["Waiting in the car", "Waiting for the ride in the dark", "The night city grows", "Look at the horizon glow", "Waiting in the car"], start: 0)),
        DemoTrack(id: "afterglow", title: "Afterglow", artist: "NOCTA Sessions", album: "Volume One", duration: 184, artworkSymbol: "sparkles", artworkColors: ["#A35C78", "#3C315E"], lyrics: makeLyrics(["Let the quiet take its time", "We are somewhere in between", "Every light becomes a sign", "Drifting through a violet dream"], start: 0)),
        DemoTrack(id: "weightless", title: "Weightless", artist: "NOCTA Sessions", album: "Volume One", duration: 196, artworkSymbol: "cloud.fill", artworkColors: ["#477C91", "#252C55"], lyrics: makeLyrics(["Nothing pulling us below", "Take a breath and let it go", "All the colours move in slow", "We are weightless as we go"], start: 0))
    ]

    private static func makeLyrics(_ phrases: [String], start: TimeInterval) -> [LyricLine] {
        phrases.enumerated().map { index, phrase in
            let lineStart = start + Double(index) * 5.2
            let tokens = phrase.split(separator: " ").map(String.init)
            let words = tokens.enumerated().map { wordIndex, token in
                let wordStart = lineStart + Double(wordIndex) * 0.62
                return LyricWord(text: token, startTime: wordStart, endTime: wordStart + 0.62)
            }
            return LyricLine(startTime: lineStart, endTime: lineStart + 4.8, words: words)
        }
    }
}
