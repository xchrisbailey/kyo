import SwiftUI

/// The four kinds in slot order. It reflows to a column at large text sizes.
struct MonthLegend: View {
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 14) { MonthLegendItems() }
                VStack(alignment: .leading, spacing: 4) { MonthLegendItems() }
            }
            Text("Tasks: hollow planned, filled completed, split both")
        }
        .font(.caption)
        .foregroundStyle(theme.secondaryText)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Marks on each day, in order: events, tasks, habits, memos. Hollow task marks mean planned, filled mean completed, split mean both.")
        .accessibilityIdentifier("month-legend")
    }
}
