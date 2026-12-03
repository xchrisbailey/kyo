import SwiftUI

struct HabitsSheetRow: View {
    @Environment(\.theme) private var theme
    let overview: HabitOverview

    var body: some View {
        let summary = overview.habit.schedule.summary(calendar: .current)
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text(overview.habit.name)
                    .font(.body)
                HStack(spacing: 6) {
                    Text(summary)
                    if !overview.isOnToday {
                        Text("·")
                        Text("Not today")
                    }
                }
                .font(.subheadline)
                .foregroundStyle(theme.rowDetailText)
            }
            Spacer(minLength: 8)
            HabitStatusLabel(weekProgress: overview.weekProgress, streak: overview.streak)
                .foregroundStyle(theme.primaryText)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(overview.habit.name)
        .accessibilityValue(accessibilityValue(summary: summary))
        .accessibilityIdentifier("habit-row-\(overview.id.uuidString)")
    }

    /// The schedule summary, "not due today" where it applies, then week progress and the streak.
    private func accessibilityValue(summary: String) -> String {
        var parts = [summary]
        if !overview.isOnToday { parts.append("not due today") }
        if let progress = overview.weekProgress { parts.append(HabitStatusLabel.spokenWeekProgress(progress)) }
        if overview.streak >= 1 {
            parts.append(HabitStatusLabel.spokenStreak(overview.streak, isWeekly: overview.weekProgress != nil))
        }
        return parts.joined(separator: ", ")
    }
}
