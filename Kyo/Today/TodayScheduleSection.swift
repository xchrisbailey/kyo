import SwiftUI

/// Today's events, shown once Schedule has something to say.
struct TodayScheduleSection: View {
    @ObservedObject var schedule: ScheduleStore
    @ObservedObject var sections: CollapsedSections

    var body: some View {
        if schedule.showsSection {
            TodaySection(title: "Schedule", note: schedule.sectionNote, section: .schedule, sections: sections) {
                ScheduleSectionContent(schedule: schedule)
            }
        }
    }
}
