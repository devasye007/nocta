import AppKit
import SwiftUI

enum NativeKind { case messages, money, map, notifications, widgets }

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
    var artworkURL: URL? = nil
    var performance: LinePerformance? = nil

    /// The line being sung with its words acting, or the plain text for other lines (and when the feeling switch is off).
    @ViewBuilder
    private func acted<Plain: View>(_ i: Int, size: CGFloat, weight: NSFont.Weight, maxWidth: CGFloat, waiting: Double, suffix: String? = nil,
                       @ViewBuilder plain: () -> Plain) -> some View {
        if i == index, let performance {
            ActingText(words: lines[i].words, performance: performance, size: size, weight: weight, maxWidth: maxWidth, waiting: waiting, suffix: suffix)
        } else {
            plain()
        }
    }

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
                case .widgets: widgets
                }
            }
        }
        .frame(maxWidth: .infinity)
        .animation(.spring(response: 0.4, dampingFraction: 0.82), value: index)
    }

    // MARK: Messages

    private var m: CGFloat { fontSize * 0.36 }
    private let received = Color(red: 0.15, green: 0.15, blue: 0.16)

    private var attachmentLive: Bool {
        guard lines.indices.contains(index) else { return false }
        let text = lines[index].text
        return LyricPictures.place(in: text) != nil || LyricPictures.sticker(in: text) != nil
    }

    private var visibleMessages: [Int] {
        guard !lines.isEmpty else { return [] }
        return Array(max(0, index - (attachmentLive ? 1 : 2))...index)
    }

    private var typingSoon: Bool {
        guard lines.indices.contains(index + 1) else { return false }
        let gap = lines[index + 1].startTime - position
        return gap > 0 && gap < 1.5
    }

    private var stamp: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return "Today " + formatter.string(from: Date())
    }

    private var messages: some View {
        VStack(spacing: m * 0.5) {
            header
            Text(stamp).font(.system(size: m * 0.62, weight: .medium)).foregroundStyle(Color.white.opacity(0.45))
            VStack(spacing: m * 0.3) {
                ForEach(visibleMessages, id: \.self) { i in messageRow(i) }
                if typingSoon { typingRow(sent: (index + 1) % 2 == 0) }
            }
            composeBar
        }
        .padding(m * 0.9)
        .frame(width: fontSize * 11.5)
        .background(RoundedRectangle(cornerRadius: m * 1.6, style: .continuous).fill(Color.black.opacity(0.62)))
        .overlay(RoundedRectangle(cornerRadius: m * 1.6, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }

    private var header: some View {
        VStack(spacing: 2) {
            Circle()
                .fill(LinearGradient(colors: [Color(white: 0.62), Color(white: 0.36)], startPoint: .top, endPoint: .bottom))
                .frame(width: m * 2.2, height: m * 2.2)
                .overlay(Text(String(title.prefix(1)).uppercased()).font(.system(size: m * 1.1, weight: .semibold)).foregroundStyle(Color.white))
                .overlay {
                    // The contact photo is the album cover; the letter shows until it loads (or when there is no cover).
                    if let artworkURL {
                        AsyncImage(url: artworkURL) { phase in
                            if let image = phase.image { image.resizable().scaledToFill() } else { Color.clear }
                        }
                        .clipShape(Circle())
                    }
                }
            HStack(spacing: 2) {
                Text(title).font(.system(size: m * 0.62)).lineLimit(1)
                Image(systemName: "chevron.right").font(.system(size: m * 0.45, weight: .bold))
            }.foregroundStyle(Color.white.opacity(0.85))
        }
    }

    private func messageRow(_ i: Int) -> some View {
        let sent = i % 2 == 0
        let line = lines[i]
        let live = i == index
        return VStack(alignment: sent ? .trailing : .leading, spacing: m * 0.2) {
            if live, let place = LyricPictures.place(in: line.text) { MapCard(place: place, t: m) }
            if live, let sticker = LyricPictures.sticker(in: line.text) { StickerCard(emoji: sticker, t: m) }
            bubble(line, at: i, sent: sent, live: live)
            if sent && (live || i == index - 1) {
                Text(live ? "Delivered" : "Read").font(.system(size: m * 0.55, weight: .medium)).foregroundStyle(Color.white.opacity(0.4)).padding(.trailing, m * 0.4)
            }
        }
        .frame(maxWidth: .infinity, alignment: sent ? .trailing : .leading)
        .opacity(live ? 1 : 0.62)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func bubble(_ line: LyricLine, at i: Int, sent: Bool, live: Bool) -> some View {
        var text = Text("")
        for word in line.words {
            let on = !live || position >= word.startTime
            text = text + Text(word.text + " ").foregroundColor(Color.white.opacity(on ? 1 : 0.0))
        }
        let emoji = LyricPictures.emoji(in: line.text)
        if live, let emoji { text = text + Text(emoji) }
        return acted(i, size: m, weight: .regular, maxWidth: fontSize * 7.6, waiting: 0, suffix: emoji) {
            text
                .font(.system(size: m, weight: .regular))
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
            .padding(.horizontal, m * 0.75).padding(.vertical, m * 0.45)
            .background(BubbleShape(sent: sent).fill(sent ? blue : received))
            .overlay(alignment: sent ? .topLeading : .topTrailing) {
                if !live, let emoji {
                    Text(emoji).font(.system(size: m * 0.7))
                        .frame(width: m * 1.3, height: m * 1.3)
                        .background(Circle().fill(Color(white: 0.2)))
                        .overlay(Circle().stroke(Color.black, lineWidth: 1.5))
                        .offset(x: sent ? -m * 0.5 : m * 0.5, y: -m * 0.55)
                }
            }
            .padding(.horizontal, m * 0.3)
            .frame(maxWidth: fontSize * 8.5, alignment: sent ? .trailing : .leading)
    }

    private func typingRow(sent: Bool) -> some View {
        TimelineView(.animation(minimumInterval: 0.1)) { timeline in
            let now = timeline.date.timeIntervalSinceReferenceDate
            HStack(spacing: m * 0.3) {
                ForEach(0..<3, id: \.self) { k in
                    Circle().fill(Color.white.opacity(0.45 + 0.4 * sin(now * 5 - Double(k) * 0.8)))
                        .frame(width: m * 0.5, height: m * 0.5)
                }
            }
            .padding(.horizontal, m * 0.9).padding(.vertical, m * 0.65)
            .background(BubbleShape(sent: sent).fill(sent ? blue.opacity(0.7) : received))
            .padding(.horizontal, m * 0.3)
        }
        .frame(maxWidth: .infinity, alignment: sent ? .trailing : .leading)
    }

    private var composeBar: some View {
        HStack(spacing: m * 0.5) {
            Image(systemName: "plus.circle.fill").font(.system(size: m * 1.3)).foregroundStyle(Color.white.opacity(0.3))
            HStack {
                Text("iMessage").font(.system(size: m * 0.8)).foregroundStyle(Color.white.opacity(0.32))
                Spacer()
                Image(systemName: "mic.fill").font(.system(size: m * 0.8)).foregroundStyle(Color.white.opacity(0.32))
            }
            .padding(.horizontal, m * 0.8).padding(.vertical, m * 0.4)
            .overlay(Capsule().stroke(Color.white.opacity(0.18), lineWidth: 1))
        }
        .padding(.top, m * 0.2)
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
                        acted(i, size: t, weight: .semibold, maxWidth: fontSize * 10.2, waiting: 0.5) {
                            Text(line.text).font(.system(size: t, weight: .semibold)).lineLimit(1).foregroundStyle(Color.white)
                        }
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
                        acted(i, size: t * 0.9, weight: .regular, maxWidth: fontSize * 10.2, waiting: 0.5) {
                            Text(lines[i].text).font(.system(size: t * 0.9)).lineLimit(2).foregroundStyle(Color.white.opacity(0.9))
                        }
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

    // MARK: Widgets

    private var keyword: (symbol: String, word: String)? {
        for w in lines[index].words {
            let clean = w.text.lowercased().trimmingCharacters(in: .punctuationCharacters)
            if let symbol = WordIcon.symbol(for: clean) { return (symbol, clean) }
        }
        return nil
    }

    private var lineProgress: Double {
        let start = lines[index].startTime
        let end = lines.indices.contains(index + 1) ? lines[index + 1].startTime : start + 4
        return min(1, max(0, (position - start) / max(0.5, end - start)))
    }

    private func widgetCard(_ radius: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: radius, style: .continuous).fill(Color(white: 0.13).opacity(0.94))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }

    private func revealed(_ line: LyricLine) -> Text {
        var text = Text("")
        for w in line.words {
            text = text + Text(w.text + " ").foregroundColor(position >= w.startTime ? Color.white : Color.white.opacity(0.28))
        }
        return text
    }

    private var widgets: some View {
        let unit = fontSize * 2.1
        let gap = t * 0.6
        return VStack(spacing: gap) {
            if index > 0 {
                HStack(spacing: t * 0.5) {
                    Image(systemName: "backward.fill").font(.system(size: t * 0.6)).foregroundStyle(accent)
                    Text(lines[index - 1].text).font(.system(size: t * 0.75)).lineLimit(1).foregroundStyle(Color.white.opacity(0.55))
                }
                .padding(.horizontal, t * 0.8).padding(.vertical, t * 0.5)
                .frame(width: unit * 2 + gap, alignment: .leading)
                .background(widgetCard(t * 0.8))
                .opacity(0.7).transition(.move(edge: .top).combined(with: .opacity))
            }
            VStack(alignment: .leading, spacing: t * 0.5) {
                HStack(spacing: t * 0.4) {
                    Image(systemName: "music.note").font(.system(size: t * 0.7, weight: .bold)).foregroundStyle(accent)
                    Text(title).font(.system(size: t * 0.7, weight: .semibold)).foregroundStyle(Color.white.opacity(0.6)).lineLimit(1)
                    Spacer()
                }
                acted(index, size: t * 1.15, weight: .semibold, maxWidth: unit * 2 + gap - t * 1.9, waiting: 0.28) {
                    revealed(lines[index]).font(.system(size: t * 1.15, weight: .semibold)).fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(t * 0.9)
            .frame(width: unit * 2 + gap, alignment: .leading)
            .background(widgetCard(t * 1.1))
            .id(index).transition(.scale(scale: 0.94).combined(with: .opacity))
            HStack(spacing: gap) {
                VStack(spacing: t * 0.3) {
                    Image(systemName: keyword?.symbol ?? "music.note").font(.system(size: t * 1.9)).foregroundStyle(accent)
                    Text(keyword?.word ?? "♪").font(.system(size: t * 0.8, weight: .medium)).lineLimit(1).foregroundStyle(Color.white.opacity(0.75))
                }
                .frame(width: unit, height: unit).background(widgetCard(t * 1.1))
                ZStack {
                    Circle().stroke(Color.white.opacity(0.12), lineWidth: t * 0.45)
                    Circle().trim(from: 0, to: lineProgress).stroke(accent, style: StrokeStyle(lineWidth: t * 0.45, lineCap: .round)).rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.25), value: lineProgress)
                    VStack(spacing: 0) {
                        Text("\(index + 1)").font(.system(size: t * 1.1, weight: .bold))
                        Text("of \(lines.count)").font(.system(size: t * 0.55)).foregroundStyle(Color.white.opacity(0.5))
                    }
                }
                .padding(t * 0.8).frame(width: unit, height: unit).background(widgetCard(t * 1.1))
            }
        }
    }

    // MARK: Map

    private var map: some View {
        VStack(spacing: t * 0.5) {
            MapBackdrop(seed: lines[index].text.count, pins: min(5, index + 1))
                .frame(width: fontSize * 8, height: fontSize * 2.6)
                .clipShape(RoundedRectangle(cornerRadius: t))
            acted(index, size: t * 1.1, weight: .semibold, maxWidth: fontSize * 11, waiting: 0.5) {
                Text(lines[index].text).font(.system(size: t * 1.1, weight: .semibold)).foregroundStyle(Color.white).lineLimit(1)
            }
        }
    }
}


/// An iMessage bubble: rounded body with the little curl at the bottom corner.
struct BubbleShape: Shape {
    let sent: Bool

    func path(in rect: CGRect) -> Path {
        let r = min(rect.height / 2, 18)
        var path = Path(roundedRect: rect, cornerRadius: r, style: .continuous)
        let w = min(8, rect.height * 0.32)
        var tail = Path()
        if sent {
            tail.move(to: CGPoint(x: rect.maxX - r * 0.9, y: rect.maxY - r * 0.9))
            tail.addQuadCurve(to: CGPoint(x: rect.maxX + w * 0.55, y: rect.maxY), control: CGPoint(x: rect.maxX - 1, y: rect.maxY - w * 0.55))
            tail.addQuadCurve(to: CGPoint(x: rect.maxX - r * 0.9, y: rect.maxY - 1), control: CGPoint(x: rect.maxX - w * 0.6, y: rect.maxY + 1))
        } else {
            tail.move(to: CGPoint(x: rect.minX + r * 0.9, y: rect.maxY - r * 0.9))
            tail.addQuadCurve(to: CGPoint(x: rect.minX - w * 0.55, y: rect.maxY), control: CGPoint(x: rect.minX + 1, y: rect.maxY - w * 0.55))
            tail.addQuadCurve(to: CGPoint(x: rect.minX + r * 0.9, y: rect.maxY - 1), control: CGPoint(x: rect.minX + w * 0.6, y: rect.maxY + 1))
        }
        tail.closeSubpath()
        path.addPath(tail)
        return path
    }
}
