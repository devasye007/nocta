import SwiftUI

/// The album cover. Always drawn: a gradient and symbol first, the real cover on top once it loads.
struct CoverArt: View {
    let track: DemoTrack
    var size: CGFloat = 64

    private var colors: [Color] {
        let list = track.artworkColors.map { Color(hex: $0) }
        return list.count >= 2 ? list : [Color(hex: "#A98BFF"), Color(hex: "#2A2450")]
    }

    var body: some View {
        ZStack {
            LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            Image(systemName: track.artworkSymbol).font(.system(size: size * 0.4, weight: .light)).foregroundStyle(Color.white.opacity(0.85))
            if let url = track.artworkURL {
                AsyncImage(url: url) { image in image.resizable().scaledToFill() } placeholder: { Color.clear }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.16))
        .shadow(color: colors[0].opacity(0.4), radius: size * 0.25, y: size * 0.08)
    }
}
