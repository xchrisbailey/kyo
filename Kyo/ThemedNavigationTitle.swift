import SwiftUI

private struct ThemedNavigationTitle: ViewModifier {
    let title: LocalizedStringKey

    func body(content: Content) -> some View {
        content
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(title)
                        .headerStyle(.navigationTitle)
                        .accessibilityAddTraits(.isHeader)
                }
            }
    }
}

extension View {
    /// The title of a screen in a navigation bar, set in the theme's header font. A screen iOS draws
    /// itself, such as the system event detail, doesn't use this and keeps iOS's title.
    func themedNavigationTitle(_ title: LocalizedStringKey) -> some View {
        modifier(ThemedNavigationTitle(title: title))
    }
}
