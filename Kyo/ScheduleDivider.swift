import SwiftUI

/// The hairline between the Schedule card's lines.
struct ScheduleDivider: View {
    @Environment(\.theme) private var theme

    var body: some View {
        Rectangle()
            .fill(theme.separator.opacity(0.55))
            .frame(height: 0.5)
            .accessibilityHidden(true)
    }
}
