import SwiftUI

private struct ThemedText: ViewModifier {
    @Environment(\.theme) private var theme

    func body(content: Content) -> some View {
        content.foregroundStyle(theme.primaryText)
    }
}

extension View {
    /// Sets the text color of everything below that names none to the theme's primary text color.
    /// It goes on a screen's content and not on its navigation bar, so bar buttons keep iOS's own
    /// styling, disabled state included.
    func themedText() -> some View {
        modifier(ThemedText())
    }
}
