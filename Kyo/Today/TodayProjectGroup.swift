import SwiftUI

/// One project in Today's Projects section: its header, then its tasks for today unless collapsed.
struct TodayProjectGroup: View {
    @Environment(\.theme) private var theme
    let project: Project
    @ObservedObject var taskList: TaskListStore
    @ObservedObject var projects: ProjectListStore
    @ObservedObject var sections: CollapsedSections
    let openProject: (UUID) -> Void
    let addProjectTask: (UUID) -> Void
    let doLater: (UUID) -> Void

    var body: some View {
        let tasks = projects.todayTasks(in: project.id)
        let collapsed = sections.isProjectCollapsed(project.id)
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 8) {
                Button { sections.toggleProject(project.id) } label: {
                    Image(systemName: collapsed ? "chevron.right" : "chevron.down")
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(project.name) tasks")
                .accessibilityValue(collapsed ? "collapsed" : "expanded")
                .accessibilityIdentifier("project-group-collapse-\(project.id.uuidString)")
                VStack(alignment: .leading, spacing: 4) {
                    Button { openProject(project.id) } label: {
                        Text(project.name)
                            .font(.headline)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("project-group-open-\(project.id.uuidString)")
                    Text("\(tasks.filter(\.isComplete).count) of \(tasks.count) done")
                        .font(.caption)
                        .foregroundStyle(theme.secondaryText)
                        .accessibilityIdentifier("project-group-summary-\(project.id.uuidString)")
                }
                .padding(.vertical, 10)
            }
            .padding(.horizontal, 8)
            if !collapsed {
                ForEach(tasks) { task in
                    RowDivider()
                    TaskRow(task: task,
                            onToggle: { taskList.toggleTask(id: task.id) },
                            onEdit: { taskList.editTask(id: task.id, text: $0) != nil },
                            onDelete: { taskList.deleteTask(id: task.id) },
                            onDoLater: { doLater(task.id) },
                            onReturnToProject: { projects.returnToProject(taskID: task.id) },
                            projects: projects.projects,
                            onAssignProject: { taskList.assignTask(id: task.id, to: $0) })
                }
                Button("Add task") { addProjectTask(project.id) }
                    .foregroundStyle(theme.accent)
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                    .padding(.horizontal, 14)
                    .accessibilityIdentifier("project-group-add-\(project.id.uuidString)")
            }
            RowDivider()
        }
    }
}
