import SwiftUI

/// One line of the Day summary, drawn as its kind needs. It is one accessibility element and carries its
/// own label, value and identifier. A habit's line shows its checked state as an indicator, not a control;
/// an event's shows its calendar dot, its time and its location as the Schedule draws them.
struct MonthSummaryRowView: View {
    @Environment(\.theme) private var theme
    let row: MonthSummaryRow

    var body: some View {
        HStack(spacing: 10) {
            switch row.kind {
            case .plain, .memo:
                title
            case .task(let isComplete):
                Image(systemName: isComplete ? "checkmark.circle.fill" : "calendar")
                    .foregroundStyle(theme.kindTasks)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    title
                    if let projectName = row.projectName {
                        Text(projectName)
                            .font(.caption)
                            .foregroundStyle(theme.secondaryText)
                    }
                    Text(isComplete ? "Completed" : "Planned")
                        .font(.caption)
                        .foregroundStyle(theme.secondaryText)
                }
            case .habit(let isChecked):
                Image(systemName: isChecked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isChecked ? theme.accent : theme.secondaryText)
                    .accessibilityHidden(true)
                title
            case .event(let event, _):
                Circle()
                    .fill(event.color.swiftUIColor)
                    .opacity(event.isDimmed ? 0.4 : 1)
                    .frame(width: 9, height: 9)
                timeLabel(of: event)
                EventTitleAndLocation(title: row.text, location: event.location, isPast: event.isDimmed)
            }
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .padding(.horizontal, 14)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.accessibilityLabel ?? row.text)
        .accessibilityValue(row.accessibilityValue ?? "")
        .accessibilityHint(row.event == nil ? "" : "Shows event details")
        .accessibilityIdentifier(row.accessibilityIdentifier)
    }

    private var title: some View {
        Text(row.text)
            .font(.body)
            .foregroundStyle(theme.primaryText)
    }

    @ViewBuilder
    private func timeLabel(of event: MonthEventPresentation) -> some View {
        if event.isInProgress {
            Text(event.time)
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .foregroundStyle(theme.accent)
                .lineLimit(1)
                .fixedSize()
        } else {
            Text(event.time)
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(event.isDimmed ? theme.tertiaryText : theme.secondaryText)
                .lineLimit(1)
                .fixedSize()
        }
    }
}
