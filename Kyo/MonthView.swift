import SwiftUI

/// Month: one calendar month as a grid, a legend under it, and the selected day's Day summary.
/// It shows what `MonthModel` reports and changes nothing but the selection.
struct MonthView: View {
    /// Which part of Month a view shows. Month is shown whole, except on a partly folded iPhone Duo,
    /// where the calendar and the selected day sit on either side of the fold.
    enum Part {
        case all
        /// The header, the grid and the legend.
        case calendar
        /// The selected day's Day summary.
        case day
    }

    @ObservedObject var model: MonthModel
    var part: Part = .all
    /// Called when a Day summary row that has a target is tapped.
    var onOpen: (MonthSummaryTarget) -> Void = { _ in }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if part != .day {
                MonthCalendar(model: model)
            }
            if part != .calendar {
                MonthDaySummaryView(summary: model.selectedSummary, onOpen: onOpen)
                    .padding(.top, part == .all ? 24 : 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
