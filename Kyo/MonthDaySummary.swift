import Foundation

/// The selected day's Day summary: its date, then a section for each kind that has something.
struct MonthDaySummary: Equatable {
    let title: String
    let accessibilityTitle: String
    let sections: [MonthSummarySection]

    var isEmpty: Bool { sections.isEmpty }
}
