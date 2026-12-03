import SwiftUI

/// Habits due today, checked off from their rows.
struct TodayHabitsSection: View {
    @Environment(\.theme) private var theme
    @ObservedObject var habitList: HabitListStore
    @ObservedObject var sections: CollapsedSections
    let openAllHabits: () -> Void
    let editHabit: (UUID) -> Void

    var body: some View {
        TodaySection(
            title: "Habits",
            note: "Small steps, daily",
            collapsedSummary: habitList.collapsedSummary,
            section: .habits,
            sections: sections,
            linkTitle: habitList.hasHabits ? "See all" : nil,
            linkHint: "Opens the Habits sheet",
            linkAction: openAllHabits
        ) {
            VStack(spacing: 0) {
                if habitList.habits.isEmpty {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("No habits yet")
                            .font(.body)
                            .foregroundStyle(theme.secondaryText)
                        Text("Tap + to add one")
                            .font(.caption)
                            .foregroundStyle(theme.tertiaryText)
                    }
                    .frame(maxWidth: .infinity, minHeight: 55, alignment: .leading)
                    .padding(.horizontal, 14)
                    .accessibilityElement(children: .combine)
                } else if habitList.todayHabits.isEmpty {
                    Text("Nothing due today")
                        .font(.body)
                        .foregroundStyle(theme.secondaryText)
                        .frame(maxWidth: .infinity, minHeight: 55, alignment: .leading)
                        .padding(.horizontal, 14)
                }
                ForEach(Array(habitList.todayHabits.enumerated()), id: \.element.id) { index, entry in
                    if index > 0 { RowDivider() }
                    HabitRow(
                        entry: entry,
                        onToggle: { habitList.toggleCheckOff(id: entry.id) },
                        onEdit: { editHabit(entry.id) }
                    )
                }
            }
        }
    }
}
