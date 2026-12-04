import SwiftUI

/// Optional assignment shared by written and voice capture.
struct MemoProjectPicker: View {
    @Environment(\.projectsEnabled) private var projectsEnabled
    let projects: [Project]
    @Binding var projectID: UUID?

    var body: some View {
        if projectsEnabled && !projects.isEmpty {
            Menu {
                Button("No project") { projectID = nil }
                    .accessibilityIdentifier("memo-project-none")
                ForEach(projects.filter { !$0.isArchived }) { project in
                    Button(project.name) { projectID = project.id }
                        .accessibilityIdentifier("memo-project-option-\(project.id.uuidString)")
                }
            } label: {
                Label(projectID.flatMap { id in projects.first { $0.id == id }?.name } ?? "No project", systemImage: "folder")
            }
            .accessibilityLabel("Project")
            .accessibilityValue(projectID.flatMap { id in projects.first { $0.id == id }?.name } ?? "No project")
            .accessibilityIdentifier("memo-project-picker")
        }
    }
}
