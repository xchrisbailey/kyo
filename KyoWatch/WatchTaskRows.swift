import SwiftUI

/// One list row per task, joined into a single rounded card, with swipe actions to edit or delete.
struct WatchTaskRows: View {
    let tasks: [DailyTask]
    let onToggle: (DailyTask) -> Void
    let onEdit: (DailyTask) -> Void
    let onDelete: (DailyTask) -> Void
    @Environment(\.watchPalette) private var palette

    var body: some View {
        ForEach(Array(tasks.enumerated()), id: \.element.id) { index, task in
            WatchCheckRow(
                title: task.text,
                completed: task.isComplete,
                task: true,
                onToggle: { onToggle(task) },
                onEdit: { onEdit(task) },
                onDelete: { onDelete(task) }
            )
            .accessibilityIdentifier("task-checkbox-\(task.id.uuidString)")
            .padding(.horizontal, 9)
            .overlay(alignment: .top) {
                if index > 0 { WatchRowDivider().padding(.horizontal, 9) }
            }
            .listRow(background: WatchTaskRowBackground(position: .position(index: index, count: tasks.count)))
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button(role: .destructive) {
                    onDelete(task)
                } label: {
                    Label("Delete", systemImage: "trash")
                }
                .accessibilityIdentifier("task-delete-\(task.id.uuidString)")
                Button {
                    onEdit(task)
                } label: {
                    Label("Edit", systemImage: "pencil")
                }
                .accessibilityIdentifier("task-edit-\(task.id.uuidString)")
                .tint(palette.editTint.color)
            }
        }
    }
}
