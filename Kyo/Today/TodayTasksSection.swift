import SwiftUI

/// Today's everyday tasks, with the new task row while a draft is open.
struct TodayTasksSection: View {
    @Environment(\.theme) private var theme
    @ObservedObject var taskList: TaskListStore
    @ObservedObject var sections: CollapsedSections
    let projectsEnabled: Bool
    let projects: [Project]
    let scrollProxy: ScrollViewProxy
    let isShowingTaskDraft: Bool
    @Binding var taskDraft: String
    @Binding var taskDraftProjectID: UUID?
    @Binding var revealTaskDraftWhenShown: Bool
    var isTaskDraftFocused: FocusState<Bool>.Binding
    let openLater: () -> Void
    let doLater: (UUID) -> Void
    let saveTaskDraft: () -> Void
    let scheduleTaskDraft: () -> Void
    let cancelTaskDraft: () -> Void

    var body: some View {
        let tasks = taskList.tasksSection(projectsEnabled: projectsEnabled)
        TodaySection(
            title: "Tasks",
            note: "For today",
            collapsedSummary: tasks.isEmpty ? "No tasks" : "\(tasks.filter(\.isComplete).count) of \(tasks.count) done",
            section: .tasks,
            sections: sections,
            linkTitle: "Later",
            linkHint: "Opens deferred tasks",
            linkAction: openLater
        ) {
            VStack(spacing: 0) {
                if tasks.isEmpty && !isShowingTaskDraft {
                    Text("No tasks yet")
                        .font(.body)
                        .foregroundStyle(theme.secondaryText)
                        .frame(maxWidth: .infinity, minHeight: 55, alignment: .leading)
                        .padding(.horizontal, 14)
                }
                ForEach(Array(tasks.enumerated()), id: \.element.id) { index, task in
                    if index > 0 { RowDivider() }
                    TaskRow(
                        task: task,
                        onToggle: { taskList.toggleTask(id: task.id) },
                        onEdit: { text in taskList.editTask(id: task.id, text: text) != nil },
                        onDelete: { _ = taskList.deleteTask(id: task.id) },
                        onDoLater: { doLater(task.id) },
                        projects: projects,
                        onAssignProject: { taskList.assignTask(id: task.id, to: $0) }
                    )
                }
                if isShowingTaskDraft {
                    if !tasks.isEmpty { RowDivider() }
                    TaskDraftRow(
                        text: $taskDraft, projectID: $taskDraftProjectID, projects: projects, isFocused: isTaskDraftFocused, submit: saveTaskDraft,
                        schedule: scheduleTaskDraft,
                        cancel: cancelTaskDraft
                    )
                        .id("task-draft")
                        .onAppear {
                            guard revealTaskDraftWhenShown else { return }
                            revealTaskDraftWhenShown = false
                            isTaskDraftFocused.wrappedValue = true
                            withAnimation { scrollProxy.scrollTo("task-draft", anchor: .center) }
                        }
                }
            }
        }
    }
}
