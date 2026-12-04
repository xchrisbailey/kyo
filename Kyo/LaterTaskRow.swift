import SwiftUI

/// A deferred task in Later: its text, project and planned day, then what can be done with it.
struct LaterTaskRow: View {
    @Environment(\.projectsEnabled) private var projectsEnabled
    @Environment(\.theme) private var theme
    let task: DailyTask
    @ObservedObject var taskList: TaskListStore
    let onEdit: () -> Void
    let onReschedule: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(task.text)
                .accessibilityIdentifier("later-task-\(task.id.uuidString)")
            if projectsEnabled, let project = taskList.projectCatalog.first(where: { $0.id == task.projectID }) {
                Text(project.name)
                    .font(.subheadline)
                    .foregroundStyle(theme.secondaryText)
                    .accessibilityIdentifier("later-task-project-\(task.id.uuidString)")
            }
            if let date = task.plannedOn?.date(in: .autoupdatingCurrent) {
                Text(date, format: .dateTime.weekday(.wide).month(.wide).day().year())
                    .font(.subheadline)
                    .foregroundStyle(theme.secondaryText)
                    .accessibilityIdentifier("later-task-planned-day-\(task.id.uuidString)")
            }
            TaskProjectAssignmentMenu(task: task, projects: taskList.projectCatalog) {
                taskList.assignTask(id: task.id, to: $0)
            }
            Button("Edit", action: onEdit)
                .buttonStyle(.borderless)
                .accessibilityIdentifier("later-task-edit-\(task.id.uuidString)")
            Button("Reschedule", action: onReschedule)
                .buttonStyle(.borderless)
                .accessibilityIdentifier("later-task-reschedule-\(task.id.uuidString)")
            Button("Bring to Today") { taskList.bringTaskToToday(id: task.id) }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("task-bring-to-today-\(task.id.uuidString)")
            if projectsEnabled && task.projectID != nil {
                Button("Return to project") { taskList.returnTaskToProject(id: task.id) }
                    .buttonStyle(.borderless)
                    .accessibilityIdentifier("later-task-return-to-project-\(task.id.uuidString)")
            }
            Button("Delete", role: .destructive) { taskList.deleteTask(id: task.id) }
                .buttonStyle(.borderless)
                .accessibilityIdentifier("later-task-delete-\(task.id.uuidString)")
        }
    }
}
