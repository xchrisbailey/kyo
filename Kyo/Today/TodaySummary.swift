import SwiftUI

/// Tasks and habits done today, under the header.
struct TodaySummary: View {
    @Environment(\.theme) private var theme
    let tasksDone: Int
    let taskCount: Int
    let habitsDone: Int
    let habitCount: Int

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            SummaryStat(value: "\(tasksDone) / \(taskCount)", label: "Tasks done")
            statDivider
            SummaryStat(value: "\(habitsDone) / \(habitCount)", label: "Habits done")
        }
        .padding(.vertical, 17)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(theme.separator.opacity(0.6))
                .frame(height: 0.5)
        }
        .padding(.bottom, 5)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Today's summary")
    }

    private var statDivider: some View {
        Rectangle()
            .fill(theme.separator.opacity(0.6))
            .frame(width: 0.5, height: 39)
            .padding(.horizontal, 12)
            .accessibilityHidden(true)
    }
}
