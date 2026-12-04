import SwiftUI

/// The chevrons beside the month header and, when `showsWayBack` is set, the way back to their left.
struct MonthHeaderControls: View {
    @ObservedObject var model: MonthModel
    let showsWayBack: Bool

    var body: some View {
        HStack(spacing: 4) {
            if showsWayBack {
                MonthControl(systemImage: "arrow.uturn.backward", label: "Back to current month", identifier: "month-jump-back") {
                    model.showCurrentMonth()
                }
            }
            MonthControl(systemImage: "chevron.left", label: "Previous month", identifier: "month-previous") {
                model.showPreviousMonth()
            }
            MonthControl(systemImage: "chevron.right", label: "Next month", identifier: "month-next") {
                model.showNextMonth()
            }
        }
    }
}
