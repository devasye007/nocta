import SwiftUI

enum NativeKind { case messages, money, map, notifications }

/// Picks emoji, places and stickers that match what a line is about.
enum LyricPictures {
    private static let emoji: [String: String] = [
        "love": "❤️", "heart": "❤️", "baby": "🥺", "kiss": "😘", "fire": "🔥", "burn": "🔥", "night": "🌙", "moon": "🌙",
        "midnight": "🌙", "stars": "✨", "star": "✨", "sun": "☀️", "summer": "🌴", "rain": "🌧️", "cry": "😢", "tears": "😢",
        "money": "💸", "cash": "💸", "fly": "✈️", "car": "🚗", "drive": "🚗", "ocean": "🌊", "sea": "🌊", "smile": "😊",
        "dream": "💭", "dreams": "💭", "ghost": "👻", "gold": "🏆", "crown": "👑", "drunk": "🥴", "wild": "🤪", "eyes": "👀",
        "hold": "🤝", "lift": "🙌", "heaven": "😇", "angel": "😇", "devil": "😈", "phone": "📱", "call": "📞", "home": "🏠",
    ]
    private static let stickers: [String: String] = [
        "dance": "🕺", "dancing": "🕺", "party": "🥳", "laugh": "😂", "jump": "🤸", "wild": "🤪", "crying": "😭", "celebrate": "🎉",
    ]
    private static let places: Set<String> = [
        "city", "street", "streets", "road", "town", "downtown", "bay", "highway", "airport", "tokyo", "london", "paris", "york",
        "angeles", "miami", "chicago", "singapore", "brooklyn", "manhattan", "california", "texas", "vegas", "harbor", "bridge",
    ]

    private static func tokens(_ text: String) -> [String] {
        text.lowercased().split(whereSeparator: { !$0.isLetter }).map(String.init)
    }

    static func emoji(in text: String) -> String? { tokens(text).compactMap { emoji[$0] }.first }
    static func sticker(in text: String) -> String? { tokens(text).compactMap { stickers[$0] }.first }
    static func place(in text: String) -> String? {
        tokens(text).first(where: { places.contains($0) }).map { $0.prefix(1).uppercased() + $0.dropFirst() }
    }
}

/// A flat drawn map, used by the message cards and the Map style.
struct MapBackdrop: View {
    let seed: Int
    let pins: Int

    var body: some View {
        Canvas { context, size in
            let w = Double(size.width), h = Double(size.height)
            context.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .color(Color(red: 0.2, green: 0.36, blue: 0.27)))
            var water = Path()
            water.move(to: CGPoint(x: 0, y: h * 0.78))
            water.addCurve(to: CGPoint(x: w, y: h * 0.42), control1: CGPoint(x: w * 0.35, y: h * 0.55), control2: CGPoint(x: w * 0.6, y: h * 0.95))
            water.addLine(to: CGPoint(x: w, y: h)); water.addLine(to: CGPoint(x: 0, y: h)); water.closeSubpath()
            context.fill(water, with: .color(Color(red: 0.16, green: 0.3, blue: 0.52)))
            for k in 0..<4 {
                let x = w * (0.1 + 0.24 * Double(k)) + Double(seed % 7) * 3
                var road = Path()
                road.move(to: CGPoint(x: x, y: 0))
                road.addQuadCurve(to: CGPoint(x: x + w * 0.18, y: h), control: CGPoint(x: x - w * 0.12, y: h * 0.5))
                context.stroke(road, with: .color(Color.white.opacity(0.35)), lineWidth: 2)
            }
            guard pins > 0 else { return }
            var points: [CGPoint] = []
            for j in 0..<pins {
                points.append(CGPoint(x: w * (0.14 + 0.18 * Double(j)), y: h * (0.5 + 0.26 * sin(Double(j) * 1.7 + Double(seed)))))
            }
            if points.count > 1 {
                var route = Path(); route.move(to: points[0])
                for p in points.dropFirst() { route.addLine(to: p) }
                context.stroke(route, with: .color(Color(red: 0.4, green: 0.65, blue: 1)), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [6, 5]))
            }
            for (j, p) in points.enumerated() {
                let last = j == points.count - 1
                let r = last ? 8.0 : 5.0
                context.fill(Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)), with: .color(last ? Color.red : Color.white.opacity(0.8)))
                if last { context.stroke(Path(ellipseIn: CGRect(x: p.x - r - 3, y: p.y - r - 3, width: r * 2 + 6, height: r * 2 + 6)), with: .color(Color.white), lineWidth: 2) }
            }
        }
    }
}

private struct MapCard: View {
    let place: String
    let t: CGFloat

    var body: some View {
        VStack(spacing: 0) {
            MapBackdrop(seed: place.count, pins: 1).frame(width: t * 9, height: t * 4)
            HStack(spacing: t * 0.3) {
                Image(systemName: "mappin.and.ellipse").font(.system(size: t * 0.7))
                Text(place).font(.system(size: t * 0.8, weight: .semibold))
                Spacer(minLength: 0)
            }
            .foregroundStyle(Color.white)
            .padding(t * 0.5).frame(width: t * 9).background(Color(white: 0.16))
        }
        .clipShape(RoundedRectangle(cornerRadius: t * 0.8))
    }
}

private struct StickerCard: View {
    let emoji: String
    let t: CGFloat

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let bounce = sin(timeline.date.timeIntervalSinceReferenceDate * 5) * t * 0.25
            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: t * 0.8).fill(Color(white: 0.2))
                Text(emoji).font(.system(size: t * 2.6)).offset(y: bounce).frame(maxWidth: .infinity, maxHeight: .infinity)
                Text("GIF").font(.system(size: t * 0.5, weight: .bold)).padding(.horizontal, t * 0.4).padding(.vertical, t * 0.15)
                    .background(Capsule().fill(Color.black.opacity(0.5))).padding(t * 0.4)
            }
            .frame(width: t * 5.5, height: t * 4)
        }
    }
}

/// The song as screens on a phone: a message thread, a run of payments, a walk across a map, or lock-screen notifications.
struct NativeThreadView: View {
    let kind: NativeKind
    let lines: [LyricLine]
    let position: TimeInterval
    let fontSize: CGFloat
    let accent: Color
    let title: String

    private var index: Int { lines.lastIndex(where: { $0.startTime <= position }) ?? 0 }
    private var visible: [Int] {
        guard !lines.isEmpty else { return [] }
        return Array(max(0, index - 2)...index)
    }
    private var t: CGFloat { fontSize * 0.42 }
    private let blue = Color(red: 0.04, green: 0.52, blue: 1)

    var body: some View {
        Group {
            if lines.isEmpty {
                Text("♪").font(.system(size: fontSize)).foregroundStyle(Color.white.opacity(0.3))
            } else {
                switch kind {
                case .messages: messages
                case .money: money
                case .notifications: notifications
                case .map: map
                }
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.spring(response: 0.4, dampingFraction: 0.82), value: index)
    }

    // MARK: Messages

    private var messages: some View {
        VStack(spacing: t * 0.35) {
            ForEach(visible, id: \.self) { i in messageRow(i) }
        }
    }

    private func messageRow(_ i: Int) -> some View {
        let sent = i % 2 == 0
        let line = lines[i]
        let live = i == index
        return VStack(alignment: sent ? .trailing : .leading, spacing: t * 0.25) {
            if live, let place = LyricPictures.place(in: line.text) { MapCard(place: place, t: t) }
            if live, let sticker = LyricPictures.sticker(in: line.text) { StickerCard(emoji: sticker, t: t) }
            bubble(line, sent: sent, live: live)
        }
        .frame(maxWidth: .infinity, alignment: sent ? .trailing : .leading)
        .padding(.horizontal, fontSize * 0.6)
        .opacity(live ? 1 : 0.5)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func bubble(_ line: LyricLine, sent: Bool, live: Bool) -> some View {
        var text = Text("")
        for word in line.words {
            let on = !live || position >= word.startTime
            text = text + Text(word.text + " ").foregroundColor(Color.white.opacity(on ? 1 : 0.4))
        }
        if let emoji = LyricPictures.emoji(in: line.text) { text = text + Text(emoji) }
        return text
            .font(.system(size: t, weight: .medium))
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.horizontal, t * 0.8).padding(.vertical, t * 0.45)
            .background(RoundedRectangle(cornerRadius: t * 0.9).fill(sent ? blue : Color(white: 0.24)))
            .frame(maxWidth: fontSize * 11, alignment: sent ? .trailing : .leading)
    }

    // MARK: Money

    private func amount(_ line: LyricLine) -> Int {
        5 + line.text.unicodeScalars.reduce(0) { $0 + Int($1.value) } % 95
    }

    private var money: some View {
        VStack(spacing: t * 0.4) {
            ForEach(visible, id: \.self) { i in
                let line = lines[i]
                HStack(spacing: t * 0.6) {
                    Image(systemName: "dollarsign.circle.fill").font(.system(size: t * 1.6)).foregroundStyle(Color(red: 0.3, green: 0.85, blue: 0.45))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(line.text).font(.system(size: t, weight: .semibold)).lineLimit(1).foregroundStyle(Color.white)
                        Text("Paid  $\(amount(line))").font(.system(size: t * 0.75)).foregroundStyle(Color(red: 0.3, green: 0.85, blue: 0.45))
                    }
                    Spacer(minLength: 0)
                }
                .padding(t * 0.7)
                .frame(maxWidth: fontSize * 12)
                .background(RoundedRectangle(cornerRadius: t * 0.9).fill(Color.white.opacity(0.1)))
                .opacity(i == index ? 1 : 0.45)
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    // MARK: Notifications

    private var notifications: some View {
        VStack(spacing: t * 0.3) {
            ForEach(Array(visible.reversed().enumerated()), id: \.element) { order, i in
                HStack(alignment: .top, spacing: t * 0.6) {
                    RoundedRectangle(cornerRadius: t * 0.4).fill(accent).frame(width: t * 1.6, height: t * 1.6)
                        .overlay(Image(systemName: "moon.fill").font(.system(size: t * 0.8)).foregroundStyle(Color.black.opacity(0.7)))
                    VStack(alignment: .leading, spacing: 2) {
                        HStack {
                            Text(title).font(.system(size: t * 0.8, weight: .semibold)).lineLimit(1)
                            Spacer()
                            Text(order == 0 ? "now" : "\(order)m ago").font(.system(size: t * 0.65)).foregroundStyle(Color.white.opacity(0.5))
                        }
                        Text(lines[i].text).font(.system(size: t * 0.9)).lineLimit(2).foregroundStyle(Color.white.opacity(0.9))
                    }
                }
                .padding(t * 0.7)
                .frame(maxWidth: fontSize * 12)
                .background(RoundedRectangle(cornerRadius: t).fill(Color(white: 0.17).opacity(0.95)))
                .scaleEffect(1 - CGFloat(order) * 0.04)
                .opacity(1 - Double(order) * 0.3)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
    }

    // MARK: Map

    private var map: some View {
        VStack(spacing: t * 0.5) {
            MapBackdrop(seed: lines[index].text.count, pins: min(5, index + 1))
                .frame(width: fontSize * 8, height: fontSize * 2.6)
                .clipShape(RoundedRectangle(cornerRadius: t))
            Text(lines[index].text).font(.system(size: t * 1.1, weight: .semibold)).foregroundStyle(Color.white).lineLimit(1)
        }
    }
}
