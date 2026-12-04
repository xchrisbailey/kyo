import Foundation

struct MonthDay: Equatable {
    let date: Date
    let number: Int
    /// The day as `2026-10-06`, for identifying the cell.
    let identifier: String
    let isToday: Bool
    let isSelected: Bool
    /// One per kind, in `MonthKind.allCases` order.
    let marks: [MonthMark]
    let accessibilityLabel: String
}
