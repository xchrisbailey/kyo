import SwiftUI

/// The titles of Today's all-day events, to choose which one to open. Its details show on top.
struct AllDayEventChooser: View {
    @Environment(\.theme) private var theme
    @ObservedObject var schedule: ScheduleStore

    var body: some View {
        NavigationStack {
            List {
                ThemedListGroup {
                    ForEach(schedule.allDayEvents) { event in
                        Button {
                            schedule.open(event.id)
                        } label: {
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(event.calendarColor.swiftUIColor)
                                    .frame(width: 9, height: 9)
                                Text(event.displayTitle)
                                    .foregroundStyle(theme.primaryText)
                                Spacer(minLength: 0)
                            }
                            .contentShape(Rectangle())
                        }
                        .accessibilityLabel("\(event.displayTitle), \(event.calendarTitle) calendar")
                        .accessibilityAddTraits(.isButton)
                        .accessibilityHint("Shows event details")
                    }
                }
            }
            .themedListBackground()
            .themedNavigationTitle("All day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { schedule.dismissAllDayChooser() }
                }
            }
        }
        .presentationDetents([.medium])
        .sheet(item: Binding(
            get: { schedule.presentedDetail },
            set: { if $0 == nil { schedule.dismissDetail() } }
        )) { detail in
            EventDetailSheet(detail: detail)
        }
    }
}
