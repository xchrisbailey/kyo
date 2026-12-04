import SwiftUI

/// The header, the grid and the legend under it.
struct MonthCalendar: View {
    @ObservedObject var model: MonthModel

    var body: some View {
        MonthHeader(model: model)
            .padding(.bottom, 18)

        MonthGrid(model: model)

        MonthLegend()
            .padding(.top, 12)
    }
}
