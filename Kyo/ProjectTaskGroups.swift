import SwiftUI

/// A project's tasks, grouped by when they're available: Today, Later with each planned day, Unscheduled
/// with Add task, then Completed, which collapses.
struct ProjectTaskGroups: View {
    @Environment(\.theme) private var theme
    let projectID: UUID
    @ObservedObject var projects: ProjectListStore
    @ObservedObject var taskList: TaskListStore
    @ObservedObject var sections: CollapsedSections
    let isArchived: Bool
    let onAddTask: () -> Void
    let onDoLater: (DailyTask) -> Void

    var body: some View {
        ThemedListGroup("Today") {
            ForEach(projects.todayTasks(in: projectID).filter { !$0.isComplete }) { task in
                ProjectTaskRow(task: task, isArchived: isArchived, projects: projects, taskList: taskList, onDoLater: onDoLater)
            }
        }
        ThemedListGroup("Later") {
            ForEach(projects.laterTasks(in: projectID)) { task in
                VStack(alignment: .leading, spacing: 4) {
                    ProjectTaskRow(task: task, isArchived: isArchived, projects: projects, taskList: taskList, onDoLater: onDoLater)
                    if let date = task.plannedOn?.date(in: .autoupdatingCurrent) {
                        Text(date, format: .dateTime.weekday(.wide).month(.wide).day().year())
                            .font(.caption)
                            .foregroundStyle(theme.secondaryText)
                            .padding(.horizontal, 14)
                            .accessibilityIdentifier("project-task-planned-day-\(task.id.uuidString)")
                    }
                }
                .padding(.bottom, 12)
                .listRowInsets(EdgeInsets())
            }
        }
        ThemedListGroup("Unscheduled") {
            ForEach(projects.unscheduledTasks(in: projectID)) { task in
                ProjectTaskRow(task: task, isArchived: isArchived, projects: projects, taskList: taskList, onDoLater: onDoLater)
            }
            if !isArchived {
                Button("Add task", action: onAddTask)
                    .accessibilityIdentifier("project-add-task")
            }
        }
        ThemedListGroup {
            Button {
                sections.toggleCompleted(projectID)
            } label: {
                Label("Completed", systemImage: sections.isCompletedCollapsed(projectID) ? "chevron.right" : "chevron.down")
                    .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            }
            .buttonStyle(.plain)
            .accessibilityValue(sections.isCompletedCollapsed(projectID) ? "collapsed" : "expanded")
            .accessibilityIdentifier("project-completed-collapse-\(projectID.uuidString)")
            if !sections.isCompletedCollapsed(projectID) {
                ForEach(projects.completedTasks(in: projectID)) { task in
                    ProjectTaskRow(task: task, isArchived: isArchived, projects: projects, taskList: taskList, onDoLater: onDoLater)
                }
            }
        }
    }
}
