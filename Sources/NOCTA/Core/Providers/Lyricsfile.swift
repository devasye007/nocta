import Foundation

/// Reads LRCLIB's Lyricsfile format (a small, fixed subset of YAML), which carries the real time of every word.
enum Lyricsfile {
    private struct RawWord { var text = ""; var start: Double?; var end: Double? }
    private struct RawLine { var text = ""; var start: Double?; var end: Double?; var words: [RawWord] = [] }

    /// The lines. With `needsWords`, an empty list unless most of them have word timings.
    static func parse(_ source: String, needsWords: Bool = true) -> [LyricLine] {
        let raw = read(source).filter { ($0.start ?? $0.words.first?.start) != nil }
        guard !raw.isEmpty, !needsWords || raw.filter({ !$0.words.isEmpty }).count * 10 >= raw.count * 6 else { return [] }
        var lines: [LyricLine] = []
        for (index, item) in raw.enumerated() {
            let start = item.start ?? item.words[0].start ?? 0
            let next = index + 1 < raw.count ? (raw[index + 1].start ?? raw[index + 1].words.first?.start) : nil
            let end = max(start + 0.2, item.end ?? next ?? start + 4)
            let words = join(item.words, lineEnd: end)
            if words.isEmpty {
                let tokens = item.text.split(separator: " ").map(String.init)
                guard !tokens.isEmpty else { continue }
                lines.append(LyricLine(startTime: start, endTime: end, words: WordTimer.spread(tokens, from: start, over: (end - start) * (item.end == nil ? 0.9 : 0.96))))
            } else {
                lines.append(LyricLine(startTime: min(start, words[0].startTime), endTime: end, words: words, exact: true))
            }
        }
        return lines.sorted { $0.startTime < $1.startTime }
    }

    /// Entries can be parts of a word ("beau", "tiful "); a word ends where the text has a space.
    private static func join(_ parts: [RawWord], lineEnd: Double) -> [LyricWord] {
        var result: [LyricWord] = []
        var text = ""
        var start: Double?
        var marks: [Double] = []
        for (index, part) in parts.enumerated() {
            guard let time = part.start else { continue }
            let next = index + 1 < parts.count ? parts[index + 1].start : nil
            if part.text.hasPrefix(" "), !text.isEmpty, let begun = start {
                result.append(LyricWord(text: text, startTime: begun, endTime: max(begun, time), marks: marks.count > 2 ? marks : nil))
                text = ""; start = nil; marks = []
            }
            marks += [Double(text.count), time]      // the voice reaches this letter now
            text += part.text.trimmingCharacters(in: .whitespaces)
            if start == nil { start = time }
            if part.text.hasSuffix(" ") || index == parts.count - 1, !text.isEmpty, let begun = start {
                let end = part.end ?? next ?? lineEnd
                result.append(LyricWord(text: text, startTime: begun, endTime: max(begun + 0.05, end), marks: marks.count > 2 ? marks : nil))
                text = ""; start = nil; marks = []
            }
        }
        return result
    }

    private static func read(_ source: String) -> [RawLine] {
        var lines: [RawLine] = []
        var inside = false
        var lineIndent = -1
        var wordIndent = -1
        for row in source.components(separatedBy: "\n") {
            let row = row.hasSuffix("\r") ? String(row.dropLast()) : row
            let indent = row.prefix(while: { $0 == " " }).count
            var body = String(row.dropFirst(indent))
            if body.isEmpty || body.hasPrefix("#") { continue }
            if !inside {
                if indent == 0, body.hasPrefix("lines:") { inside = true }
                continue
            }
            let isItem = body.hasPrefix("- ")
            if indent == 0, !isItem { break }          // the next section of the file
            var inWord = wordIndent >= 0 && indent > wordIndent
            if isItem {
                if lineIndent < 0 { lineIndent = indent }
                if indent == lineIndent {
                    lines.append(RawLine())
                    wordIndent = -1
                    inWord = false
                } else {
                    guard !lines.isEmpty else { continue }
                    wordIndent = indent
                    lines[lines.count - 1].words.append(RawWord())
                    inWord = true
                }
                body = String(body.dropFirst(2)).trimmingCharacters(in: .whitespaces)
            }
            guard !lines.isEmpty, let colon = body.firstIndex(of: ":") else { continue }
            let key = String(body[..<colon])
            let value = scalar(String(body[body.index(after: colon)...]))
            let last = lines.count - 1
            if inWord, !lines[last].words.isEmpty {
                let w = lines[last].words.count - 1
                switch key {
                case "text": lines[last].words[w].text = value
                case "start_ms": lines[last].words[w].start = Double(value).map { $0 / 1000 }
                case "end_ms": lines[last].words[w].end = Double(value).map { $0 / 1000 }
                default: break
                }
            } else {
                switch key {
                case "text": lines[last].text = value
                case "start_ms": lines[last].start = Double(value).map { $0 / 1000 }
                case "end_ms": lines[last].end = Double(value).map { $0 / 1000 }
                default: break
                }
            }
        }
        return lines
    }

    private static func scalar(_ raw: String) -> String {
        let text = raw.trimmingCharacters(in: .whitespaces)
        if text.count >= 2, text.hasPrefix("'"), text.hasSuffix("'") {
            return String(text.dropFirst().dropLast()).replacingOccurrences(of: "''", with: "'")
        }
        if text.count >= 2, text.hasPrefix("\""), text.hasSuffix("\"") {
            // Double-quoted YAML text escapes the same way as JSON.
            if let data = text.data(using: .utf8),
               let value = try? JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed) as? String { return value }
            return String(text.dropFirst().dropLast())
        }
        return text
    }
}

/// Estimates word times inside a line when only the line's start is known: longer words take longer to sing, commas are
/// breaths, the last word is held, and the speed comes from the song itself rather than one speed for every song.
enum WordTimer {
    static func syllables(_ word: String) -> Double {
        let letters = Array(word.lowercased().filter(\.isLetter))
        guard !letters.isEmpty else { return 1 }
        guard word.unicodeScalars.allSatisfy({ $0.value < 0x0250 || (0x2000...0x206F).contains($0.value) }) else { return Double(letters.count) }
        let vowels: Set<Character> = ["a", "e", "i", "o", "u", "y", "á", "é", "í", "ó", "ú", "ü", "à", "è", "ê", "â", "ô", "î", "ä", "ö"]
        var count = 0
        var wasVowel = false
        for letter in letters {
            let isVowel = vowels.contains(letter)
            if isVowel && !wasVowel { count += 1 }
            wasVowel = isVowel
        }
        if count > 1, letters.last == "e", !vowels.contains(letters[letters.count - 2]), letters[letters.count - 2] != "l" { count -= 1 }
        return Double(max(1, count))
    }

    private static func weights(_ tokens: [String]) -> [Double] {
        tokens.enumerated().map { index, token in
            var weight = syllables(token) + 0.35
            if let mark = token.last, ",;.!?)".contains(mark) { weight += 0.5 }
            if index == tokens.count - 1 { weight += 0.6 }
            return weight
        }
    }

    static func spread(_ tokens: [String], from start: Double, over sung: Double) -> [LyricWord] {
        let shares = weights(tokens)
        let total = max(0.1, shares.reduce(0, +))
        var cursor = start
        return zip(tokens, shares).map { token, share in
            let length = sung * share / total
            defer { cursor += length }
            return LyricWord(text: token, startTime: cursor, endTime: cursor + length)
        }
    }

    /// Seconds per syllable in this song. Lines often end in a rest, so the tighter lines show the real singing speed.
    static func pace(_ lines: [(tokens: [String], gap: Double)]) -> Double {
        let rates = lines.filter { $0.tokens.count > 1 && $0.gap > 0.4 }.map { $0.gap / weights($0.tokens).reduce(0, +) }.sorted()
        guard rates.count >= 4 else { return 0.26 }
        return min(0.6, max(0.1, rates[rates.count * 35 / 100]))
    }

    static func sungLength(_ tokens: [String], gap: Double, pace: Double) -> Double {
        min(max(gap, 0.4) * 0.97, max(0.5, weights(tokens).reduce(0, +) * pace))
    }
}
