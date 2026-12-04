import SwiftUI

/// A section's placeholder row, such as "No tasks yet", drawn as a one-row card.
struct WatchEmptyRow: View {
    let text: String
    @Environment(\.watchPalette) private var palette

    var body: some View {
        Text(text)
            .font(.footnote)
            .foregroundStyle(palette.secondaryText.style)
            .padding(.vertical, 7)
            .padding(.horizontal, 9)
            .frame(maxWidth: .infinity, alignment: .leading)
            .listRow(background: WatchTaskRowBackground(position: .only))
    }
}
