import Foundation

/// Fetches time-synced lyrics from LRCLIB (line-level timing) and estimates word timing inside each line.
struct LRCLibClient {
    private struct Entry: Decodable {
        let syncedLyrics: String?
        let duration: Double?
    }

    func fetch(title: String, artist: String, album: String?, duration: TimeInterval) async -> [LyricLine] {
        let cleanTitle = TitleCleaner.cleanTitle(title)
        let firstArtist = TitleCleaner.primaryArtist(artist)

        var attempts: [(title: String, artist: String, album: String?)] = [(title, artist, album)]
        for candidate in [(cleanTitle, artist), (cleanTitle, firstArtist)] {
            if !attempts.contains(where: { $0.title == candidate.0 && $0.artist == candidate.1 }) {
                attempts.append((candidate.0, candidate.1, nil))
            }
        }

        var lrc: String?
        for attempt in attempts {
            lrc = await exact(title: attempt.title, artist: attempt.artist, album: attempt.album, duration: duration)
            if lrc != nil { break }
        }
        if lrc == nil {
            lrc = await search([URLQueryItem(name: "track_name", value: cleanTitle), URLQueryItem(name: "artist_name", value: firstArtist)], duration: duration)
        }
        if lrc == nil {
            lrc = await search([URLQueryItem(name: "q", value: "\(cleanTitle) \(firstArtist)")], duration: duration)
        }
        guard let lrc else { return [] }
        return Self.parse(lrc, trackDuration: duration)
    }

    private func request(_ path: String, _ items: [URLQueryItem]) async -> Data? {
        var components = URLComponents(string: "https://lrclib.net/api/\(path)")!
        components.queryItems = items
        guard let url = components.url else { return nil }
        var request = URLRequest(url: url, timeoutInterval: 8)
        request.setValue("NOCTA/0.1 (personal use)", forHTTPHeaderField: "User-Agent")
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return data
    }

    private func exact(title: String, artist: String, album: String?, duration: TimeInterval) async -> String? {
        var items = [URLQueryItem(name: "track_name", value: title), URLQueryItem(name: "artist_name", value: artist)]
        if let album, !album.isEmpty { items.append(URLQueryItem(name: "album_name", value: album)) }
        if duration > 0 { items.append(URLQueryItem(name: "duration", value: String(Int(duration.rounded())))) }
        guard let data = await request("get", items),
              let entry = try? JSONDecoder().decode(Entry.self, from: data),
              let lrc = entry.syncedLyrics, !lrc.isEmpty else { return nil }
        return lrc
    }

    /// Search results are only accepted if their length is close to the playing track's, so we don't show the wrong song's lyrics.
    private func search(_ items: [URLQueryItem], duration: TimeInterval) async -> String? {
        guard let data = await request("search", items),
              let entries = try? JSONDecoder().decode([Entry].self, from: data) else { return nil }
        let candidates = entries.filter { !($0.syncedLyrics ?? "").isEmpty }
        guard duration > 0 else { return candidates.first?.syncedLyrics }
        func gap(_ entry: Entry) -> Double { abs((entry.duration ?? duration) - duration) }
        // Prefer a near-exact length; otherwise take the closest within 15 s (a different cut of the same song).
        for tolerance in [5.0, 15.0] {
            if let match = candidates.filter({ gap($0) <= tolerance }).min(by: { gap($0) < gap($1) }) {
                return match.syncedLyrics
            }
        }
        return nil
    }

    static func parse(_ lrc: String, trackDuration: TimeInterval) -> [LyricLine] {
        var stamped: [(time: TimeInterval, text: String)] = []
        for raw in lrc.split(whereSeparator: \.isNewline) {
            var rest = Substring(raw)
            var times: [TimeInterval] = []
            while rest.hasPrefix("["), let close = rest.firstIndex(of: "]") {
                let tag = rest[rest.index(after: rest.startIndex)..<close].split(separator: ":")
                if tag.count == 2, let minutes = Double(tag[0]), let seconds = Double(tag[1]) {
                    times.append(minutes * 60 + seconds)
                } else if times.isEmpty {
                    break
                }
                rest = rest[rest.index(after: close)...]
            }
            let text = rest.trimmingCharacters(in: .whitespaces)
            for time in times { stamped.append((time, text)) }
        }
        stamped.sort { $0.time < $1.time }

        var lines: [LyricLine] = []
        for (index, entry) in stamped.enumerated() where !entry.text.isEmpty {
            let nextTime = index + 1 < stamped.count ? stamped[index + 1].time : (trackDuration > entry.time ? trackDuration : entry.time + 4)
            let tokens = entry.text.split(separator: " ").map(String.init)
            guard !tokens.isEmpty else { continue }
            let weights = tokens.map { Double($0.count + 1) }
            let totalWeight = weights.reduce(0, +)
            let sung = min(max(nextTime - entry.time, 0.5), max(1.2, totalWeight * 0.09))
            var cursor = entry.time
            let words = zip(tokens, weights).map { token, weight -> LyricWord in
                let length = sung * weight / totalWeight
                defer { cursor += length }
                return LyricWord(text: token, startTime: cursor, endTime: cursor + length)
            }
            lines.append(LyricLine(startTime: entry.time, endTime: nextTime, words: words))
        }
        return lines
    }
}
