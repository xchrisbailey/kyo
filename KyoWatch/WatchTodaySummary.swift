import SwiftUI

/// Today's task and habit progress, side by side in one card.
struct WatchTodaySummary: View {
    let completedTasks: Int
    let taskCount: Int
    let doneHabits: Int
    let habitCount: Int
    @Environment(\.watchPalette) private var palette

    var body: some View {
        HStack(spacing: 5) {
            WatchSummaryStat(value: "\(completedTasks) / \(taskCount)", label: "Tasks")
            WatchSummaryStat(value: "\(doneHabits) / \(habitCount)", label: "Habits")
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 6)
        .background(palette.card.style, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Today's summary")
    }
}
