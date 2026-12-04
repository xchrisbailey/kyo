import SwiftUI

private struct ThemedTint: ViewModifier {
    @Environment(\.theme) private var theme

    func body(content: Content) -> some View {
        content.tint(theme.controlTint)
    }
}

extension View {
    /// Tints the controls below with the theme's control tint, or leaves iOS's own when it has none.
    func themedTint() -> some View {
        modifier(ThemedTint())
    }
}
