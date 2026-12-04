import SwiftUI

/// The planned day being chosen, on a wheel, with what choosing it means and a way back to Today.
struct TaskSchedulingPlannedDay: View {
    @ObservedObject var workflow: TaskSchedulingWorkflow

    var body: some View {
        Section("Planned day") {
            DatePicker("Choose a date", selection: $workflow.proposedDate, displayedComponents: .date)
                .datePickerStyle(.wheel)
                .labelsHidden()
                .accessibilityIdentifier("task-planned-day-picker")
            Text(workflow.preview)
                .accessibilityIdentifier("task-planned-day-preview")
            Text("This task appears on Today on this day and carries forward until completed.")
                .font(.footnote)
            Button("Today", action: workflow.chooseToday)
                .accessibilityIdentifier("task-scheduling-today")
        }
    }
}
