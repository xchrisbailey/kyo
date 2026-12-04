import SwiftUI

/// App appearance, optional Projects organization, and Schedule preferences.
struct SettingsSheet: View {
    @Bindable var schedule: ScheduleStore
    let themes: ThemeStore
    let palette: PalettePreferenceStore
    @Bindable var projectsPreference: ProjectsPreferenceStore
    var onOpenProjects: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ThemedListGroup("Appearance") {
                    ThemePicker(store: themes)
                    PalettePicker(store: palette)
                }

                ThemedListGroup("Projects") {
                    Toggle("Use Projects", isOn: $projectsPreference.useProjectsSwitch)
                    .accessibilityIdentifier("settings-projects-enabled")
                    if projectsPreference.isEnabled {
                        Button("All projects", action: onOpenProjects)
                            .accessibilityIdentifier("settings-all-projects")
                    }
                }

                ThemedListGroup("Schedule") {
                    Toggle("Show schedule", isOn: $schedule.showScheduleSwitch)
                    .accessibilityHint("Shows today's calendar events on Today")
                    NavigationLink {
                        ScheduleCalendarsView(schedule: schedule)
                    } label: {
                        Text("Calendars")
                    }
                    .disabled(!schedule.showsSchedule)
                    .accessibilityHint("Chooses which calendars the schedule shows")
                }
            }
            .listStyle(.insetGrouped)
            .themedListBackground()
            .themedNavigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("settings-done")
                }
            }
        }
    }
}
