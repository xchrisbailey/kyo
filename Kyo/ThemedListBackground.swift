import SwiftUI

private struct ThemedListBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .themedText()
    }
}

extension View {
    /// A list or form with no background of its own, so the sheet's Liquid Glass shows through.
    func themedListBackground() -> some View {
        modifier(ThemedListBackground())
    }
}
