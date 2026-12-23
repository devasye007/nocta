import Foundation
import CryptoKit

/// Saves fetched lyrics on disk so each song is only downloaded once.
enum LyricsCache {
    private static let directory: URL = {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("NOCTA/Lyrics", isDirectory: true)
        try? FileManager.default.createDirectory(at: base, withIntermediateDirectories: true)
        return base
    }()

    private static func fileURL(title: String, artist: String, duration: TimeInterval) -> URL {
        // The length is part of the key: two versions of a song (an album cut and an edit, say) have different timings.
        let key = "v3|\(title.lowercased())|\(artist.lowercased())|\(Int(duration.rounded()))"
        let hash = SHA256.hash(data: Data(key.utf8)).map { String(format: "%02x", $0) }.joined()
        return directory.appendingPathComponent(hash + ".json")
    }

    static func load(title: String, artist: String, duration: TimeInterval) -> [LyricLine]? {
        guard let data = try? Data(contentsOf: fileURL(title: title, artist: artist, duration: duration)) else { return nil }
        return try? JSONDecoder().decode([LyricLine].self, from: data)
    }

    static func save(_ lines: [LyricLine], title: String, artist: String, duration: TimeInterval) {
        guard !lines.isEmpty, let data = try? JSONEncoder().encode(lines) else { return }
        try? data.write(to: fileURL(title: title, artist: artist, duration: duration), options: .atomic)
    }
}
