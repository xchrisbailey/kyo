import SwiftUI

/// One-tap planned days: a weekday, one week out, or one month out.
struct TaskSchedulingQuickChoices: View {
    @ObservedObject var workflow: TaskSchedulingWorkflow

    var body: some View {
        Section("Quick choices") {
            Menu {
                ForEach(0..<7, id: \.self) { offset in
                    let weekday = (workflow.calendar.firstWeekday - 1 + offset) % 7 + 1
                    Button(workflow.calendar.weekdaySymbols[weekday - 1]) {
                        workflow.choose(.weekday(weekday))
                    }
                    .accessibilityIdentifier("task-scheduling-weekday-\(weekday)")
                }
            } label: {
                Text("Weekday")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
            }
            .accessibilityIdentifier("task-scheduling-weekday")
            Button("One week out") { workflow.choose(.weeks(1)) }
                .accessibilityIdentifier("task-scheduling-one-week")
            Button("One month out") { workflow.choose(.months(1)) }
                .accessibilityIdentifier("task-scheduling-one-month")
        }
    }
}
