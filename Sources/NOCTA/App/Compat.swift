import SwiftUI

extension Notification.Name {
    static let noctaMouseMoved = Notification.Name("nocta.mouseMoved")
}

/// Small wrappers so one code path works from macOS 12 up.
extension View {
    /// `onChange` with the same one-value closure on every macOS version.
    @ViewBuilder
    func onValueChange<V: Equatable>(of value: V, _ action: @escaping (V) -> Void) -> some View {
        if #available(macOS 14.0, *) {
            self.onChange(of: value) { _, new in action(new) }
        } else {
            self.onChange(of: value, perform: action)
        }
    }

    /// Grouped form look with no background, where the system supports it.
    @ViewBuilder
    func plainGroupedForm() -> some View {
        if #available(macOS 13.0, *) {
            self.formStyle(.grouped).scrollContentBackground(.hidden)
        } else {
            self
        }
    }

    /// Letter spacing: `tracking` needs macOS 13, `kerning` is the same idea on macOS 12.
    @ViewBuilder
    func letterSpacing(_ amount: CGFloat) -> some View {
        if #available(macOS 13.0, *) {
            self.tracking(amount)
        } else {
            self
        }
    }
}
