import Foundation

/// A cell in the grid. A cell before the 1st or after the last day has no day.
struct MonthCell: Identifiable, Equatable {
    let id: Int
    let day: MonthDay?
}
