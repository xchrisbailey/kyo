import SwiftUI

struct TaskRow: View {
    @Environment(\.projectsEnabled) private var projectsEnabled
    @Environment(\.theme) private var theme
    @ScaledMetric(relativeTo: .body) private var checkboxSide: CGFloat = 23
    @ScaledMetric(relativeTo: .body) private var checkmarkSize: CGFloat = 11
    @ScaledMetric(relativeTo: .body) private var targetSide: CGFloat = 44
    let task: DailyTask
    let onToggle: () -> Void
    let onEdit: (String) -> Bool
    let onDelete: () -> Void
    var onDoLater: (() -> Void)? = nil
    var onReturnToProject: (() -> Void)? = nil
    var projects: [Project] = []
    var onAssignProject: ((UUID?) -> Void)? = nil

    @State private var isEditing = false
    @State private var draft = ""
    @State private var isDeleteRevealed = false
    @State private var shareItems: ShareItems?
    @FocusState private var isEditorFocused: Bool

    private let deleteWidth: CGFloat = 84

    var body: some View {
        ZStack(alignment: .trailing) {
            rowContents
                .offset(x: isDeleteRevealed ? -deleteWidth : 0)
                .contentShape(Rectangle())
                .simultaneousGesture(
                    DragGesture(minimumDistance: 12)
                        .onEnded { value in
                            guard abs(value.translation.width) > abs(value.translation.height) else { return }
                            if value.translation.width < -40 {
                                withAnimation(.easeOut(duration: 0.2)) { isDeleteRevealed = true }
                            } else if value.translation.width > 40 {
                                withAnimation(.easeOut(duration: 0.2)) { isDeleteRevealed = false }
                            }
                        }
                )

            if isDeleteRevealed {
                Button(action: onDelete) {
                    Label("Delete", systemImage: "trash")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(theme.onDestructive)
                        .frame(width: deleteWidth)
                        .frame(maxHeight: .infinity)
                        .background(theme.destructive)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("task-delete-\(task.id.uuidString)")
                .accessibilityLabel("Delete task: \(task.text)")
                .accessibilityHint("Deletes this task")
                .transition(.identity)
            }
        }
        .clipped()
        .contextMenu {
            if projectsEnabled, let onAssignProject {
                TaskProjectAssignmentMenu(task: task, projects: projects, assign: onAssignProject)
            }
            if !task.isComplete, let onDoLater {
                Button("Do later", systemImage: "calendar", action: onDoLater)
                    .accessibilityIdentifier("task-do-later-\(task.id.uuidString)")
            }
            if projectsEnabled, !task.isComplete, let onReturnToProject {
                Button("Return to project", systemImage: "arrow.uturn.backward", action: onReturnToProject)
                    .accessibilityIdentifier("task-return-to-project-\(task.id.uuidString)")
            }
            Button("Share", systemImage: "square.and.arrow.up", action: share)
            Button("Delete", systemImage: "trash", role: .destructive, action: onDelete)
        }
        // A popover anchored to the row on iPad; a sheet on iPhone.
        .popover(item: $shareItems) { items in
            ShareSheet(items: items) { shareItems = nil }
                .presentationDetents([.medium, .large])
                .presentationCompactAdaptation(.sheet)
        }
        .onChange(of: isEditing) { _, editing in
            if editing {
                draft = task.text
                isEditorFocused = true
            } else {
                isEditorFocused = false
            }
        }
        .onChange(of: task.text) { _, newText in
            if !isEditing { draft = newText }
        }
    }

    private var rowContents: some View {
        HStack(spacing: 10) {
            // Tap gestures rather than `Button`s on this row: the swipe is a simultaneous gesture, which
            // doesn't cancel a button, so a `Button` would also fire when a swipe ends on it.
            Group {
                if task.isUnscheduled && !task.isComplete {
                    Image(systemName: "sun.max")
                        .foregroundStyle(theme.accent)
                } else {
                    checkboxGlyph
                }
            }
                .frame(width: max(44, targetSide), height: max(44, targetSide))
                .contentShape(Rectangle())
                .onTapGesture(perform: onToggle)
                .accessibilityElement(children: .ignore)
                .accessibilityAddTraits(.isButton)
                .accessibilityLabel(task.isUnscheduled && !task.isComplete ? "Do today: \(task.text)" : task.text)
                .accessibilityValue(task.isUnscheduled && !task.isComplete ? "Unscheduled" : task.isComplete ? "Completed" : "Not completed")
                .accessibilityHint(task.isUnscheduled && !task.isComplete ? "Chooses this project task for Today" : task.isComplete ? "Reopens this task" : "Marks this task complete")
                .accessibilityIdentifier("\(task.isUnscheduled && !task.isComplete ? "task-do-today" : "task-checkbox")-\(task.id.uuidString)")
                .accessibilityAction { onToggle() }
                .accessibilityAction(named: "Share", share)

            if isEditing {
                TextField("Edit task", text: $draft)
                    .font(.body)
                    .textFieldStyle(.plain)
                    .focused($isEditorFocused)
                    .submitLabel(.done)
                    .onSubmit(saveEdit)
                    .accessibilityLabel("Edit task")
                    .accessibilityIdentifier("task-editor-\(task.id.uuidString)")
                    .accessibilityAction(named: "Share", share)
            } else {
                Text(task.text)
                    .font(.body)
                    .foregroundStyle(task.isComplete ? theme.secondaryText : theme.primaryText)
                    .strikethrough(task.isComplete, color: theme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture { isEditing = true }
                    .accessibilityElement(children: .ignore)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityIdentifier("task-edit-\(task.id.uuidString)")
                    .accessibilityLabel("Edit task: \(task.text)")
                    .accessibilityHint("Edits this task")
                    .accessibilityAction { isEditing = true }
                    .accessibilityAction(named: "Share", share)
            }
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .frame(minHeight: 55)
        .background(theme.card)
    }

    private var checkboxGlyph: some View {
        ZStack {
            Circle()
                .strokeBorder(task.isComplete ? theme.accent : theme.tertiaryText, lineWidth: 1.5)
                .background(Circle().fill(task.isComplete ? theme.accent : .clear))
                .frame(width: checkboxSide, height: checkboxSide)
            if task.isComplete {
                Image(systemName: "checkmark")
                    .font(.system(size: checkmarkSize, weight: .bold))
                    .foregroundStyle(theme.onAccent)
            }
        }
        .accessibilityHidden(true)
    }

    private func saveEdit() {
        guard onEdit(draft) else { return }
        isEditing = false
    }

    /// Opens the share sheet with the Task's saved text, leaving any inline edit as it is.
    private func share() {
        shareItems = ShareItems(TaskSharePayload.make(for: task))
    }
}
