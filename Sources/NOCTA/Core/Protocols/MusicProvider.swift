import Foundation

struct PlaybackSnapshot: Equatable {
    let title: String
    let artist: String
    let album: String?
    let artworkURL: URL?
    let position: TimeInterval
    let duration: TimeInterval?
    let isPlaying: Bool
    var isSpeech: Bool = false   // ad or podcast episode: no lyrics expected
    var readAt = Date()          // the moment the position was true
}

protocol MusicProvider {
    var displayName: String { get }
    func currentPlayback() async throws -> PlaybackSnapshot?
}

// Provider adapters must use documented, permitted APIs.
// Spotify support remains approval-gated for this commercial product.
