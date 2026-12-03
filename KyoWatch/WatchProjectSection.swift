import SwiftUI

/// The Projects section's rows: its header, then each project's header and tasks. Shows nothing
/// when there are no projects to list.
struct WatchProjectSection: View {
    let projects: [Project]
    /// Every task on Today; each project shows the ones assigned to it.
    let tasks: [DailyTask]
    @ObservedObject var sections: CollapsedSections
    let onToggle: (DailyTask) -> Void
    let onEdit: (DailyTask) -> Void
    let onDelete: (DailyTask) -> Void

    var body: some View {
        if !projects.isEmpty {
            let assignedTasks = tasks.filter { $0.projectID != nil }
            WatchSectionHeader(
                title: "Projects",
                section: .projects,
                sections: sections,
                count: WatchCollapsedCount.progress(done: assignedTasks.filter(\.isComplete).count, total: assignedTasks.count)
            )
            .listRow(top: 8, bottom: 5)

            if !sections.isCollapsed(.projects) {
                ForEach(projects) { project in
                    let tasks = self.tasks.filter { $0.projectID == project.id }
                    WatchProjectHeader(project: project, tasks: tasks, sections: sections)
                        .listRow(top: 5, bottom: 5)
                    if !sections.isProjectCollapsed(project.id) {
                        WatchTaskRows(tasks: tasks, onToggle: onToggle, onEdit: onEdit, onDelete: onDelete)
                    }
                }
            }
        }
    }
}
