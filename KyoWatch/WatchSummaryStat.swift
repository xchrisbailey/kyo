import SwiftUI

struct WatchSummaryStat: View {
    let value: String
    let label: String
    @Environment(\.watchPalette) private var palette

    var body: some View {
        VStack(spacing: 1) {
            Text(value)
                .font(.system(.caption, design: .rounded, weight: .semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(label)
                .font(.caption2)
                .foregroundStyle(palette.secondaryText.style)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}
