import SwiftUI

struct TaskDraftRow: View {
    @Environment(\.projectsEnabled) private var projectsEnabled
    @Environment(\.theme) private var theme
    @Binding var text: String
    @Binding var projectID: UUID?
    let projects: [Project]
    var isFocused: FocusState<Bool>.Binding
    let submit: () -> Void
    let schedule: () -> Void
    let cancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if projectsEnabled && !projects.isEmpty {
                TaskCaptureProjectPicker(projects: projects, projectID: $projectID)
                    .foregroundStyle(theme.accent)
            }
            HStack(spacing: 10) {
                Circle()
                    .strokeBorder(theme.tertiaryText, lineWidth: 1.5)
                    .frame(width: 23, height: 23)
                    .accessibilityHidden(true)

                TextField("New task", text: $text)
                    .font(.body)
                    .textFieldStyle(.plain)
                    .focused(isFocused)
                    .submitLabel(.done)
                    .onSubmit(submit)
                    .accessibilityLabel("New task")
                    .accessibilityIdentifier("new-task")

                Button("Planned day", systemImage: "calendar", action: schedule)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(theme.accent)
                    .frame(width: 44, height: 44)
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("new-task-schedule")

                Button("Cancel task", systemImage: "xmark", action: cancel)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.plain)
                    .foregroundStyle(theme.secondaryText)
                    .frame(width: 44, height: 44)
                    .accessibilityIdentifier("new-task-cancel")
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .frame(minHeight: 55)
    }
}
