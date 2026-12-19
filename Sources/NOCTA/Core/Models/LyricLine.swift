import Foundation

struct LyricWord: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let startTime: TimeInterval
    let endTime: TimeInterval
}

struct LyricLine: Identifiable, Equatable {
    let id = UUID()
    let words: [LyricWord]
}
