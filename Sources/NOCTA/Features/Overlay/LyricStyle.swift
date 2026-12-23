import SwiftUI

/// Everything a style needs to draw one word.
struct WordContext {
    let word: LyricWord
    let isActive: Bool
    let distance: Int      // words away from the active word (negative = already sung)
    let progress: Double   // 0...1 — how far playback is through this word
    let fontSize: CGFloat
    let accent: Color
    let typeface: LyricTypeface
    let animated: Bool
}

/// Add a case here, plus a branch in `wordView`, to add a new lyric style.
/// Raw values match the names already saved in user settings.
enum LyricStyle: String, CaseIterable, Identifiable {
    case kinetic = "Kinetic"
    case ship = "Ship"
    case fisheye = "Fisheye"
    case visual = "Visual"
    case fisheyeVisual = "Fisheye Visual"
    case karaoke = "Karaoke"
    case rise = "Rise"
    case wave = "Wave"
    case focus = "Focus"
    case ambient = "Ambient"
    case codestyle = "Codestyle"
    case codestyleVisual = "Codestyle Visual"
    case branches = "Branches"
    case native = "Native Design"
    case nativeMoney = "Native Design Money"
    case nativeMap = "Native Design Map"
    case nativeNotifications = "Native Design Notifications"
    case nativeWidgets = "Native Design Widgets"
    case toon = "Cartoon"
    case feeling = "Feeling"

    var id: String { rawValue }

    var group: String {
        switch self {
        case .codestyle, .codestyleVisual, .branches: "Motion scenes"
        case .native, .nativeMoney, .nativeMap, .nativeNotifications, .nativeWidgets: "Native Design"
        case .toon, .feeling: "NOCTA originals"
        default: "Kinetic type"
        }
    }

    static let groups = ["Kinetic type", "Motion scenes", "Native Design", "NOCTA originals"]

    /// Styles that draw a whole line (or thread of lines) rather than styling single words.
    var isLineLevel: Bool {
        switch self {
        case .branches, .native, .nativeMoney, .nativeMap, .nativeNotifications, .nativeWidgets, .feeling: true
        default: false
        }
    }

    var detail: String {
        switch self {
        case .kinetic: "Words in motion"
        case .ship: "Words land one by one in 3D"
        case .fisheye: "Words swell around the singer"
        case .visual: "An icon beside every word that has one"
        case .fisheyeVisual: "Fisheye, with icons beside the words"
        case .karaoke: "Words fill as they're sung"
        case .rise: "Words drift up as they arrive"
        case .wave: "A ripple follows the voice"
        case .focus: "Minimal typography"
        case .ambient: "Soft and atmospheric"
        case .codestyle: "The lyric typed out as code, under a blinking red cursor"
        case .codestyleVisual: "Codestyle, with icons beside the words"
        case .branches: "A line draws itself, and each word lights a node on it"
        case .native: "The song as a message thread, a bubble for every line"
        case .nativeMoney: "The song as a run of payments, one for every line"
        case .nativeMap: "A walk across a map, with a pin for every line"
        case .nativeNotifications: "Lines arrive as lock-screen notifications"
        case .nativeWidgets: "Lines land on home-screen widgets, with a keyword icon and a progress ring"
        case .toon: "Chunky cartoon letters that squash and bounce, with tiny animated drawings for what is sung"
        case .feeling: "Every line is filmed: its own shot, camera and movement, chosen from what it means"
        }
    }

    var symbol: String {
        switch self {
        case .kinetic: "textformat"
        case .ship: "shippingbox"
        case .fisheye: "circle.dashed.inset.filled"
        case .visual: "photo"
        case .fisheyeVisual: "eye.circle"
        case .karaoke: "music.mic"
        case .rise: "arrow.up.right"
        case .wave: "water.waves"
        case .focus: "viewfinder"
        case .ambient: "sparkles"
        case .codestyle: "chevron.left.forwardslash.chevron.right"
        case .codestyleVisual: "curlybraces"
        case .branches: "point.topleft.down.to.point.bottomright.curvepath"
        case .native: "message.fill"
        case .nativeMoney: "dollarsign.circle.fill"
        case .nativeMap: "map.fill"
        case .nativeNotifications: "bell.badge.fill"
        case .nativeWidgets: "square.grid.2x2.fill"
        case .toon: "theatermasks.fill"
        case .feeling: "heart.text.square.fill"
        }
    }

    var animation: Animation {
        switch self {
        case .ambient: .easeInOut(duration: 0.65)
        case .focus: .easeOut(duration: 0.16)
        case .fisheye: .spring(response: 0.42, dampingFraction: 0.78)
        case .wave: .spring(response: 0.38, dampingFraction: 0.6)
        default: .spring(response: 0.28, dampingFraction: 0.72)
        }
    }

    @ViewBuilder
    func wordView(_ context: WordContext) -> some View {
        switch self {
        case .karaoke: KaraokeWord(context: context)
        case .fisheye: FisheyeWord(context: context, icons: false)
        case .fisheyeVisual: FisheyeWord(context: context, icons: true)
        case .visual: VisualWord(context: context)
        case .ship: ShipWord(context: context)
        case .codestyle: CodeWord(context: context, icons: false)
        case .codestyleVisual: CodeWord(context: context, icons: true)
        case .rise: RiseWord(context: context)
        case .wave: WaveWord(context: context)
        case .toon: ToonWord(context: context)
        default: ClassicWord(style: self, context: context)
        }
    }
}

/// The original highlight-the-current-word look, used by Kinetic, Ambient and Focus.
private struct ClassicWord: View {
    let style: LyricStyle
    let context: WordContext

    private var scale: CGFloat {
        guard context.animated, context.isActive else { return 1 }
        switch style {
        case .ambient: return 1.015
        case .focus: return 1
        default: return 1.045
        }
    }

    var body: some View {
        Text(context.word.text)
            .font(context.typeface.font(size: context.fontSize, weight: context.isActive ? .bold : .medium))
            .foregroundStyle(context.isActive ? Color.white : Color.white.opacity(0.62))
            .shadow(color: context.isActive ? context.accent.opacity(0.65) : Color.black.opacity(0.6), radius: context.isActive ? 13 : 4, y: context.isActive ? 0 : 1)
            .scaleEffect(scale)
            .blur(radius: style == .ambient && !context.isActive ? 0.25 : 0)
            .animation(context.animated ? style.animation : .linear(duration: 0), value: context.isActive)
    }
}

/// Each word fills left-to-right with colour in step with the singing.
private struct KaraokeWord: View {
    let context: WordContext

    private var font: Font { context.typeface.font(size: context.fontSize, weight: .bold) }

    var body: some View {
        Text(context.word.text)
            .font(font)
            .foregroundStyle(Color.white.opacity(0.32))
            .overlay(alignment: .leading) {
                Text(context.word.text)
                    .font(font)
                    .foregroundStyle(Color.white)
                    .fixedSize()
                    .mask(alignment: .leading) {
                        Rectangle().scaleEffect(x: max(0.0001, context.progress), y: 1, anchor: .leading)
                    }
                    .shadow(color: context.accent.opacity(context.isActive ? 0.75 : 0), radius: 12)
            }
            .animation(context.animated ? Animation.linear(duration: 0.06) : nil, value: context.progress)
    }
}

/// Words nearest the singer swell like a fisheye lens; distant words shrink and fade.
private struct FisheyeWord: View {
    let context: WordContext
    let icons: Bool

    var body: some View {
        let weight = exp(-pow(Double(context.distance), 2) / 3.0)
        let scale = 0.78 + 0.42 * weight
        // Scaling doesn't change layout, so pad each side by the growth to stop neighbours overlapping.
        let pad = context.fontSize * 0.55 * CGFloat(context.word.text.count) * CGFloat(scale - 1) / 2
        HStack(spacing: context.fontSize * 0.12) {
            if icons, let symbol = WordIcon.symbol(for: context.word.text) {
                Image(systemName: symbol).font(.system(size: context.fontSize * 0.8))
            }
            Text(context.word.text)
        }
            .font(context.typeface.font(size: context.fontSize, weight: .semibold))
            .foregroundStyle(Color.white.opacity(0.3 + 0.7 * weight))
            .shadow(color: context.accent.opacity(0.6 * weight), radius: 12)
            .scaleEffect(scale)
            .padding(.horizontal, pad)
            .animation(context.animated ? LyricStyle.fisheye.animation : .linear(duration: 0), value: context.distance)
    }
}

/// Upcoming words wait blurred and low; each drifts up into place as it is sung.
private struct RiseWord: View {
    let context: WordContext

    private var look: (opacity: Double, offset: CGFloat, blur: CGFloat) {
        if context.distance < 0 { return (0.6, 0, 0) }
        if context.distance == 0 { return (1, 0, 0) }
        return (0.18, 14, 3)
    }

    var body: some View {
        Text(context.word.text)
            .font(context.typeface.font(size: context.fontSize, weight: .semibold))
            .foregroundStyle(Color.white)
            .opacity(look.opacity)
            .offset(y: look.offset)
            .blur(radius: look.blur)
            .shadow(color: context.isActive ? context.accent.opacity(0.6) : .clear, radius: 12)
            .animation(context.animated ? LyricStyle.rise.animation : .linear(duration: 0), value: context.distance)
    }
}

/// The active word lifts and bounces; its neighbours ripple up after it.
private struct WaveWord: View {
    let context: WordContext

    var body: some View {
        let lift = -CGFloat(14 * exp(-pow(Double(context.distance), 2) / 1.6))
        Text(context.word.text)
            .font(context.typeface.font(size: context.fontSize, weight: .semibold))
            .foregroundStyle(context.isActive ? Color.white : Color.white.opacity(0.5))
            .shadow(color: context.isActive ? context.accent.opacity(0.65) : .clear, radius: 12)
            .scaleEffect(context.isActive ? 1.08 : 1)
            .offset(y: lift)
            .animation(context.animated ? LyricStyle.wave.animation : .linear(duration: 0), value: context.distance)
    }
}


/// An icon sits beside every word that has an obvious picture.
private struct VisualWord: View {
    let context: WordContext

    var body: some View {
        HStack(spacing: context.fontSize * 0.14) {
            if let symbol = WordIcon.symbol(for: context.word.text) {
                Image(systemName: symbol).font(.system(size: context.fontSize * 0.78))
                    .foregroundStyle(context.isActive ? context.accent : Color.white.opacity(0.4))
            }
            Text(context.word.text)
                .font(context.typeface.font(size: context.fontSize, weight: context.isActive ? .bold : .medium))
                .foregroundStyle(context.isActive ? Color.white : Color.white.opacity(0.42))
        }
        .shadow(color: context.isActive ? context.accent.opacity(0.6) : .clear, radius: 12)
        .scaleEffect(context.animated && context.isActive ? 1.05 : 1)
        .animation(context.animated ? LyricStyle.kinetic.animation : .linear(duration: 0), value: context.isActive)
    }
}

/// Words fly in from toward the viewer and settle flat; sung words tilt away like a wall drifting in 3D.
private struct ShipWord: View {
    let context: WordContext

    private var angle: Double {
        if context.distance > 0 { return 55 }
        if context.distance == 0 { return 0 }
        return -min(24, Double(-context.distance) * 6)
    }

    var body: some View {
        Text(context.word.text)
            .font(context.typeface.font(size: context.fontSize, weight: .bold))
            .foregroundStyle(Color.white)
            .opacity(context.distance > 0 ? 0.15 : (context.distance == 0 ? 1 : 0.55))
            .scaleEffect(context.distance > 0 ? 1.35 : 1)
            .rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), perspective: 0.55)
            .shadow(color: context.isActive ? context.accent.opacity(0.7) : .clear, radius: 14)
            .animation(context.animated ? .spring(response: 0.4, dampingFraction: 0.68) : .linear(duration: 0), value: context.distance)
    }
}

/// The lyric is typed out in a monospaced face, with a red block cursor that blinks after the word being sung.
private struct CodeWord: View {
    let context: WordContext
    let icons: Bool

    private var shown: String {
        if context.distance < 0 { return context.word.text }
        if context.distance > 0 { return "" }
        let count = context.word.text.count
        return String(context.word.text.prefix(max(1, Int((context.progress * Double(count)).rounded(.up)))))
    }

    var body: some View {
        let font = Font.system(size: context.fontSize * 0.9, weight: .medium, design: .monospaced)
        HStack(spacing: context.fontSize * 0.1) {
            if icons, context.distance <= 0, let symbol = WordIcon.symbol(for: context.word.text) {
                Image(systemName: symbol).font(.system(size: context.fontSize * 0.7)).foregroundStyle(Color(red: 0.62, green: 0.8, blue: 1))
            }
            ZStack(alignment: .leading) {
                Text(context.word.text).font(font).opacity(0)
                HStack(spacing: 2) {
                    Text(shown).font(font)
                        .foregroundStyle(context.isActive ? Color.white : Color(red: 0.62, green: 0.8, blue: 1))
                    if context.isActive {
                        TimelineView(.animation(minimumInterval: 0.1)) { timeline in
                            let on = Int(timeline.date.timeIntervalSinceReferenceDate * 2) % 2 == 0
                            Rectangle().fill(Color(red: 1, green: 0.25, blue: 0.25))
                                .frame(width: context.fontSize * 0.42, height: context.fontSize * 0.85)
                                .opacity(on ? 1 : 0.15)
                        }
                    }
                }
            }
        }
    }
}
