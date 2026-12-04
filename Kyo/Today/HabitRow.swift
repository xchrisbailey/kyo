import SwiftUI

struct HabitRow: View {
    @Environment(\.theme) private var theme
    @ScaledMetric(relativeTo: .body) private var checkboxSide: CGFloat = 23
    @ScaledMetric(relativeTo: .body) private var checkmarkSize: CGFloat = 11
    @ScaledMetric(relativeTo: .body) private var targetSide: CGFloat = 44
    let entry: TodayHabit
    let onToggle: () -> Void
    let onEdit: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            Button(action: onToggle) {
                checkboxGlyph
                    .frame(width: max(44, targetSide), height: max(44, targetSide))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(entry.habit.name)
            .accessibilityValue(accessibilityValue)
            .accessibilityHint(entry.isCheckedOffToday ? "Removes today's check-off" : "Checks this habit off for today")

            Button(action: onEdit) {
                Text(entry.habit.name)
                    .font(.body)
                    .foregroundStyle(entry.isDone ? theme.secondaryText : theme.primaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Edit habit: \(entry.habit.name)")
            .accessibilityHint("Edits this habit")

            trailingStatus
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .frame(minHeight: 55)
    }

    private var trailingStatus: some View {
        HabitStatusLabel(weekProgress: entry.weekProgress, streak: entry.streak)
            .foregroundStyle(entry.isDone ? theme.secondaryText : theme.primaryText)
            .accessibilityHidden(true)
    }

    /// "Checked off" only when Today has a check-off; week progress and the streak follow.
    private var accessibilityValue: String {
        var value = entry.isCheckedOffToday ? "Checked off" : "Not checked off"
        if let progress = entry.weekProgress {
            value += ", " + HabitStatusLabel.spokenWeekProgress(progress)
            if progress.isTargetMet && !entry.isCheckedOffToday { value += ", target met" }
        }
        if entry.streak >= 1 {
            value += ", " + HabitStatusLabel.spokenStreak(entry.streak, isWeekly: entry.weekProgress != nil)
        }
        return value
    }

    private var checkboxGlyph: some View {
        ZStack {
            Circle()
                .strokeBorder(entry.isCheckedOffToday ? theme.accent : theme.tertiaryText, lineWidth: 1.5)
                .background(Circle().fill(entry.isCheckedOffToday ? theme.accent : .clear))
                .frame(width: checkboxSide, height: checkboxSide)
            if entry.isCheckedOffToday {
                Image(systemName: "checkmark")
                    .font(.system(size: checkmarkSize, weight: .bold))
                    .foregroundStyle(theme.onAccent)
            }
        }
        .accessibilityHidden(true)
    }
}
