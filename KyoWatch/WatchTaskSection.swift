import SwiftUI

/// The Tasks section's rows: its header, then today's tasks outside any project.
struct WatchTaskSection: View {
    let tasks: [DailyTask]
    @ObservedObject var sections: CollapsedSections
    let onToggle: (DailyTask) -> Void
    let onEdit: (DailyTask) -> Void
    let onDelete: (DailyTask) -> Void

    var body: some View {
        WatchSectionHeader(
            title: "Tasks",
            section: .tasks,
            sections: sections,
            count: WatchCollapsedCount.progress(done: tasks.filter(\.isComplete).count, total: tasks.count)
        )
        .listRow(top: 8, bottom: 5)

        if !sections.isCollapsed(.tasks) {
            if tasks.isEmpty {
                WatchEmptyRow(text: "No tasks yet")
                    .accessibilityIdentifier("tasks-empty")
            } else {
                WatchTaskRows(tasks: tasks, onToggle: onToggle, onEdit: onEdit, onDelete: onDelete)
            }
        }
    }
}
