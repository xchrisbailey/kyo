import SwiftUI

/// A habit row; tapping anywhere on it toggles the check-off. Day-based habits show the flame
/// streak (hidden at 0); weekly targets show only week progress, with no week streak on the Watch.
struct WatchHabitRow: View {
    let entry: TodayHabit
    let onToggle: () -> Void
    @Environment(\.watchPalette) private var palette
    @ScaledMetric(relativeTo: .footnote) private var checkSize: CGFloat = 17
    @ScaledMetric(relativeTo: .caption2) private var flameSize: CGFloat = 9

    var body: some View {
        Button(action: onToggle) {
            rowContent
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(entry.habit.name)
        .accessibilityValue(accessibilityValue)
        .accessibilityHint(entry.isCheckedOffToday ? "Removes today's check-off" : "Checks this habit off for today")
    }

    private var rowContent: some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: entry.isCheckedOffToday ? "checkmark.circle.fill" : "circle")
                .font(.system(size: checkSize, weight: .regular))
                .foregroundStyle(entry.isCheckedOffToday ? palette.accent.color : palette.secondaryText.color)
                .padding(.top, 1)
                .accessibilityHidden(true)
            Text(entry.habit.name)
                .font(.system(.footnote, weight: .regular))
                .foregroundStyle(entry.isDone ? palette.secondaryText.color : palette.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            trailingStatus
        }
        .padding(.vertical, 7)
    }

    @ViewBuilder
    private var trailingStatus: some View {
        let style = entry.isDone ? palette.secondaryText.color : palette.primaryText.color
        if let progress = entry.weekProgress {
            Text("\(progress.count)/\(progress.target)")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(style)
                .padding(.top, 2)
                .accessibilityHidden(true)
        } else if entry.streak >= 1 {
            Label {
                Text("\(entry.streak)")
                    .font(.caption2.monospacedDigit())
            } icon: {
                Image(systemName: "flame.fill")
                    .font(.system(size: flameSize))
            }
            .labelStyle(.titleAndIcon)
            .foregroundStyle(style)
            .padding(.top, 2)
            .accessibilityHidden(true)
        }
    }

    private var accessibilityValue: String {
        var value = entry.isCheckedOffToday ? "Checked off" : "Not checked off"
        if let progress = entry.weekProgress {
            value += ", \(progress.count) of \(progress.target) this week"
        } else if entry.streak >= 1 {
            value += ", \(entry.streak) day streak"
        }
        return value
    }
}
