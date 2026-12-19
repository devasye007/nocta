import SwiftUI

@MainActor
final class AppState: ObservableObject {
    @Published var isPlaying = true
    @Published var currentTrack = "Midnight City"
    @Published var currentArtist = "M83"
    @Published var activeProvider = "Demo Mode"
    @Published var overlayEnabled = false
    @Published var selectedStyle = "Kinetic"
}
