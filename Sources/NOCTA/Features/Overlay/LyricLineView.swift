import SwiftUI

private struct LyricWidthKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// One lyric line drawn in the selected style and typeface, shrunk to fit the width it is given.
struct LyricLineView: View {
    @EnvironmentObject private var appState: AppState
    let words: [LyricWord]
    let fontSize: CGFloat
    var styleOverride: LyricStyle? = nil
    /// Used by the built-in preview, which runs on its own clock instead of the player's.
    var positionOverride: TimeInterval? = nil
    var linesOverride: [LyricLine]? = nil
    @State private var naturalWidth: CGFloat = 1

    private var style: LyricStyle { styleOverride ?? LyricStyle(rawValue: appState.selectedStyle) ?? .kinetic }
    private var position: TimeInterval { positionOverride ?? appState.lyricPosition }
    private var activeIndex: Int { words.lastIndex(where: { $0.startTime <= position }) ?? 0 }

    private func progress(for word: LyricWord) -> Double {
        let span = word.endTime - word.startTime
        guard span > 0 else { return position >= word.startTime ? 1 : 0 }
        return min(1, max(0, (position - word.startTime) / span))
    }

    var body: some View {
        switch style {
        case .native, .nativeMoney, .nativeMap, .nativeNotifications:
            NativeThreadView(
                kind: style == .native ? .messages : (style == .nativeMoney ? .money : (style == .nativeMap ? .map : .notifications)),
                lines: linesOverride ?? appState.currentTrack.lyrics,
                position: position, fontSize: fontSize, accent: appState.accent, title: appState.currentTrack.title)
        case .branches, .web, .constellation:
            SceneLineView(
                kind: style == .branches ? .branches : (style == .web ? .web : .constellation),
                words: words, position: position, fontSize: fontSize, accent: appState.accent)
        default:
            fitted
        }
    }

    private var fitted: some View {
        GeometryReader { geo in
            wordRow
                .fixedSize()
                .background(GeometryReader { inner in
                    Color.clear.preference(key: LyricWidthKey.self, value: inner.size.width)
                })
                .scaleEffect(min(1, geo.size.width / max(naturalWidth, 1)))
                .frame(width: geo.size.width, height: geo.size.height)
        }
        .onPreferenceChange(LyricWidthKey.self) { naturalWidth = $0 }
        .frame(height: fontSize * 1.5)
    }

    private var wordRow: some View {
        HStack(spacing: fontSize * 0.24) {
            ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                style.wordView(WordContext(
                    word: word,
                    isActive: index == activeIndex,
                    distance: index - activeIndex,
                    progress: progress(for: word),
                    fontSize: fontSize,
                    accent: appState.accent,
                    typeface: appState.typeface,
                    animated: appState.animationEnabled
                ))
            }
        }
        .lineLimit(1)
    }
}
