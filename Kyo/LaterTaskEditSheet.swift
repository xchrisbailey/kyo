import SwiftUI

struct LaterTaskEditSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var text: String
    let onSave: (String) -> Bool

    init(task: DailyTask, onSave: @escaping (String) -> Bool) {
        _text = State(initialValue: task.text)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Task", text: $text)
                    .accessibilityIdentifier("later-task-editor")
            }
            .navigationTitle("Edit task")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityIdentifier("later-edit-cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if onSave(text) { dismiss() }
                    }
                    .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .accessibilityIdentifier("later-edit-save")
                }
            }
        }
    }
}
