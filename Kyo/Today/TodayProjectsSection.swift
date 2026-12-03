import SwiftUI

/// Projects with tasks for today, each a group that collapses on its own.
struct TodayProjectsSection: View {
    @ObservedObject var taskList: TaskListStore
    @ObservedObject var projects: ProjectListStore
    @ObservedObject var sections: CollapsedSections
    let projectsEnabled: Bool
    let openAllProjects: () -> Void
    let openProject: (UUID) -> Void
    let addProjectTask: (UUID) -> Void
    let doLater: (UUID) -> Void

    var body: some View {
        let visibleProjects = taskList.projectSections(projectsEnabled: projectsEnabled)
        if !visibleProjects.isEmpty {
            TodaySection(
                title: "Projects",
                note: "For today",
                collapsedSummary: "\(visibleProjects.count) projects",
                section: .projects,
                sections: sections,
                linkTitle: "All projects",
                linkHint: "Opens all projects",
                linkAction: openAllProjects
            ) {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(visibleProjects) { project in
                        TodayProjectGroup(
                            project: project,
                            taskList: taskList,
                            projects: projects,
                            sections: sections,
                            openProject: openProject,
                            addProjectTask: addProjectTask,
                            doLater: doLater
                        )
                    }
                }
            }
        }
    }
}
