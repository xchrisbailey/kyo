import SwiftUI

/// The weekday titles over the month's days, seven to a row, which swipes between months.
struct MonthGrid: View {
    @Environment(\.theme) private var theme
    @ObservedObject var model: MonthModel

    var body: some View {
        VStack(spacing: 4) {
            MonthWeekdayRow(titles: model.weekdayTitles)
            ForEach(model.weeks) { week in
                HStack(spacing: 0) {
                    ForEach(week.cells) { cell in
                        if let day = cell.day {
                            MonthDayCell(day: day) { model.select(day.date) }
                        } else {
                            Color.clear
                                .frame(maxWidth: .infinity, minHeight: 1)
                                .accessibilityHidden(true)
                        }
                    }
                }
            }
        }
        .padding(8)
        // Seven columns can't hold accessibility-size text, so the grid stops growing at the largest
        // standard size. The header, legend and Day summary keep scaling.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .background(theme.listRow, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .cardHairline(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .contentShape(Rectangle())
        .simultaneousGesture(swipe)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("month-grid")
    }

    /// A mostly horizontal drag moves a month. It runs beside the scroll view's own drag, and a mostly
    /// vertical one is left to the scroll view alone.
    private var swipe: some Gesture {
        DragGesture(minimumDistance: 24)
            .onEnded { drag in
                let across = drag.translation.width
                guard abs(across) > 48, abs(across) > abs(drag.translation.height) * 2 else { return }
                if across < 0 { model.showNextMonth() } else { model.showPreviousMonth() }
            }
    }
}
