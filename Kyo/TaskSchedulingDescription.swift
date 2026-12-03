import SwiftUI

/// A planned day described in words, which the on-device model interprets.
struct TaskSchedulingDescription: View {
    @ObservedObject var workflow: TaskSchedulingWorkflow
    var isFocused: FocusState<Bool>.Binding
    let onInterpret: () -> Void

    var body: some View {
        Section("Describe a planned day") {
            TextField("For example, next Friday", text: $workflow.schedulingDescription, axis: .vertical)
                .focused(isFocused)
                .lineLimit(1...4)
                .accessibilityIdentifier("task-scheduling-description")
            if let unavailable = workflow.availabilityMessage {
                Text(unavailable)
                    .font(.footnote)
                    .accessibilityIdentifier("task-scheduling-unavailable")
            }
            Button("Interpret", action: onInterpret)
                .disabled(workflow.isInterpreting || workflow.availabilityMessage != nil ||
                          workflow.schedulingDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityIdentifier("task-scheduling-interpret")
            if workflow.isInterpreting {
                ProgressView("Interpreting…")
                    .accessibilityIdentifier("task-scheduling-interpreting")
            }
        }
    }
}
