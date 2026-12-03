import SwiftUI

/// The Habits sheet behind **See all**: every habit in habit order, with add, edit, swipe-to-delete
/// and drag-to-reorder. It has its own navigation stack, so + and tapping a row push the habit form.
struct HabitsSheet: View {
    @ObservedObject var habitList: HabitListStore

    var body: some View {
        NavigationStack {
            HabitsList(habitList: habitList)
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
}
