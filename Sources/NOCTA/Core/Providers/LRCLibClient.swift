import Foundation

/// Fetches time-synced lyrics from LRCLIB: real word timings where it has them, otherwise line timings with the words estimated.
struct LRCLibClient {
    private struct Entry: Decodable {
        let syncedLyrics: String?
        let duration: Double?
        let hasWordSync: Bool?
        let lyricsfile: String?
    }

    /// The best timing available: LRCLIB's real word times, then lrc.red (word times, or lines with real ends), then LRCLIB's lines.
    func fetch(title: String, artist: String, album: String?, duration: TimeInterval) async -> [LyricLine] {
        let mine = await fetchHere(title: title, artist: artist, album: album, duration: duration)
        if mine.contains(where: { $0.exact == true }) { return mine }
        let other = await LrcRedClient().fetch(title: title, artist: artist, duration: duration, known: mine.map(\.startTime))
        return other.isEmpty ? mine : other
    }

    private func fetchHere(title: String, artist: String, album: String?, duration: TimeInterval) async -> [LyricLine] {
        let cleanTitle = TitleCleaner.cleanTitle(title)
        let firstArtist = TitleCleaner.primaryArtist(artist)

        var attempts: [(title: String, artist: String, album: String?)] = [(title, artist, album)]
        for candidate in [(cleanTitle, artist), (cleanTitle, firstArtist)] {
            if !attempts.contains(where: { $0.title == candidate.0 && $0.artist == candidate.1 }) {
                attempts.append((candidate.0, candidate.1, nil))
            }
        }

        var found: Entry?
        for attempt in attempts {
            found = await exact(title: attempt.title, artist: attempt.artist, album: attempt.album, duration: duration)
            if found != nil { break }
        }
        let results = await search([URLQueryItem(name: "track_name", value: cleanTitle), URLQueryItem(name: "artist_name", value: firstArtist)])
        if let best = Self.agreed([found].compactMap { $0 } + results, duration: duration) { return best }
        if let words = Self.wordSynced(found) { return words }
        if let lrc = found?.syncedLyrics, !lrc.isEmpty { return Self.parse(lrc, trackDuration: duration) }

        var lrc = pick(results, duration: duration)
        if lrc == nil {
            lrc = pick(await search([URLQueryItem(name: "q", value: "\(cleanTitle) \(firstArtist)")]), duration: duration)
        }
        guard let lrc else { return [] }
        return Self.parse(lrc, trackDuration: duration)
    }

    /// LRCLIB holds many uploads of a song, some timed for a different cut. Trust the start time most uploads of this length
    /// agree on, and among those prefer real word timings, then the closest length.
    private static func agreed(_ entries: [Entry], duration: TimeInterval) -> [LyricLine]? {
        guard duration > 0 else { return nil }
        var pool: [(lines: [LyricLine], start: Double, words: Bool, gap: Double)] = []
        for entry in entries {
            let gap = abs((entry.duration ?? duration) - duration)
            guard gap <= 2.5 else { continue }
            let words = wordSynced(entry)
            let lines = words ?? entry.syncedLyrics.map { parse($0, trackDuration: duration) } ?? []
            guard let start = lines.first?.startTime else { continue }
            pool.append((lines: lines, start: start, words: words != nil, gap: gap))
        }
        func votes(_ start: Double) -> Int { pool.filter { abs($0.start - start) <= 0.8 }.count }
        guard let most = pool.map({ votes($0.start) }).max(),
              let anchor = pool.filter({ votes($0.start) == most }).min(by: { $0.gap < $1.gap }) else { return nil }
        let group = pool.filter { abs($0.start - anchor.start) <= 0.8 }
        let timed = group.filter { $0.words }
        return (timed.isEmpty ? group : timed).min(by: { $0.gap < $1.gap })?.lines
    }

    private static func wordSynced(_ entry: Entry?) -> [LyricLine]? {
        guard let entry, entry.hasWordSync == true, let file = entry.lyricsfile else { return nil }
        let lines = Lyricsfile.parse(file)
        return lines.isEmpty ? nil : lines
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

    private func exact(title: String, artist: String, album: String?, duration: TimeInterval) async -> Entry? {
        var items = [URLQueryItem(name: "track_name", value: title), URLQueryItem(name: "artist_name", value: artist)]
        if let album, !album.isEmpty { items.append(URLQueryItem(name: "album_name", value: album)) }
        if duration > 0 { items.append(URLQueryItem(name: "duration", value: String(Int(duration.rounded())))) }
        guard let data = await request("get", items),
              let entry = try? JSONDecoder().decode(Entry.self, from: data),
              !(entry.syncedLyrics ?? "").isEmpty || entry.hasWordSync == true else { return nil }
        return entry
    }

    private func search(_ items: [URLQueryItem]) async -> [Entry] {
        guard let data = await request("search", items) else { return [] }
        return (try? JSONDecoder().decode([Entry].self, from: data)) ?? []
    }

    /// Search results are only accepted if their length is close to the playing track's, so we don't show the wrong song's lyrics.
    private func pick(_ entries: [Entry], duration: TimeInterval) -> String? {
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

        func gap(after index: Int) -> Double {
            let time = stamped[index].time
            return (index + 1 < stamped.count ? stamped[index + 1].time : (trackDuration > time ? trackDuration : time + 4)) - time
        }
        let pace = WordTimer.pace(stamped.indices.filter { !stamped[$0].text.isEmpty }.map {
            (tokens: stamped[$0].text.split(separator: " ").map(String.init), gap: gap(after: $0))
        })

        var lines: [LyricLine] = []
        for (index, entry) in stamped.enumerated() where !entry.text.isEmpty {
            let length = gap(after: index)
            let tokens = entry.text.split(separator: " ").map(String.init)
            guard !tokens.isEmpty else { continue }
            let words = WordTimer.spread(tokens, from: entry.time, over: WordTimer.sungLength(tokens, gap: length, pace: pace))
            lines.append(LyricLine(startTime: entry.time, endTime: entry.time + length, words: words))
        }
        return lines
    }
}
