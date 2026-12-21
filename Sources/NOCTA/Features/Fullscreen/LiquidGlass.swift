import SwiftUI

extension View {
    /// Apple's Liquid Glass where the system has it, a frosted material everywhere else.
    @ViewBuilder
    func liquidGlass<S: Shape>(_ shape: S, interactive: Bool = false) -> some View {
        #if compiler(>=6.2)
        if #available(macOS 26.0, *) {
            if interactive { self.glassEffect(.regular.interactive(), in: shape) } else { self.glassEffect(.regular, in: shape) }
        } else {
            self.frostedGlass(shape)
        }
        #else
        self.frostedGlass(shape)
        #endif
    }

    func frostedGlass<S: Shape>(_ shape: S) -> some View {
        self.background(.ultraThinMaterial, in: shape)
            .overlay(shape.stroke(Color.white.opacity(0.2), lineWidth: 1))
    }
}
