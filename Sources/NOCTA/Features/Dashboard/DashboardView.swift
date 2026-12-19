import SwiftUI

private enum NOCTASection: String, CaseIterable {
    case home = "Overview"
    case appearance = "Appearance"
    case integrations = "Integrations"
    case settings = "Settings"

    var symbol: String {
        switch self {
        case .home: return "square.grid.2x2"
        case .appearance: return "paintpalette"
        case .integrations: return "arrow.triangle.branch"
        case .settings: return "gearshape"
        }
    }
}

struct DashboardView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var overlayController: OverlayController

    @State private var selection: NOCTASection? = .home

    private let background = Color(red: 0.047, green: 0.047, blue: 0.063)
    private let accent = Color(red: 0.67, green: 0.57, blue: 1.0)

    var body: some View {
        NavigationSplitView {
            sidebar
        } detail: {
            detail
        }
        .navigationSplitViewStyle(.balanced)
        .frame(minWidth: 850, minHeight: 580)
        .preferredColorScheme(.dark)
        .background(background)
    }

    private var sidebar: some View {
        VStack(alignment: .leading, spacing: 28) {
            HStack(spacing: 11) {
                Image(systemName: "waveform")
                    .font(.system(size: 21, weight: .medium))
                    .foregroundStyle(accent)

                Text("NOCTA")
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .tracking(4)
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 16)
            .padding(.top, 24)

            VStack(alignment: .leading, spacing: 8) {
                Text("WORKSPACE")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(2)
                    .foregroundStyle(.white.opacity(0.35))
                    .padding(.horizontal, 16)

                List(selection: $selection) {
                    ForEach(NOCTASection.allCases, id: \.self) { section in
                        Label(section.rawValue, systemImage: section.symbol)
                            .tag(section as NOCTASection?)
                    }
                }
                .listStyle(.sidebar)
                .scrollContentBackground(.hidden)
            }

            Spacer()

            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 7, height: 7)
                    Text("System ready")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.white.opacity(0.7))
                }

                Text("NOCTA  ·  VERSION 0.2")
                    .font(.system(size: 9, weight: .medium))
                    .tracking(1)
                    .foregroundStyle(.white.opacity(0.3))
            }
            .padding(18)
        }
        .frame(minWidth: 190)
        .background(Color(red: 0.065, green: 0.065, blue: 0.085))
    }

    @ViewBuilder
    private var detail: some View {
        switch selection ?? .home {
        case .home:
            homeView
        case .appearance:
            AppearancePage()
        case .integrations:
            IntegrationsPage()
        case .settings:
            SettingsView()
        }
    }

    private var homeView: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                HStack {
                    VStack(alignment: .leading, spacing: 7) {
                        Text("YOUR MUSIC, YOUR WORLD.")
                            .font(.system(size: 9, weight: .bold))
                            .tracking(2.5)
                            .foregroundStyle(accent)

                        Text("Good evening.")
                            .font(.system(size: 31, weight: .semibold))
                            .foregroundStyle(.white)

                        Text("A little more feeling in every song.")
                            .font(.system(size: 13))
                            .foregroundStyle(.white.opacity(0.43))
                    }

                    Spacer()

                    Image(systemName: "waveform")
                        .font(.system(size: 27, weight: .light))
                        .foregroundStyle(accent)
                        .padding(15)
                        .background(accent.opacity(0.10), in: RoundedRectangle(cornerRadius: 15))
                }

                nowPlayingCard

                VStack(alignment: .leading, spacing: 15) {
                    sectionHeading("YOUR VISUAL EXPERIENCE", subtitle: "Choose how your lyrics come to life.")

                    HStack(spacing: 12) {
                        styleCard("Kinetic", detail: "Words in motion", icon: "textformat", selected: true)
                        styleCard("Ambient", detail: "Soft and atmospheric", icon: "sparkles")
                        styleCard("Focus", detail: "Minimal typography", icon: "viewfinder")
                    }
                }

                HStack(spacing: 12) {
                    infoCard("MUSIC SOURCE", value: appState.activeProvider, icon: "music.note")
                    infoCard("VISUAL MODE", value: appState.selectedStyle, icon: "circle.lefthalf.filled")
                }
            }
            .padding(32)
        }
        .background(background)
    }

    private var nowPlayingCard: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                sectionHeading("NOW PLAYING", subtitle: "Your current listening space.")
                Spacer()
                Text("DEMO")
                    .font(.system(size: 9, weight: .bold))
                    .tracking(1.5)
                    .foregroundStyle(accent)
                    .padding(.horizontal, 11)
                    .padding(.vertical, 7)
                    .background(accent.opacity(0.12), in: Capsule())
            }

            HStack(spacing: 20) {
                ZStack {
                    RoundedRectangle(cornerRadius: 17)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color(red: 0.39, green: 0.29, blue: 0.66),
                                    Color(red: 0.12, green: 0.29, blue: 0.42)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: "waveform")
                        .font(.system(size: 37, weight: .light))
                        .foregroundStyle(.white.opacity(0.9))
                }
                .frame(width: 94, height: 94)

                VStack(alignment: .leading, spacing: 7) {
                    Text(appState.currentTrack)
                        .font(.system(size: 21, weight: .semibold))
                        .foregroundStyle(.white)

                    Text(appState.currentArtist)
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.5))

                    Label("Waiting for music integration", systemImage: "waveform")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.white.opacity(0.35))
                        .padding(.top, 5)
                }

                Spacer()

                Button {
                    overlayController.show()
                    appState.overlayEnabled = true
                } label: {
                    Label("Preview overlay", systemImage: "rectangle.on.rectangle")
                        .font(.system(size: 11, weight: .semibold))
                        .padding(.horizontal, 13)
                        .padding(.vertical, 10)
                }
                .buttonStyle(.borderedProminent)
                .tint(accent)
            }
        }
        .padding(23)
        .background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.07), lineWidth: 1))
    }

    private func sectionHeading(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .tracking(1.8)
                .foregroundStyle(.white.opacity(0.75))
            Text(subtitle)
                .font(.system(size: 11))
                .foregroundStyle(.white.opacity(0.37))
        }
    }

    private func styleCard(_ title: String, detail: String, icon: String, selected: Bool = false) -> some View {
        Button {
            appState.selectedStyle = title
        } label: {
            VStack(alignment: .leading, spacing: 17) {
                Image(systemName: icon)
                    .font(.system(size: 21, weight: .light))
                    .foregroundStyle(accent)

                VStack(alignment: .leading, spacing: 5) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(detail)
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.4))
                }

                if appState.selectedStyle == title {
                    Text("SELECTED")
                        .font(.system(size: 8, weight: .bold))
                        .tracking(1)
                        .foregroundStyle(accent)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 115, alignment: .leading)
            .padding(15)
            .background(Color.white.opacity(0.045), in: RoundedRectangle(cornerRadius: 15))
            .overlay(
                RoundedRectangle(cornerRadius: 15)
                    .stroke(appState.selectedStyle == title ? accent.opacity(0.65) : .white.opacity(0.07), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    private func infoCard(_ title: String, value: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(accent)
                .font(.system(size: 17))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 8, weight: .bold))
                    .tracking(1.2)
                    .foregroundStyle(.white.opacity(0.35))
                Text(value)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
        }
        .padding(16)
        .background(Color.white.opacity(0.035), in: RoundedRectangle(cornerRadius: 13))
    }
}

private struct AppearancePage: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 25) {
            pageTitle("Appearance", subtitle: "Make NOCTA feel like yours.")

            Text("VISUAL STYLE")
                .font(.system(size: 10, weight: .bold))
                .tracking(2)
                .foregroundStyle(.secondary)

            ForEach(["Kinetic", "Ambient", "Focus"], id: \.self) { style in
                Button {
                    appState.selectedStyle = style
                } label: {
                    HStack {
                        Text(style)
                        Spacer()
                        if appState.selectedStyle == style {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Color.purple)
                        }
                    }
                    .padding(15)
                    .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
        .padding(32)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(red: 0.047, green: 0.047, blue: 0.063))
    }
}

private struct IntegrationsPage: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            pageTitle("Integrations", subtitle: "Connect the music you love.")

            integrationRow("Apple Music", subtitle: "Native MusicKit integration", icon: "music.note", status: "PLANNED")
            integrationRow("Spotify", subtitle: "Subject to commercial platform approval", icon: "waveform", status: "REVIEW")
            integrationRow("Lyrics Engine", subtitle: "Commercially licensed timestamped lyrics", icon: "text.quote", status: "PLANNED")

            Spacer()
        }
        .padding(32)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(red: 0.047, green: 0.047, blue: 0.063))
    }

    private func integrationRow(_ title: String, subtitle: String, icon: String, status: String) -> some View {
        HStack(spacing: 15) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(Color.purple)
                .frame(width: 45, height: 45)
                .background(.white.opacity(0.05), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 5) {
                Text(title).font(.system(size: 13, weight: .semibold))
                Text(subtitle).font(.system(size: 10)).foregroundStyle(.secondary)
            }
            Spacer()
            Text(status)
                .font(.system(size: 8, weight: .bold))
                .tracking(1)
                .foregroundStyle(Color.purple)
        }
        .padding(15)
        .background(.white.opacity(0.04), in: RoundedRectangle(cornerRadius: 14))
    }
}

private func pageTitle(_ title: String, subtitle: String) -> some View {
    VStack(alignment: .leading, spacing: 7) {
        Text(title)
            .font(.system(size: 30, weight: .semibold))
            .foregroundStyle(.white)
        Text(subtitle)
            .font(.system(size: 13))
            .foregroundStyle(.white.opacity(0.45))
    }
}
