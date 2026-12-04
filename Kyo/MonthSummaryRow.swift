import Foundation

/// One line in the Day summary. What a row is decides what it draws and whether it can be tapped.
struct MonthSummaryRow: Identifiable, Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        /// Text alone, without a state indicator.
        case plain
        /// A planned or completed task, drawn with a state label, never a checkbox.
        case task(isComplete: Bool)
        /// A habit, with whether it was checked off that day. Drawn with an indicator, not a control.
        case habit(isChecked: Bool)
        /// A memo, which opens in the memo sheet.
        case memo(UUID)
        /// An event, drawn with a time and a calendar dot, which opens the event's details.
        case event(MonthEventPresentation, target: ScheduleEventID)
    }

    let id: String
    let text: String
    var kind: Kind = .plain
    var projectName: String? = nil
    /// What VoiceOver reads instead of `text`, when the row reads as more than it shows.
    var accessibilityLabel: String? = nil
    /// What VoiceOver reads after the label, such as whether a task or a habit is done.
    var accessibilityValue: String? = nil

    /// What the row's one accessibility element is found by.
    var accessibilityIdentifier: String { "month-summary-row-\(id)" }

    /// Whether a habit was checked off that day. Absent on rows of other kinds.
    var isChecked: Bool? {
        if case .habit(let isChecked) = kind { isChecked } else { nil }
    }

    /// What tapping the row opens. A row without one is plain.
    var target: MonthSummaryTarget? {
        switch kind {
        case .plain, .task, .habit: nil
        case .memo(let id): .memo(id)
        case .event(_, let target): .event(target)
        }
    }

    /// Set on an event row.
    var event: MonthEventPresentation? {
        if case .event(let presentation, _) = kind { presentation } else { nil }
    }
}
