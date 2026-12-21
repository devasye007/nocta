import SwiftUI

enum LyricTypeface: String, CaseIterable, Identifiable {
    case rounded = "Rounded"
    case sans = "Sans"
    case serif = "Serif"
    case mono = "Mono"
    case avenir = "Avenir Next"
    case futura = "Futura"
    case georgia = "Georgia"

    var id: String { rawValue }

    func font(size: CGFloat, weight: Font.Weight) -> Font {
        switch self {
        case .rounded: .system(size: size, weight: weight, design: .rounded)
        case .sans: .system(size: size, weight: weight, design: .default)
        case .serif: .system(size: size, weight: weight, design: .serif)
        case .mono: .system(size: size, weight: weight, design: .monospaced)
        case .avenir: .custom("Avenir Next", size: size).weight(weight)
        case .futura: .custom("Futura", size: size).weight(weight)
        case .georgia: .custom("Georgia", size: size).weight(weight)
        }
    }
}
