import Combine
import Foundation
import Observation

/// Month's habits: the habit slot's mark, its spoken phrase, and the habit rows of the Day summary,
/// worked out from the habit list's log and the schedule each habit had on each day.
@MainActor
final class HabitMonthContent: MonthContentSource {
    let kind = MonthKind.habits
    let changes: AnyPublisher<Void, Never>

    private let calendar: Calendar
    private let list: HabitListStore
    private let changeSubject = PassthroughSubject<Void, Never>()

    init(habits list: HabitListStore, calendar: Calendar = .current) {
        self.calendar = calendar
        self.list = list
        changes = changeSubject.eraseToAnyPublisher()
        observeHabits()
    }

    /// Month refreshes synchronously on each change, so it's told once the habits are stored, and
    /// reads them from the list. The list reports every assignment, equal or not, and each is one
    /// change for Month. Tracking is one-shot, so each change tracks the next.
    private func observeHabits() {
        withObservationTracking(options: .didSet) {
            _ = list.habits
        } onChange: { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                self.changeSubject.send()
                self.observeHabits()
            }
        }
    }

    func content(on days: [Date]) -> [Date: MonthKindDay] {
        content(on: days, calendar: calendar)
    }

    func content(on days: [Date], calendar: Calendar) -> [Date: MonthKindDay] {
        var result: [Date: MonthKindDay] = [:]
        for day in days {
            let checkOffDay = TaskCompletionDay(date: day, calendar: calendar)
            // A habit has a row when it was due or was checked off, and a check-off counts wherever it falls.
            let entries = list.habits.compactMap { habit -> (habit: Habit, isDue: Bool, isChecked: Bool)? in
                let isDue = habit.countedAsDue(on: day, calendar: calendar)
                let isChecked = habit.checkOffs.contains(checkOffDay)
                return isDue || isChecked ? (habit, isDue, isChecked) : nil
            }
            guard !entries.isEmpty else { continue }
            let rows = entries.map {
                MonthSummaryRow(
                    id: "habit-\($0.habit.id)", text: $0.habit.name, kind: .habit(isChecked: $0.isChecked),
                    accessibilityValue: $0.isChecked ? "Checked off" : "Not checked off"
                )
            }
            if entries.contains(where: \.isChecked) {
                let isComplete = entries.allSatisfy { $0.isChecked || !$0.isDue }
                result[day] = MonthKindDay(
                    mark: isComplete ? .filled : .hollow,
                    phrase: isComplete ? "all habits done" : "some habits done",
                    rows: rows
                )
            } else {
                result[day] = MonthKindDay(rows: rows)
            }
        }
        return result
    }
}
