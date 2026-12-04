import SwiftUI

struct TaskCaptureProjectPicker: View {
    @Environment(\.projectsEnabled) private var projectsEnabled
    let projects: [Project]
    @Binding var projectID: UUID?

    private var selectionName: String {
        projectID.flatMap { id in projects.first { $0.id == id }?.name } ?? "No project"
    }

    var body: some View {
        Menu {
            Button("No project") { projectID = nil }
                .accessibilityIdentifier("new-task-project-none")
            ForEach(projects.filter { !$0.isArchived }) { project in
                Button(project.name) { projectID = project.id }
                    .accessibilityIdentifier("new-task-project-option-\(project.id.uuidString)")
            }
        } label: {
            Label(selectionName, systemImage: "folder")
                .frame(minHeight: 44)
        }
        .accessibilityLabel("Project")
        .accessibilityValue(selectionName)
        .accessibilityIdentifier("new-task-project-picker")
    }
}
