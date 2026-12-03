import SwiftUI

struct ScheduleRow: View {
    @Environment(\.theme) private var theme
    let row: ScheduleRowPresentation
    let open: () -> Void

    private var isPast: Bool { row.state == .past }
    private var color: ScheduleColor { row.event.calendarColor }

    var body: some View {
        Button(action: open) {
            HStack(spacing: 10) {
                Circle()
                    .fill(color.swiftUIColor)
                    .opacity(isPast ? 0.4 : 1)
                    .frame(width: 9, height: 9)
                timeLabel
                EventTitleAndLocation(title: row.event.displayTitle, location: row.location, isPast: isPast)
            }
            .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading)
            .padding(.horizontal, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.accessibilityLabel)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Shows event details")
    }

    @ViewBuilder
    private var timeLabel: some View {
        if row.state == .inProgress {
            Text(row.timeText)
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(theme.accent)
                .lineLimit(1)
                .fixedSize()
        } else {
            Text(row.timeText)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(isPast ? theme.tertiaryText : theme.secondaryText)
                .lineLimit(1)
                .fixedSize()
        }
    }
}
