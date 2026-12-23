import AppKit
import SwiftUI

extension Emotion {
    /// A lighter version of the colour, for tinting words that carry the feeling.
    var pastel: Color {
        let base = NSColor(color).usingColorSpace(.sRGB) ?? NSColor.white
        return Color(nsColor: base.blended(withFraction: 0.38, of: .white) ?? base)
    }
}

/// Makes a word move and look like what the lyric means: joy bounces, sadness sinks, anger shakes,
/// love beats like a heart, calm floats, longing trails an echo and hype hits on every beat.
struct MoodExpression: ViewModifier {
    let mood: LineMood
    /// The feeling this word carries on its own (a word like "fire" or "tears"), if any.
    let keyEmotion: Emotion?
    let index: Int
    let isActive: Bool
    let progress: Double
    let size: CGFloat
    let t: Double
    let pulse: Double
    let animated: Bool
    /// Off for text on cards and bubbles, where a glow would look wrong.
    var glows = true

    private var emphasised: Bool { keyEmotion != nil }
    private var feeling: Emotion { keyEmotion ?? mood.emotion }
    private var amp: Double { 0.5 + 0.9 * mood.arousal }
    private var seed: Double { Double(index) * 0.9 }
    private var echo: Bool { glows && isActive && (mood.emotion == .longing || mood.emotion == .sadness || feeling == .longing) }

    var motion: (x: Double, y: Double, scale: Double, rotate: Double, blur: Double) {
        guard animated else { return (0, 0, emphasised && isActive ? 1.05 : 1, 0, 0) }
        let s = Double(size)
        let p = min(1, max(0, progress))
        var x = 0.0, y = 0.0, scale = 1.0, rotate = 0.0, blur = 0.0
        switch mood.emotion {
        case .joy:
            y = isActive ? -sin(p * Double.pi) * s * 0.14 * amp : sin(t * 3.2 + seed) * s * 0.018
            scale = isActive ? 1.06 : 1
        case .love:
            scale = 1 + (isActive ? 0.03 + 0.08 * pulse : 0.012 * pulse)
            y = sin(t * 1.4 + seed) * s * 0.012
        case .sadness:
            y = s * 0.02 * (1 + sin(t * 0.8 + seed)) + (isActive ? p * s * 0.07 : 0)
            blur = isActive ? 0 : 0.5
        case .anger:
            let shake = (isActive ? 1.0 : 0.35) * amp
            x = sin(t * 53 + seed * 7) * s * 0.012 * shake
            y = cos(t * 61 + seed * 5) * s * 0.009 * shake
            rotate = sin(t * 41 + seed) * 0.8 * shake
            scale = 1 + (isActive ? 0.09 : 0.02) * pulse
        case .calm:
            y = sin(t * 0.9 + seed * 0.7) * s * 0.026
        case .longing:
            x = sin(t * 0.6 + seed) * s * 0.014
            y = sin(t * 0.5 + seed) * s * 0.011
            blur = isActive ? 0 : 0.6
        case .hype:
            scale = 1 + (isActive ? 0.06 + 0.12 * pulse : 0.04 * pulse)
            rotate = (index % 2 == 0 ? 1.0 : -1.0) * pulse * 2.2
            y = -pulse * s * 0.03
        }
        if emphasised { scale *= isActive ? 1.1 : 1.04 }
        return (x, y, scale, rotate, blur)
    }

    /// Whether this word needs a glow at all; each one is an extra blurred layer to draw on every frame.
    private var lights: Bool { glows && (isActive || emphasised) }

    func body(content: Content) -> some View {
        let m = motion
        let glow = feeling.color
        let glowAlpha = isActive ? (emphasised ? 0.95 : 0.7) : (emphasised ? 0.5 : 0.16)
        let glowRadius = (isActive ? 12.0 : 5.0) + (isActive ? 16.0 * pulse : 0) + (emphasised ? 8 : 0)
        return content
            .colorMultiply(emphasised ? feeling.pastel : Color.white)
            .shadow(color: lights ? glow.opacity(glowAlpha) : .clear, radius: lights ? glowRadius : 0)
            .background {
                if echo {
                    content.opacity(0.22).offset(x: -size * 0.05, y: size * 0.018)
                }
            }
            .rotationEffect(.degrees(m.rotate))
            .scaleEffect(m.scale)
            .offset(x: m.x, y: m.y)
    }
}
