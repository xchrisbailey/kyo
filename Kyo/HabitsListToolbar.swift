import SwiftUI

/// The Habits sheet's toolbar: Done, add, and Edit for reordering.
struct HabitsListToolbar: ToolbarContent {
    let habitList: HabitListStore
    let isEditing: Bool
    let onDone: () -> Void

    var body: some ToolbarContent {
        // Edit mode's own Done sits in the same corner, so the sheet's Done waits for it to end.
        if !isEditing {
            ToolbarItem(placement: .confirmationAction) {
                Button("Done", action: onDone)
                    .fontWeight(.semibold)
            }
        }
        ToolbarItem(placement: .primaryAction) {
            NavigationLink {
                HabitForm(onSave: { name, schedule in habitList.addHabit(name: name, schedule: schedule) != nil })
            } label: {
                Image(systemName: "plus")
            }
            .accessibilityLabel("Add habit")
            .accessibilityHint("Opens the new habit form")
        }
        ToolbarItem(placement: .primaryAction) {
            EditButton()
                .accessibilityHint("Lets you drag habits to reorder them")
        }
    }
}
