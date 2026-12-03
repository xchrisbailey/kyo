import SwiftUI

private struct HeaderStyleModifier: ViewModifier {
    @Environment(\.theme) private var theme
    let style: HeaderStyle

    func body(content: Content) -> some View {
        content
            .font(theme.headerFont.font(for: style))
            .tracking(theme.headerFont.tracking(for: style))
    }
}

extension View {
    /// Sets text in the theme's header font for `style`. Headers take their font from here, so a
    /// theme with another header font restyles every one of them.
    func headerStyle(_ style: HeaderStyle) -> some View {
        modifier(HeaderStyleModifier(style: style))
    }
}
