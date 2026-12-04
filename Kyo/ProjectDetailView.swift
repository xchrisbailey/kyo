import SwiftUI

struct ProjectDetailView: View {
    @Environment(\.projectsEnabled) private var projectsEnabled
    let projectID: UUID
    @ObservedObject var projects: ProjectListStore
    @ObservedObject var taskList: TaskListStore
    let languageModel: any OnDeviceLanguageModel
    let voiceRecording: VoiceRecordingSession?
    let onCaptureSurfaceChange: (QuickCaptureRouter.Surface?) -> Void
    @ObservedObject var sections: CollapsedSections
    let onDone: () -> Void
    @State private var isWritingMemo = false
    @State private var isRecordingMemo = false
    @State private var openMemoID: UUID?
    @State private var isRenaming = false
    @State private var isAddingTask = false
    @State private var schedulingTask: DailyTask?

    private var isArchived: Bool { projects.projects.first { $0.id == projectID }?.isArchived == true }

    private var name: String { projects.projects.first { $0.id == projectID }?.name ?? "Project" }

    var body: some View {
        List {
            ProjectTaskGroups(projectID: projectID, projects: projects, taskList: taskList, sections: sections,
                isArchived: isArchived, onAddTask: { isAddingTask = true }, onDoLater: { schedulingTask = $0 })
            if let memoStore = projects.memoStore {
                ProjectMemosSection(projectID: projectID, projects: projects, store: memoStore,
                    onOpen: { openMemoID = $0 }, onWrite: { isWritingMemo = true },
                    onRecord: { isRecordingMemo = true })
            }
        }
        .themedListBackground()
        .opacity(projectsEnabled ? 1 : 0)
        .accessibilityHidden(!projectsEnabled)
        .themedNavigationTitle(projectsEnabled ? LocalizedStringKey(name) : "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ProjectDetailToolbar(projectsEnabled: projectsEnabled, isArchived: isArchived, onDone: onDone,
                onRestore: { projects.restoreProject(id: projectID) },
                onRename: { isRenaming = true },
                onArchive: { projects.archiveProject(id: projectID) })
        }
        .onChange(of: isAddingTask) { _, showing in
            onCaptureSurfaceChange(showing ? .otherSheet : nil)
        }
        .onChange(of: isWritingMemo) { _, showing in
            onCaptureSurfaceChange(showing ? .compose(hasUnsavedDraft: false) : nil)
        }
        .onChange(of: isRecordingMemo) { _, showing in
            onCaptureSurfaceChange(showing ? .recorder : nil)
        }
        .onDisappear {
            if !isWritingMemo && !isRecordingMemo && !isAddingTask { onCaptureSurfaceChange(nil) }
        }
        .sheet(isPresented: $isWritingMemo) {
            if let memoStore = projects.memoStore {
                WrittenMemoComposeSheet(projects: projects.projects, initialProjectID: projectID,
                    onSave: { text, photos, selected in
                        memoStore.addWrittenMemo(text: text, photos: photos, projectID: selected)
                    },
                    onDraftChange: { onCaptureSurfaceChange(.compose(hasUnsavedDraft: $0)) })
            }
        }
        .fullScreenCover(isPresented: $isRecordingMemo) {
            if let voiceRecording {
                VoiceRecorderView(session: voiceRecording, projects: projects.projects, initialProjectID: projectID,
                    onFinish: { isRecordingMemo = false })
            }
        }
        .sheet(isPresented: Binding(get: { openMemoID != nil }, set: { if !$0 { openMemoID = nil } })) {
            if let id = openMemoID, let memoStore = projects.memoStore {
                ProjectMemoDetail(id: id, projectID: projectID, store: memoStore, projects: projects, languageModel: languageModel)
            }
        }
        .sheet(isPresented: $isRenaming) {
            ProjectTextForm(title: "Rename project", field: "Project name", identifier: "project-name", text: name) {
                projects.renameProject(id: projectID, name: $0) != nil
            }
        }
        .sheet(item: $schedulingTask) { task in
            TaskSchedulingSheet(date: task.plannedOn?.date(in: .autoupdatingCurrent), languageModel: languageModel) {
                taskList.deferTask(id: task.id, to: $0) != nil
            }
        }
        .sheet(isPresented: $isAddingTask) {
            ProjectTaskCaptureSheet(languageModel: languageModel) { text, plannedFor in
                if let plannedFor {
                    return projects.addTask(text: text, to: projectID, plannedFor: plannedFor) != nil
                }
                return projects.addTask(text: text, to: projectID) != nil
            }
        }
    }
}
