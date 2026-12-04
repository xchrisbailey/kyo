import SwiftUI

extension MonthKind {
    var title: String {
        switch self {
        case .events: "Events"
        case .tasks: "Tasks"
        case .habits: "Habits"
        case .memos: "Memos"
        }
    }

    /// Each kind has its own hue, but a mark's meaning comes from its slot; color is a second cue.
    func markColor(in theme: Theme) -> Color {
        switch self {
        case .events: theme.kindEvents
        case .tasks: theme.kindTasks
        case .habits: theme.kindHabits
        case .memos: theme.kindMemos
        }
    }
}
