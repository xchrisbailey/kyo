import SwiftUI

/// The hairline between rows that share one rounded section card.
struct WatchRowDivider: View {
    @Environment(\.watchPalette) private var palette

    var body: some View {
        Rectangle()
            .fill(palette.divider.style)
            .frame(height: 0.5)
            .accessibilityHidden(true)
    }
}
