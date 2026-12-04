import Combine
import Foundation
import Observation

/// Incomplete planned tasks and completion-day history for Month. A task has only its current
/// state here: completing it removes its planned row and adds the actual completion-day row.
@MainActor
final class TaskMonthContent: MonthContentSource {
    let kind = MonthKind.tasks
    private let taskList: TaskListStore
    private var projectsEnabled = true
    private var projects: [Project]
    private let changeSubject = PassthroughSubject<Void, Never>()
    let changes: AnyPublisher<Void, Never>

    init(taskList: TaskListStore, projectsPreference: ProjectsPreferenceStore? = nil) {
        self.taskList = taskList
        projects = taskList.projectCatalog
        projectsEnabled = projectsPreference?.isEnabled ?? true
        changes = changeSubject.eraseToAnyPublisher()
        if let projectsPreference { observe(projectsPreference) }
        observeTasks()
        observeProjectCatalog()
    }

    /// The store reports every refresh of its tasks, equal or not, and each is one change for Month.
    private func observeTasks() {
        withObservationTracking(options: .didSet) {
            _ = taskList.tasks
        } onChange: { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.changeSubject.send()
                self.observeTasks()
            }
        }
    }

    /// The catalog is read once it's stored, and kept here before Month is told.
    private func observeProjectCatalog() {
        withObservationTracking(options: .didSet) {
            _ = taskList.projectCatalog
        } onChange: { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.projects = self.taskList.projectCatalog
                self.changeSubject.send()
                self.observeProjectCatalog()
            }
        }
    }

    /// Month refreshes synchronously on each change, so the new value is kept here before Month is told.
    /// Tracking is one-shot, so each change tracks the next.
    private func observe(_ preference: ProjectsPreferenceStore) {
        withObservationTracking(options: .didSet) {
            _ = preference.isEnabled
        } onChange: { [weak self, weak preference] _ in
            MainActor.assumeIsolated {
                guard let self, let preference else { return }
                self.projectsEnabled = preference.isEnabled
                self.changeSubject.send()
                self.observe(preference)
            }
        }
    }

    func content(on days: [Date]) -> [Date: MonthKindDay] {
        taskContent(on: days, calendar: nil)
    }

    func content(on days: [Date], calendar: Calendar) -> [Date: MonthKindDay] {
        taskContent(on: days, calendar: calendar)
    }

    private func taskContent(on days: [Date], calendar: Calendar?) -> [Date: MonthKindDay] {
        var content: [Date: MonthKindDay] = [:]
        for day in days {
            let planned = taskList.tasksPlanned(on: day, calendar: calendar)
            let completed = taskList.tasksCompleted(on: day, calendar: calendar)
            guard !planned.isEmpty || !completed.isEmpty else { continue }
            let phrases = [
                planned.isEmpty ? nil : MonthKindDay.countPhrase(planned.count, one: "task planned", other: "tasks planned"),
                completed.isEmpty ? nil : MonthKindDay.countPhrase(completed.count, one: "task completed", other: "tasks completed")
            ].compactMap { $0 }
            content[day] = MonthKindDay(
                mark: planned.isEmpty ? .filled : (completed.isEmpty ? .hollow : .mixed),
                phrase: phrases.joined(separator: ", "),
                rows: planned.map { row($0, isComplete: false) } + completed.map { row($0, isComplete: true) }
            )
        }
        return content
    }
    private func row(_ task: DailyTask, isComplete: Bool) -> MonthSummaryRow {
        let project = projectsEnabled ? projects.first { $0.id == task.projectID } : nil
        return MonthSummaryRow(id: "task-\(task.id.uuidString)", text: task.text,
                        kind: .task(isComplete: isComplete), projectName: project?.name,
                        accessibilityLabel: project.map { "\(task.text), \($0.name)" }, accessibilityValue: isComplete ? "Completed" : "Planned")
    }

}
