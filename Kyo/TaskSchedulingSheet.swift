import SwiftUI

struct TaskSchedulingSheet: View {
    @Environment(\.dismiss) private var dismiss
    /// Built when first read, so a new sheet value made while it's on screen keeps the draft in progress.
    @State private var workflowHolder: BuiltOnce<TaskSchedulingWorkflow>
    private var workflow: TaskSchedulingWorkflow { workflowHolder.value }
    @State private var interpretationTask: Task<Void, Never>?
    @FocusState private var isDescriptionFocused: Bool
    let onConfirm: (Date) -> Bool

    init(date: Date? = nil, languageModel: any OnDeviceLanguageModel = FoundationOnDeviceLanguageModel(), onConfirm: @escaping (Date) -> Bool) {
        workflowHolder = BuiltOnce { TaskSchedulingWorkflow(date: date, languageModel: languageModel) }
        self.onConfirm = onConfirm
    }

    var body: some View {
        NavigationStack {
            Form {
                TaskSchedulingQuickChoices(workflow: workflow)
                TaskSchedulingPlannedDay(workflow: workflow)
                TaskSchedulingDescription(workflow: workflow, isFocused: $isDescriptionFocused) {
                    isDescriptionFocused = false
                    interpretationTask?.cancel()
                    interpretationTask = Task { await workflow.interpretDescription() }
                }
                if let message = workflow.message {
                    Section {
                        Text(message)
                            .accessibilityIdentifier("task-scheduling-message")
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Do later")
            .onDisappear {
                interpretationTask?.cancel()
                workflow.cancel()
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        interpretationTask?.cancel()
                        workflow.cancel()
                        dismiss()
                    }
                        .accessibilityIdentifier("task-scheduling-cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm") {
                        if workflow.confirm(onConfirm) { dismiss() }
                    }
                    .disabled(!workflow.canConfirm)
                    .accessibilityIdentifier("task-scheduling-confirm")
                }
            }
        }
    }
}
