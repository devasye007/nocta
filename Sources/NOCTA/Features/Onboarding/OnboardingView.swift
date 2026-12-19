import SwiftUI

struct OnboardingView: View {
    let onComplete: () -> Void
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(spacing: 22) {
            Image(systemName: "waveform").font(.system(size: 42, weight: .light)).foregroundStyle(Color(hex: appState.accentHex))
            Text("Meet NOCTA").font(.system(size: 28, weight: .semibold))
            Text("Music, made visible.").font(.system(size: 14)).foregroundStyle(.secondary)
            VStack(alignment: .leading, spacing: 12) {
                Label("Explore a built-in demo music library", systemImage: "music.note.list")
                Label("Watch word-timed lyrics move with playback", systemImage: "text.quote")
                Label("Float lyrics above your other apps", systemImage: "macwindow")
                Label("Customise the look, motion and typography", systemImage: "slider.horizontal.3")
            }.font(.system(size: 13)).padding(18).frame(maxWidth: .infinity, alignment: .leading)
                .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 16))
            Button("Get started") { onComplete() }.buttonStyle(.borderedProminent).tint(Color(hex: appState.accentHex))
        }
        .padding(32).frame(width: 420).background(Color(red: 0.06, green: 0.06, blue: 0.08))
        .preferredColorScheme(.dark)
    }
}
