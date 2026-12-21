import Foundation

/// Finds a cover for songs whose player doesn't hand one over (Apple Music, ads), using Apple's public search.
enum ArtworkLookup {
    static func url(title: String, artist: String) async -> URL? {
        var components = URLComponents(string: "https://itunes.apple.com/search")
        components?.queryItems = [
            URLQueryItem(name: "term", value: "\(title) \(artist)"),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "limit", value: "1"),
        ]
        guard let url = components?.url,
              let (data, _) = try? await URLSession.shared.data(from: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let first = (json["results"] as? [[String: Any]])?.first,
              let small = first["artworkUrl100"] as? String else { return nil }
        return URL(string: small.replacingOccurrences(of: "100x100", with: "600x600"))
    }
}
