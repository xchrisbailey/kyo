import SwiftUI

extension View {
    /// Makes a view a bare `List` row: no background, or default insets, with only
    /// the 10 pt screen margin and the given vertical spacing the old `VStack` layout used.
    func listRow(top: CGFloat = 0, bottom: CGFloat = 0) -> some View {
        listRowInsets(EdgeInsets(top: top, leading: 10, bottom: bottom, trailing: 10))
            .listRowBackground(Color.clear)
    }

    /// Like `listRow`, with a per-row slice of the rounded section background.
    func listRow(background: some View) -> some View {
        listRowInsets(EdgeInsets(top: 0, leading: 10, bottom: 0, trailing: 10))
            .listRowBackground(background)
    }
}
