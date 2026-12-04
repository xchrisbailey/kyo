import SwiftUI

struct TaskProjectAssignmentMenu: View {
    @Environment(\.projectsEnabled) private var projectsEnabled
    let task: DailyTask
    let projects: [Project]
    let assign: (UUID?) -> Void

    var body: some View {
        if projectsEnabled && projects.contains(where: { !$0.isArchived }) {
            Menu("Move to project", systemImage: "folder") {
                ForEach(projects.filter { !$0.isArchived }) { project in
                    Button(project.name) { assign(project.id) }
                        .accessibilityIdentifier("task-project-option-\(project.id.uuidString)")
                }
            }
            .accessibilityIdentifier("task-move-project-\(task.id.uuidString)")
        }
        if projectsEnabled && task.projectID != nil {
            Button("Remove from project", systemImage: "folder.badge.minus") { assign(nil) }
                .accessibilityIdentifier("task-remove-project-\(task.id.uuidString)")
        }
    }
}
