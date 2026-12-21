import SwiftUI

/// What a tiny cartoon drawing does while it is on screen.
private enum ToonMove { case spin, beat, bob, flicker, sway, drive, blink, flash, fly, rain }

private struct ToonThing {
    let symbol: String
    let color: Color
    let move: ToonMove
}

private enum ToonDictionary {
    private static let yellow = Color(red: 1, green: 0.85, blue: 0.2)
    private static let table: [(words: [String], thing: ToonThing)] = [
        (["sun", "summer", "sunshine", "morning", "day", "light", "shine", "shining"], ToonThing(symbol: "sun.max.fill", color: yellow, move: .spin)),
        (["moon", "midnight", "night", "tonight", "dark", "sleep", "dream", "dreams"], ToonThing(symbol: "moon.stars.fill", color: Color(red: 1, green: 0.9, blue: 0.45), move: .sway)),
        (["star", "stars", "sky", "wish"], ToonThing(symbol: "star.fill", color: yellow, move: .spin)),
        (["heart", "love", "loved", "baby", "kiss", "darling", "hearts"], ToonThing(symbol: "heart.fill", color: Color(red: 1, green: 0.3, blue: 0.45), move: .beat)),
        (["fire", "burn", "burning", "flame", "hot", "lit"], ToonThing(symbol: "flame.fill", color: Color(red: 1, green: 0.55, blue: 0.1), move: .flicker)),
        (["rain", "cry", "crying", "tears", "storm", "cloud", "clouds"], ToonThing(symbol: "cloud.rain.fill", color: Color(red: 0.62, green: 0.82, blue: 1), move: .rain)),
        (["car", "drive", "driving", "road", "ride", "street", "highway", "wheels"], ToonThing(symbol: "car.fill", color: Color(red: 1, green: 0.35, blue: 0.3), move: .drive)),
        (["ocean", "sea", "wave", "waves", "water", "river", "swim", "tide"], ToonThing(symbol: "water.waves", color: Color(red: 0.3, green: 0.8, blue: 1), move: .bob)),
        (["music", "song", "sing", "singing", "dance", "dancing", "melody", "sound", "radio", "rhythm", "beat"], ToonThing(symbol: "music.note", color: Color(red: 0.55, green: 0.9, blue: 0.55), move: .bob)),
        (["eyes", "eye", "look", "looking", "see", "watch", "watching"], ToonThing(symbol: "eye.fill", color: .white, move: .blink)),
        (["crown", "king", "queen", "gold", "win", "winner", "champion"], ToonThing(symbol: "crown.fill", color: Color(red: 1, green: 0.8, blue: 0.2), move: .sway)),
        (["lightning", "thunder", "electric", "shock", "wild", "crazy"], ToonThing(symbol: "bolt.fill", color: yellow, move: .flash)),
        (["fly", "flying", "wings", "plane", "high", "away", "heaven"], ToonThing(symbol: "airplane", color: Color(red: 0.6, green: 0.85, blue: 1), move: .fly)),
        (["tree", "leaf", "leaves", "flower", "flowers", "garden", "spring", "green"], ToonThing(symbol: "leaf.fill", color: Color(red: 0.4, green: 0.85, blue: 0.4), move: .sway)),
        (["party", "balloon", "birthday", "celebrate", "gift", "tonight's"], ToonThing(symbol: "balloon.fill", color: Color(red: 1, green: 0.4, blue: 0.6), move: .bob)),
        (["money", "cash", "rich", "dollar", "dollars", "pay"], ToonThing(symbol: "dollarsign.circle.fill", color: Color(red: 0.4, green: 0.85, blue: 0.45), move: .bob)),
        (["home", "house", "door", "inside"], ToonThing(symbol: "house.fill", color: Color(red: 1, green: 0.65, blue: 0.3), move: .bob)),
        (["time", "clock", "hours", "minutes", "waiting", "wait"], ToonThing(symbol: "clock.fill", color: .white, move: .spin)),
        (["smile", "happy", "laugh", "laughing", "joy"], ToonThing(symbol: "face.smiling.inverse", color: yellow, move: .bob)),
        (["phone", "call", "calling", "text"], ToonThing(symbol: "phone.fill", color: Color(red: 0.4, green: 0.85, blue: 0.5), move: .flash)),
    ]

    static func thing(for word: String) -> ToonThing? {
        let clean = word.lowercased().trimmingCharacters(in: .punctuationCharacters)
        return table.first { $0.words.contains(clean) }?.thing
    }
}

/// A small outlined drawing that moves the way the thing it shows would.
private struct ToonProp: View {
    let thing: ToonThing
    let size: CGFloat
    @State private var popped = false

    private func symbol(_ color: Color) -> some View {
        Image(systemName: thing.symbol).font(.system(size: size, weight: .black)).foregroundStyle(color)
    }

    private var outlined: some View {
        let r = size * 0.07
        return ZStack {
            ForEach(0..<8, id: \.self) { k in
                symbol(.black).offset(x: cos(Double(k) * .pi / 4) * r, y: sin(Double(k) * .pi / 4) * r)
            }
            symbol(thing.color)
        }
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            ZStack {
                outlined
                    .scaleEffect(x: sx(t), y: sy(t))
                    .rotationEffect(.degrees(rotation(t)))
                    .offset(x: dx(t), y: dy(t))
                    .opacity(opacity(t))
                if thing.move == .rain { drops(t) }
            }
        }
        .frame(width: size * 1.3, height: size * 1.3)
        .scaleEffect(popped ? 1 : 0.01)
        .onAppear { withAnimation(.spring(response: 0.38, dampingFraction: 0.42)) { popped = true } }
    }

    private func sx(_ t: Double) -> CGFloat {
        switch thing.move {
        case .beat: 1 + 0.2 * pow(abs(sin(t * 6)), 6)
        case .flicker: 1 - 0.07 * sin(t * 11 + 1)
        default: 1
        }
    }
    private func sy(_ t: Double) -> CGFloat {
        switch thing.move {
        case .beat: 1 + 0.2 * pow(abs(sin(t * 6)), 6)
        case .flicker: 1 + 0.13 * sin(t * 13)
        case .blink: t.truncatingRemainder(dividingBy: 2.4) > 2.25 ? 0.1 : 1
        default: 1
        }
    }
    private func rotation(_ t: Double) -> Double {
        switch thing.move {
        case .spin: t * 80
        case .sway: sin(t * 2.4) * 14
        case .bob: sin(t * 2) * 6
        case .flicker: sin(t * 9) * 3
        case .fly: -12 + sin(t * 1.5) * 6
        case .rain: sin(t * 1.6) * 4
        default: 0
        }
    }
    private func dx(_ t: Double) -> CGFloat {
        switch thing.move {
        case .drive: sin(t * 2) * size * 0.22
        case .fly: sin(t * 1.5) * size * 0.35
        default: 0
        }
    }
    private func dy(_ t: Double) -> CGFloat {
        switch thing.move {
        case .bob: sin(t * 3.2) * size * 0.12
        case .drive: -abs(sin(t * 9)) * size * 0.07
        case .fly: cos(t * 1.5) * size * 0.1
        default: 0
        }
    }
    private func opacity(_ t: Double) -> Double {
        thing.move == .flash ? (sin(t * 14) > 0 ? 1 : 0.6) : 1
    }

    private func drops(_ t: Double) -> some View {
        ZStack {
            ForEach(0..<3, id: \.self) { k in
                let phase = (t * 1.3 + Double(k) / 3).truncatingRemainder(dividingBy: 1)
                Capsule().fill(Color(red: 0.3, green: 0.7, blue: 1))
                    .overlay(Capsule().stroke(Color.black, lineWidth: size * 0.04))
                    .frame(width: size * 0.12, height: size * 0.22)
                    .offset(x: (Double(k) - 1) * size * 0.28, y: size * 0.35 + phase * size * 0.4)
                    .opacity(1 - phase)
            }
        }
    }
}

/// Chunky outlined letters that squash and stretch as they are sung, with a little drawing for what the word says.
struct ToonWord: View {
    let context: WordContext

    private static let palette: [Color] = [
        Color(red: 1, green: 0.85, blue: 0.24), Color(red: 1, green: 0.42, blue: 0.62), Color(red: 0.3, green: 0.79, blue: 0.94),
        Color(red: 0.48, green: 0.85, blue: 0.56), Color(red: 1, green: 0.62, blue: 0.11),
    ]

    private var color: Color {
        let sum = context.word.text.unicodeScalars.reduce(0) { $0 + Int($1.value) }
        return Self.palette[sum % Self.palette.count]
    }
    private var reached: Bool { context.distance <= 0 }
    private var progress: Double { context.isActive ? context.progress : (reached ? 1 : 0) }

    private func letters(_ fill: Color) -> some View {
        Text(context.word.text).font(context.typeface.font(size: context.fontSize, weight: .black)).foregroundStyle(fill).fixedSize()
    }

    var body: some View {
        let size = context.fontSize
        let p = context.isActive ? context.progress : 0
        let launch = context.isActive && p < 0.18 ? 1 - p / 0.18 : 0
        let hop = context.isActive ? sin(min(1, p * 1.5) * .pi) : 0
        let r = size * 0.055
        letterStack(size: size, r: r)
            .scaleEffect(x: 1 + 0.14 * launch - 0.1 * hop, y: 1 - 0.18 * launch + 0.2 * hop, anchor: .bottom)
            .rotationEffect(.degrees(context.isActive ? sin(p * .pi * 2) * 4 : 0))
            .offset(y: -size * 0.28 * hop)
            .overlay(alignment: .top) {
                if reached, let thing = ToonDictionary.thing(for: context.word.text) {
                    ToonProp(thing: thing, size: size * 0.62).offset(y: -size * 0.78)
                }
            }
            .animation(context.animated ? .spring(response: 0.25, dampingFraction: 0.6) : nil, value: context.isActive)
    }

    private func letterStack(size: CGFloat, r: CGFloat) -> some View {
        ZStack {
            letters(.black).offset(x: r * 0.8, y: r * 2.2)   // the cartoon drop-shadow slab
            ForEach(0..<8, id: \.self) { k in
                letters(.black).offset(x: cos(Double(k) * .pi / 4) * r, y: sin(Double(k) * .pi / 4) * r)
            }
            letters(reached ? color : Color.white.opacity(0.7))
        }
    }
}
