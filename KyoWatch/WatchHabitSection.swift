import SwiftUI

/// Today's habits: to-do first, then the done group (gray, no strikethrough). Tapping a row
/// checks the habit off or unchecks it; there are no swipe actions or editing.
struct WatchHabitSection: View {
    let habits: [TodayHabit]
    let doneCount: Int
    let todayCount: Int
    /// Shown in place of the rows when no habit is due today.
    let emptyMessage: String
    @ObservedObject var sections: CollapsedSections
    let onToggle: (TodayHabit) -> Void

    var body: some View {
        WatchSectionHeader(
            title: "Habits",
            section: .habits,
            sections: sections,
            count: WatchCollapsedCount.progress(done: doneCount, total: todayCount)
        )
        .listRow(top: 8, bottom: 5)

        if !sections.isCollapsed(.habits) {
            if habits.isEmpty {
                WatchEmptyRow(text: emptyMessage)
            } else {
                ForEach(Array(habits.enumerated()), id: \.element.id) { index, entry in
                    WatchHabitRow(entry: entry, onToggle: { onToggle(entry) })
                        .padding(.horizontal, 9)
                        .overlay(alignment: .top) {
                            if index > 0 { WatchRowDivider().padding(.horizontal, 9) }
                        }
                        .listRow(background: WatchTaskRowBackground(position: .position(index: index, count: habits.count)))
                }
            }
        }
    }
}
