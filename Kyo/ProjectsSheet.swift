import SwiftUI

struct ProjectsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var projects: ProjectListStore
    @ObservedObject var sections: CollapsedSections
    @State private var isCreating = false
    let languageModel: any OnDeviceLanguageModel
    let voiceRecording: VoiceRecordingSession?
    let onCaptureSurfaceChange: (QuickCaptureRouter.Surface?) -> Void

    init(
        projects: ProjectListStore,
        sections: CollapsedSections,
        startCreating: Bool = false,
        languageModel: any OnDeviceLanguageModel = NoLanguageModel(),
        voiceRecording: VoiceRecordingSession? = nil,
        onCaptureSurfaceChange: @escaping (QuickCaptureRouter.Surface?) -> Void = { _ in }
    ) {
        self.projects = projects
        self.sections = sections
        self.languageModel = languageModel
        self.voiceRecording = voiceRecording
        self.onCaptureSurfaceChange = onCaptureSurfaceChange
        _isCreating = State(initialValue: startCreating)
    }

    var body: some View {
        NavigationStack {
            List {
                ThemedListGroup("Active") {
                    ForEach(projects.activeProjects) { project in
                        projectLink(project)
                    }
                    Button("New project") { isCreating = true }
                        .accessibilityIdentifier("project-new")
                }
                if !projects.archivedProjects.isEmpty {
                    ThemedListGroup("Archived") {
                        ForEach(projects.archivedProjects) { project in
                            projectLink(project)
                        }
                    }
                }
            }
            .themedListBackground()
            .themedNavigationTitle("All projects")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .accessibilityIdentifier("projects-done")
                }
            }
            .sheet(isPresented: $isCreating) {
                ProjectTextForm(title: "New project", field: "Project name", identifier: "project-name") {
                    projects.createProject(name: $0) != nil
                }
            }
        }
    }

    private func projectLink(_ project: Project) -> some View {
        NavigationLink {
            ProjectDetailView(projectID: project.id, projects: projects, taskList: projects.taskList,
                languageModel: languageModel, voiceRecording: voiceRecording,
                onCaptureSurfaceChange: onCaptureSurfaceChange, sections: sections, onDone: { dismiss() })
        } label: {
            Text(project.name)
        }
        .accessibilityIdentifier("project-open-\(project.id.uuidString)")
    }
}
