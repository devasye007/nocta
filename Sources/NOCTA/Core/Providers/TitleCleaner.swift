import Foundation

/// Strips streaming-service noise ("- Remastered 2011", "(feat. X)") so lyric lookups match more often.
enum TitleCleaner {
    private static let noise = ["remaster", "version", "edit", "mono", "stereo", "deluxe", "feat", "ft.", "explicit", "bonus", "anniversary", "radio", "single"]

    private static func hasNoise(_ text: String) -> Bool {
        let lower = text.lowercased()
        return noise.contains { lower.contains($0) }
    }

    static func cleanTitle(_ title: String) -> String {
        var result = title
        if let groups = try? NSRegularExpression(pattern: "\\s*[\\(\\[][^\\)\\]]*[\\)\\]]") {
            let matches = groups.matches(in: result, range: NSRange(result.startIndex..., in: result)).reversed()
            for match in matches {
                guard let range = Range(match.range, in: result), hasNoise(String(result[range])) else { continue }
                result.removeSubrange(range)
            }
        }
        let parts = result.components(separatedBy: " - ")
        if parts.count > 1, parts.dropFirst().contains(where: hasNoise) {
            result = parts[0]
        }
        let trimmed = result.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? title : trimmed
    }

    /// "Roger Sanchez, HUGEL" -> "Roger Sanchez"
    static func primaryArtist(_ artist: String) -> String {
        let first = artist.components(separatedBy: CharacterSet(charactersIn: ",&;")).first ?? artist
        let trimmed = first.trimmingCharacters(in: .whitespaces)
        return trimmed.isEmpty ? artist : trimmed
    }
}
