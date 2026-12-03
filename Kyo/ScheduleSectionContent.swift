import SwiftUI

/// The Schedule section's card content: a prompt line while Kyo can't read the calendars (Connect,
/// access off, access unavailable), and Today's events once access is granted, compact until the user shows more.
struct ScheduleSectionContent: View {
    @Environment(\.theme) private var theme
    @ObservedObject var schedule: ScheduleStore

    var body: some View {
        VStack(spacing: 0) {
            if schedule.showsConnectPrompt {
                SchedulePromptLine(
                    text: "See today's events", button: "Connect", buttonID: "schedule-connect",
                    action: { Task { await schedule.connect() } }, onDismiss: schedule.dismissSchedule
                )
            } else if schedule.showsAccessOffLine {
                SchedulePromptLine(
                    text: "Calendar access is off", button: "Open Settings", buttonID: "schedule-open-settings",
                    buttonValue: schedule.reportsSettingsRequests && schedule.settingsOpenRequests > 0 ? "Requested" : nil,
                    action: { schedule.openSettings() }, onDismiss: schedule.dismissSchedule
                )
            } else if schedule.showsUnavailableLine {
                SchedulePromptLine(text: "Calendar access isn't available", onDismiss: schedule.dismissSchedule)
            } else if schedule.showsNothingScheduled {
                Text("Nothing scheduled")
                    .font(.body)
                    .foregroundStyle(theme.secondaryText)
                    .frame(maxWidth: .infinity, minHeight: 55, alignment: .leading)
                    .padding(.horizontal, 14)
            } else if schedule.showsEvents {
                if let line = schedule.allDayLine, let label = schedule.allDayAccessibilityLabel {
                    Button {
                        schedule.openAllDayEvents()
                    } label: {
                        Text(line)
                            .font(.subheadline)
                            .foregroundStyle(theme.secondaryText)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .padding(.horizontal, 14)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(label)
                    .accessibilityAddTraits(.isButton)
                    .accessibilityHint("Shows event details")
                    .accessibilityIdentifier("schedule-all-day")
                    if !schedule.timedEvents.isEmpty { ScheduleDivider() }
                }
                if schedule.showsNothingElseToday {
                    Text("Nothing else today")
                        .font(.body)
                        .foregroundStyle(theme.secondaryText)
                        .frame(maxWidth: .infinity, minHeight: 55, alignment: .leading)
                        .padding(.horizontal, 14)
                        .accessibilityIdentifier("schedule-nothing-else")
                }
                ForEach(Array(schedule.visibleRows.enumerated()), id: \.element.id) { index, row in
                    if index > 0 { ScheduleDivider() }
                    ScheduleRow(row: row, open: { schedule.open(row.event.id) })
                }
                if let more = schedule.moreText, let label = schedule.moreAccessibilityLabel {
                    ScheduleDivider()
                    ScheduleToggleLine(title: more, accessibilityLabel: label, identifier: "schedule-more") {
                        schedule.showMore()
                    }
                } else if schedule.showsShowLess {
                    ScheduleDivider()
                    ScheduleToggleLine(title: "Show less", accessibilityLabel: "Show less", identifier: "schedule-show-less") {
                        schedule.showLess()
                    }
                }
            }
        }
        .animation(.default, value: schedule.isShowingMore)
        // The details of a timed row or a lone all-day event. Opened from the all-day list, they
        // show on top of that list instead.
        .sheet(item: Binding(
            get: { schedule.isChoosingAllDayEvent ? nil : schedule.presentedDetail },
            set: { if $0 == nil { schedule.dismissDetail() } }
        )) { detail in
            EventDetailSheet(detail: detail)
        }
        .sheet(isPresented: Binding(
            get: { schedule.isChoosingAllDayEvent },
            set: { if !$0 { schedule.dismissAllDayChooser() } }
        )) {
            AllDayEventChooser(schedule: schedule)
        }
    }
}
