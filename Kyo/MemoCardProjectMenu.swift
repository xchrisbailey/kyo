import SwiftUI

/// Moves an open memo to a project, or out of its project.
struct MemoCardProjectMenu: View {
    let memo: Memo
    let projects: [Project]
    let onAssign: (UUID?) -> Void

    var body: some View {
        Menu {
            ForEach(projects.filter { !$0.isArchived }) { project in
                Button(project.name) { onAssign(project.id) }
                    .accessibilityIdentifier("memo-project-option-\(project.id.uuidString)")
            }
            if memo.projectID != nil {
                Button("Remove from project") { onAssign(nil) }
                    .accessibilityIdentifier("memo-project-remove")
            }
        } label: {
            Label(memo.projectID.flatMap { id in projects.first { $0.id == id }?.name } ?? "Move to project", systemImage: "folder")
        }
        .accessibilityLabel("Move to project")
        .accessibilityValue(memo.projectID.flatMap { id in projects.first { $0.id == id }?.name } ?? "No project")
        .accessibilityIdentifier("memo-project-move")
    }
}
