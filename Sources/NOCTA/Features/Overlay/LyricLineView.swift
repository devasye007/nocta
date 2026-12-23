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
    /// Lets the Feeling style use the whole screen as its frame.
    var fillsScreen = false
    @State private var naturalWidth: CGFloat = 1

    private var style: LyricStyle { styleOverride ?? LyricStyle(rawValue: appState.selectedStyle) ?? .kinetic }
    private var position: TimeInterval { positionOverride ?? appState.lyricPosition }

    private func progress(for word: LyricWord, at position: Double) -> Double {
        let span = word.endTime - word.startTime
        guard span > 0 else { return position >= word.startTime ? 1 : 0 }
        return min(1, max(0, (position - word.startTime) / span))
    }

    private var clock: LyricClock {
        LyricClock(beat: appState.beat, lead: appState.lyricShift, fixed: positionOverride)
    }

    /// Nil when "Show the feeling of the lyrics" is off, which leaves every style as it was designed.
    private var performance: LinePerformance? {
        guard appState.moodVisuals, !words.isEmpty else { return nil }
        return LinePerformance(mood: appState.feeling(of: words), clock: clock, animated: appState.animationEnabled)
    }

    var body: some View {
        switch style {
        case .native, .nativeMoney, .nativeMap, .nativeNotifications, .nativeWidgets:
            NativeThreadView(
                kind: style == .native ? .messages : (style == .nativeMoney ? .money : (style == .nativeMap ? .map : (style == .nativeWidgets ? .widgets : .notifications))),
                lines: linesOverride ?? appState.currentTrack.lyrics,
                position: position, fontSize: fontSize, accent: appState.accent, title: appState.currentTrack.title,
                artworkURL: appState.currentTrack.artworkURL, performance: performance)
        case .branches:
            SceneLineView(
                kind: .branches,
                words: words, position: position, fontSize: fontSize, accent: appState.accent, performance: performance)
        case .feeling:
            FeelingLineView(lines: linesOverride ?? appState.currentTrack.lyrics,
                            moods: linesOverride.map { $0.map { appState.feeling(of: $0.words) } } ?? appState.lineMoods,
                            revision: linesOverride == nil ? appState.moodRevision : 0,
                            fontSize: fontSize, animated: appState.animationEnabled, clock: clock, fillsScreen: fillsScreen)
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
        let show = performance
        let acts = show.map { WordAct.acts(for: words, mood: $0.mood) } ?? []
        return Group {
            // Read the song clock on every frame, so a word lights up on the frame it is sung.
            TimelineView(.animation(minimumInterval: 1.0 / 60.0)) { timeline in
                let now = timeline.date.timeIntervalSinceReferenceDate
                row(mood: show?.mood, acts: acts, now: clock.position(at: now), t: now, pulse: appState.beat.pulse(atWall: now))
            }
        }
    }

    /// The words on this line that carry a feeling of their own (the first two are picked out).
    private var keyedWords: [Int: Emotion] {
        var result: [Int: Emotion] = [:]
        for (index, word) in words.enumerated() where result.count < 2 {
            if let emotion = LyricMoodAnalyzer.keyEmotion(of: word.text) { result[index] = emotion }
        }
        return result
    }

    private func row(mood: LineMood?, acts: [WordAct?], now: Double, t: Double, pulse: Double) -> some View {
        let activeIndex = words.lastIndex(where: { $0.startTime <= now }) ?? -1
        let keyed: [Int: Emotion] = mood == nil ? [:] : keyedWords
        return HStack(spacing: fontSize * 0.24) {
            ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                let view = style.wordView(WordContext(
                    word: word,
                    isActive: index == activeIndex,
                    distance: index - activeIndex,
                    progress: progress(for: word, at: now),
                    fontSize: fontSize,
                    accent: appState.accent,
                    typeface: appState.typeface,
                    animated: appState.animationEnabled
                ))
                if let mood {
                    let act = appState.animationEnabled && acts.indices.contains(index) ? acts[index] : nil
                    view.modifier(MoodExpression(mood: mood, keyEmotion: keyed[index], index: index, isActive: index == activeIndex,
                                                 progress: progress(for: word, at: now), size: fontSize, t: t, pulse: pulse, animated: appState.animationEnabled && act == nil))
                        .modifier(WordActing(act: act, age: now - word.startTime, t: t.truncatingRemainder(dividingBy: 10_000), size: fontSize, pulse: pulse))
                } else {
                    view
                }
            }
        }
        .lineLimit(1)
    }
}
