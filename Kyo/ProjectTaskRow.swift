import SwiftUI

/// A task in a project's detail. An archived project's tasks are for reference only, so they show
/// their text and state without the task controls.
struct ProjectTaskRow: View {
    @Environment(\.theme) private var theme
    let task: DailyTask
    let isArchived: Bool
    @ObservedObject var projects: ProjectListStore
    @ObservedObject var taskList: TaskListStore
    let onDoLater: (DailyTask) -> Void

    var body: some View {
        if isArchived {
            HStack {
                Image(systemName: task.isComplete ? "checkmark.circle.fill" : "circle")
                    .accessibilityHidden(true)
                Text(task.text)
            }
            .foregroundStyle(task.isComplete ? theme.secondaryText : theme.primaryText)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(task.isComplete ? "\(task.text), completed" : task.text)
            .accessibilityIdentifier("project-task-reference-\(task.id.uuidString)")
        } else {
            TaskRow(task: task,
                    onToggle: {
                        if task.isUnscheduled && !task.isComplete { projects.doToday(taskID: task.id) }
                        else { taskList.toggleTask(id: task.id) }
                    },
                    onEdit: { taskList.editTask(id: task.id, text: $0) != nil },
                    onDelete: { taskList.deleteTask(id: task.id) },
                    onDoLater: { onDoLater(task) },
                    onReturnToProject: task.isUnscheduled ? nil : { projects.returnToProject(taskID: task.id) },
                    projects: projects.projects,
                    onAssignProject: { taskList.assignTask(id: task.id, to: $0) })
                .listRowInsets(EdgeInsets())
        }
    }
}
