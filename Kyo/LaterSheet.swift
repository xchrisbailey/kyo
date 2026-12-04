import SwiftUI

struct LaterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var taskList: TaskListStore
    var languageModel: any OnDeviceLanguageModel = FoundationOnDeviceLanguageModel()
    @State private var editingTask: DailyTask?
    @State private var reschedulingTask: DailyTask?

    var body: some View {
        NavigationStack {
            List {
                if taskList.laterTasks.isEmpty {
                    ThemedListGroup {
                        Text("No deferred tasks")
                            .accessibilityIdentifier("later-empty")
                    }
                }
                ForEach(taskList.laterTasks) { task in
                    ThemedListGroup {
                        LaterTaskRow(task: task, taskList: taskList, onEdit: { editingTask = task }, onReschedule: { reschedulingTask = task })
                    }
                }
            }
            .sheet(item: $editingTask) { task in
                LaterTaskEditSheet(task: task) { text in
                    taskList.editTask(id: task.id, text: text) != nil
                }
            }
            .sheet(item: $reschedulingTask) { task in
                TaskSchedulingSheet(date: task.plannedOn?.date(in: .autoupdatingCurrent), languageModel: languageModel) { date in
                    taskList.deferTask(id: task.id, to: date) != nil
                }
            }
            .themedListBackground()
            .themedNavigationTitle("Later")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("later-done")
                }
            }
        }
    }
}
