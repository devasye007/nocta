import Foundation

/// lrc.red: a free, public lyrics catalogue. It has real word times for some songs and, for the rest, when each line ends as
/// well as when it starts, which keeps estimated words from drifting. Its lyrics are credited with a link wherever they show.
struct LrcRedClient {
    static let name = "lrc.red"

    private struct Song: Decodable {
        let isrc: String
        let title: String
        let artist: String
        let duration: Double?
    }

    private func request(_ url: URL?) async -> Data? {
        guard let url else { return nil }
        var request = URLRequest(url: url, timeoutInterval: 6)
        request.setValue("NOCTA/1.0 (+https://github.com/devasye007/nocta)", forHTTPHeaderField: "User-Agent")
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return data
    }

    /// `known` is when LRCLIB's lines start. A version whose lines start at other moments, anywhere in the song, is a different cut.
    func fetch(title: String, artist: String, duration: TimeInterval, known: [Double]) async -> [LyricLine] {
        guard duration > 0 else { return [] }
        let name = TitleCleaner.cleanTitle(title), singer = TitleCleaner.primaryArtist(artist)
        var search = URLComponents(string: "https://lrc.red/search.json")
        search?.queryItems = [URLQueryItem(name: "q", value: "\(name) \(singer)")]
        guard let data = await request(search?.url), let songs = try? JSONDecoder().decode([Song].self, from: data) else { return [] }

        let wantTitle = LyricMoodAnalyzer.clean(name), wantArtist = LyricMoodAnalyzer.clean(singer)
        func gap(_ song: Song) -> Double { abs((song.duration ?? 0) - duration) }
        let matches = songs.filter {
            gap($0) <= 2 && LyricMoodAnalyzer.clean(TitleCleaner.cleanTitle($0.title)) == wantTitle && LyricMoodAnalyzer.clean($0.artist).contains(wantArtist)
        }.sorted { gap($0) < gap($1) }

        var fallback: [LyricLine] = []
        for song in matches.prefix(3) {
            guard let code = song.isrc.addingPercentEncoding(withAllowedCharacters: .alphanumerics),
                  let file = await request(URL(string: "https://lrc.red/s/\(code).lyricsfile.yaml")) else { continue }
            var lines = Lyricsfile.parse(String(decoding: file, as: UTF8.self), needsWords: false)
            guard let first = lines.first else { continue }
            if let start = known.first {
                guard abs(first.startTime - start) <= 0.8 else { continue }
                let agreeing = lines.filter { line in known.contains { abs($0 - line.startTime) <= 0.8 } }.count
                guard Double(agreeing) >= Double(lines.count) * 0.7 else { continue }
            }
            for index in lines.indices { lines[index].source = Self.name }
            if lines.contains(where: { $0.exact == true }) { return lines }
            if fallback.isEmpty { fallback = lines }
        }
        return fallback
    }
}
