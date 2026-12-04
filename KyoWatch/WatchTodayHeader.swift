import SwiftUI

/// The top of Today: the wordmark, the title and the date.
struct WatchTodayHeader: View {
    let date: Date
    @Environment(\.watchPalette) private var palette

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("kyo")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(palette.secondaryText.style)
                .accessibilityLabel("Kyo")
            Text("Today")
                .font(.headline.weight(.bold))
                .tracking(-0.5)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(date, format: .dateTime.weekday(.wide).month(.abbreviated).day())
                .font(.caption2)
                .foregroundStyle(palette.secondaryText.style)
                .accessibilityLabel(date.formatted(.dateTime.weekday(.wide).month(.wide).day().year()))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
