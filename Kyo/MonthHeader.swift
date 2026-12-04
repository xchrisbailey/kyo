import SwiftUI

/// The month and year at full size, with the chevrons beside them and, away from the current month,
/// the way back. The controls sit below the title when the widest month name of the year, with the
/// way back showing, doesn't fit beside them. That choice depends on the widest name and not on the
/// shown month, so the chevrons stay put while the user pages.
struct MonthHeader: View {
    let model: MonthModel
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let controls = MonthHeaderControls(model: model, showsWayBack: !model.isShowingCurrentMonth)
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    MonthTitle(text: model.headerText)
                    reservingWayBack(controls)
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 8) {
                        reservingWidestTitle(MonthTitle(text: model.headerText))
                            .frame(maxWidth: .infinity, alignment: .leading)
                        reservingWayBack(controls)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        // A title too long even for a line of its own shrinks instead of wrapping.
                        MonthTitle(text: model.headerText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        reservingWayBack(controls)
                    }
                }
            }
        }
    }

    /// `shown`, laid out in the room the widest month name of the year needs. `ViewThatFits` measures
    /// that room, so the row stays a row (or stays stacked) for every month.
    private func reservingWidestTitle(_ shown: some View) -> some View {
        ZStack(alignment: .leading) {
            // Fixed, hidden labels that only reserve room, so position is their identity.
            ForEach(model.headerTextsInShownYear.enumerated(), id: \.offset) { _, text in
                Text(text)
                    .headerStyle(.largeTitle)
                    .hidden()
                    .accessibilityHidden(true)
            }
            shown
        }
        .lineLimit(1)
    }

    /// `shown`, laid out in the room the controls need with the way back showing, with the chevrons at
    /// the slot's trailing end. The way back takes the room to their left when it appears, so the
    /// chevrons stay put, below the title as well as beside it.
    private func reservingWayBack(_ shown: some View) -> some View {
        MonthHeaderControls(model: model, showsWayBack: true)
            .hidden()
            .overlay(alignment: .trailing) { shown }
    }
}
