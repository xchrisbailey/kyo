import SwiftUI

/// The weekday titles over the grid's columns.
struct MonthWeekdayRow: View {
    @Environment(\.theme) private var theme
    let titles: [String]

    var body: some View {
        HStack(spacing: 0) {
            // Fixed labels in a fixed order, and two can share a title, so position is their identity.
            ForEach(titles.enumerated(), id: \.offset) { _, title in
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(theme.secondaryText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.bottom, 4)
        .accessibilityHidden(true)
    }
}
