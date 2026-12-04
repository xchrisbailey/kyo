import SwiftUI

/// The Habits sheet's list: every habit in habit order, with the empty state, swipe-to-delete behind a
/// confirmation and drag-to-reorder in edit mode.
struct HabitsList: View {
    @Environment(\.theme) private var theme
    @ObservedObject var habitList: HabitListStore
    @Environment(\.dismiss) private var dismiss
    @State private var editMode = EditMode.inactive
    @State private var pendingDelete: Habit?

    var body: some View {
        List {
            ThemedListGroup {
                ForEach(habitList.habitOverviews) { overview in
                    NavigationLink {
                        HabitForm(
                            habit: overview.habit,
                            onSave: { name, schedule in habitList.editHabit(id: overview.id, name: name, schedule: schedule) != nil },
                            onDelete: { habitList.deleteHabit(id: overview.id) }
                        )
                    } label: {
                        HabitsSheetRow(overview: overview)
                    }
                    .accessibilityHint("Edits this habit")
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button("Delete", role: .destructive) { pendingDelete = overview.habit }
                            .accessibilityLabel("Delete habit: \(overview.habit.name)")
                    }
                }
                .onMove { habitList.moveHabits(fromOffsets: $0, toOffset: $1) }
            }
        }
        .themedListBackground()
        .overlay {
            if habitList.habitOverviews.isEmpty {
                Text("No habits yet")
                    .foregroundStyle(theme.secondaryText)
            }
        }
        .themedNavigationTitle("Habits")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            HabitsListToolbar(habitList: habitList, isEditing: editMode.isEditing, onDone: { dismiss() })
        }
        .confirmationDialog(
            "Delete this habit?",
            isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }),
            titleVisibility: .visible,
            presenting: pendingDelete
        ) { habit in
            Button("Delete habit and log", role: .destructive) { habitList.deleteHabit(id: habit.id) }
            Button("Cancel", role: .cancel) {}
        } message: { habit in
            Text("This permanently deletes \"\(habit.name)\" and its log. It can't be undone.")
        }
        // After `.toolbar`, so the Edit button's own state is the one the toolbar reads to hide Done.
        .environment(\.editMode, $editMode)
    }
}
