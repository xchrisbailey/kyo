import SwiftUI

/// A project detail's toolbar: Done, then Restore for an archived project or Rename and Archive for an
/// active one. While Projects is off the buttons are hidden.
struct ProjectDetailToolbar: ToolbarContent {
    let projectsEnabled: Bool
    let isArchived: Bool
    let onDone: () -> Void
    let onRestore: () -> Void
    let onRename: () -> Void
    let onArchive: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .confirmationAction) {
            Button("Done", action: onDone)
                .opacity(projectsEnabled ? 1 : 0)
                .accessibilityHidden(!projectsEnabled)
                .accessibilityIdentifier("projects-done")
        }
        ToolbarItemGroup(placement: .primaryAction) {
            if projectsEnabled && isArchived {
                Button("Restore", action: onRestore)
                    .accessibilityLabel("Restore project")
                    .accessibilityIdentifier("project-restore")
            } else if projectsEnabled {
                Button("Rename", action: onRename)
                    .accessibilityIdentifier("project-rename")
                Button("Archive", action: onArchive)
                    .accessibilityLabel("Archive project")
                    .accessibilityIdentifier("project-archive")
            }
        }
    }
}
