import Foundation

/// What tapping a Day summary row opens.
enum MonthSummaryTarget: Equatable, Sendable {
    case memo(UUID)
    case event(ScheduleEventID)
}
