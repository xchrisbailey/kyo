import SwiftData
import SwiftUI
import UIKit

struct TodayView: View {
    /// Built when first read, so a new TodayView value made while the view is on screen builds nothing.
    @State private var taskListHolder: BuiltOnce<TaskListStore>
    private var taskList: TaskListStore { taskListHolder.value }
    @State private var projectsPreference: ProjectsPreferenceStore
    /// Built when first read, so a new TodayView value made while the view is on screen builds nothing.
    @State private var projectsHolder: BuiltOnce<ProjectListStore>
    private var projects: ProjectListStore { projectsHolder.value }
    /// Built when first read, so a new TodayView value made while the view is on screen builds nothing.
    @State private var habitListHolder: BuiltOnce<HabitListStore>
    private var habitList: HabitListStore { habitListHolder.value }
    /// Built when first read, so a new TodayView value made while the view is on screen builds nothing.
    @State private var memoStoreHolder: BuiltOnce<MemoStore>
    private var memoStore: MemoStore { memoStoreHolder.value }
    /// Built when first read, so a new TodayView value made while the view is on screen builds nothing.
    @State private var scheduleHolder: BuiltOnce<ScheduleStore>
    private var schedule: ScheduleStore { scheduleHolder.value }
    /// Which sections are collapsed, kept on this device. Its initial value is evaluated once.
    @State private var sections = CollapsedSectionsSelection.make()
    private let languageModel: any OnDeviceLanguageModel
    /// Where **Record memo** and **Write memo** (controls, Siri, Shortcuts) land.
    private let quickCapture: QuickCaptureRouter
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @State private var activeSheet: TodayPreviewSheet?
    @State private var sheetAfterDismissal: TodayPreviewSheet?
    /// Which tab is selected. Kyo always launches into Today.
    @State private var mainView: MainView = .today
    /// Built when first read, so a new TodayView value made while the view is on screen builds nothing.
    @State private var monthHolder: BuiltOnce<MonthModel>
    private var month: MonthModel { monthHolder.value }
    /// Created when Today first appears, once the memo store exists.
    @State private var voiceRecording: VoiceRecordingSession?
    @State private var isShowingRecorder = false
    /// Whether the compose sheet holds text or a photo, which quick capture mustn't throw away.
    @State private var composeHasDraft = false
    @State private var projectCaptureSurface: QuickCaptureRouter.Surface?
    /// The capture quick capture opens once the sheet it closed has finished dismissing.
    @State private var captureAfterSheetDismissal: QuickCaptureRouter.Target?
    @State private var voiceMemoPendingDelete: UUID?
    @State private var isShowingTaskDraft = false
    @State private var taskDraft = ""
    @State private var taskDraftProjectID: UUID?
    /// Set when + → Task brings back a draft that was hidden by collapsing Tasks, so the row scrolls
    /// into view and takes focus once it's on screen again.
    @State private var revealTaskDraftWhenShown = false
    @State private var dayBoundaryRefreshToken = 0
    @FocusState private var isTaskDraftFocused: Bool

    init(modelContainer: ModelContainer, quickCapture: QuickCaptureRouter = .shared) {
        self.quickCapture = quickCapture
        // UI tests launch with an in-memory store, which also means no sync, so they don't race
        // real WatchConnectivity delivery.
        let isInMemory = KyoModelContainer.isInMemoryRequested
        let sync: TaskListSync? = isInMemory ? nil : .publish(to: WatchConnectivityTaskTransport.shared)
        // Built on first use, once, so a new TodayView value made while the view is on screen builds
        // nothing. Its init registers with the transport and publishes a snapshot (ADR 0001, 0002).
        lazy var taskList = TaskListStore(modelContainer: modelContainer, sync: sync)
        taskListHolder = BuiltOnce { taskList }
        // State has no autoclosure, so this runs for every TodayView value; the selection hands each
        // one the store it built first, and Month reads that same store.
        lazy var preference = ProjectsPreferenceSelection.make(modelContainer: modelContainer)
        _projectsPreference = State(initialValue: preference)
        let habitSync: HabitListSync? = isInMemory ? nil : .publish(to: WatchConnectivityTaskTransport.shared)
        // Built on first use, once, so a new TodayView value made while the view is on screen builds
        // nothing. Its init registers with the transport and publishes a snapshot (ADR 0003).
        lazy var habits = HabitListStore(modelContainer: modelContainer, sync: habitSync)
        habitListHolder = BuiltOnce { habits }
        // The Simulator can't transcribe, and UI tests shouldn't touch the speech model.
        let transcriber: any VoiceTranscriber = isInMemory ? NoTranscriber() : SpeechVoiceTranscriber(support: .shared)
        // UI tests have no Apple Intelligence, so Memo → Task takes its manual path and a Voice
        // memo keeps its "Voice memo" title.
        let languageModel: any OnDeviceLanguageModel = isInMemory ? NoLanguageModel() : FoundationOnDeviceLanguageModel()
        // Built on first use, once, so a new TodayView value made while the view is on screen builds
        // nothing. Its init registers for memo sync and Watch recordings (ADR 0005).
        lazy var memoStore = MemoStore(
            modelContainer: modelContainer, transcriber: transcriber, languageModel: languageModel,
            memoSync: isInMemory ? nil : WatchConnectivityTaskTransport.shared,
            watchRecordings: isInMemory ? nil : WatchConnectivityTaskTransport.shared
        )
        memoStoreHolder = BuiltOnce { memoStore }
        // Built on first use, once, with the task list and memo store this view keeps.
        projectsHolder = BuiltOnce { ProjectListStore(modelContainer: modelContainer, taskList: taskList, memoStore: memoStore) }
        // UI tests pick a fake calendar service; the live one never prompts until Connect is tapped.
        // Built on first use, once, because Month reads events through it as well.
        lazy var schedule = CalendarServiceSelection.makeScheduleStore()
        scheduleHolder = BuiltOnce { schedule }
        monthHolder = BuiltOnce {
            MonthModel(sources: [
                TaskMonthContent(taskList: taskList, projectsPreference: preference),
                MemoMonthContent(store: memoStore),
                HabitMonthContent(habits: habits),
                EventMonthContent(schedule: schedule, calendar: .current),
            ])
        }
        self.languageModel = languageModel
    }

    var body: some View {
        // The system tab view, not a custom bar, so iOS lays it out for the space it has: a Liquid
        // Glass tab bar on a compact iPhone and on iPhone Duo's outer display, and a sidebar on iPad
        // and on iPhone Duo's inner display.
        TabView(selection: $mainView) {
            Tab("Today", systemImage: "sun.max", value: MainView.today) {
                todayTab
            }
            .accessibilityIdentifier("main-view-today")

            Tab("Month", systemImage: "calendar", value: MainView.month) {
                MonthTab(
                    month: month,
                    schedule: schedule,
                    selection: mainView,
                    addItemButton: addItemButton,
                    openSettings: { activeSheet = .settings },
                    openMemo: { activeSheet = .memo($0) }
                )
            }
            .accessibilityIdentifier("main-view-month")
        }
        .tabViewStyle(.sidebarAdaptable)
        // Where there's room for one, the tabs open in the sidebar rather than a bar along the top.
        .defaultAdaptableTabBarPlacement(.sidebar)
        // On iPhone Duo's outer display the tab bar stays a Liquid Glass bar along the bottom rather than
        // moving to the side, where it leaves a narrow column of empty space beside Today and Month.
        .horizontalBars()
        // Switching to Month always opens on the current month.
        .onChange(of: mainView) { _, view in
            if view == .month { month.showCurrentMonth() }
        }
        .sheet(item: $activeSheet, onDismiss: openCaptureAfterSheetDismissal) { sheet in
            switch sheet {
            case .settings:
                SettingsSheet(schedule: schedule, themes: .shared, palette: .shared, projectsPreference: projectsPreference, onOpenProjects: {
                    sheetAfterDismissal = .allProjects
                    activeSheet = nil
                })
            case .habitForm:
                HabitFormSheet(onSave: { name, schedule in habitList.addHabit(name: name, schedule: schedule) != nil })
            case .composeMemo:
                WrittenMemoComposeSheet(
                    projects: projects.projects,
                    onSave: { text, photos, projectID in memoStore.addWrittenMemo(text: text, photos: photos, projectID: projectID) },
                    onDraftChange: { composeHasDraft = $0 }
                )
            case .memo(let id):
                if let memo = memoStore.memo(id: id) {
                    MemoCardSheet(memo: memo, store: memoStore, languageModel: languageModel, taskList: taskList, projects: projects.projects)
                }
            case .later:
                LaterSheet(taskList: taskList, languageModel: languageModel)
            case .scheduleTaskDraft:
                TaskSchedulingSheet(languageModel: languageModel, onConfirm: { date in
                    guard createTaskDraft(plannedFor: date) else { return false }
                    abandonTaskDraft()
                    return true
                })
            case .scheduleTask(let id):
                TaskSchedulingSheet(languageModel: languageModel, onConfirm: { taskList.deferTask(id: id, to: $0) != nil })
            case .allProjects:
                ProjectsSheet(projects: projects, sections: sections, languageModel: languageModel,
                    voiceRecording: voiceRecording, onCaptureSurfaceChange: { projectCaptureSurface = $0 })
            case .project(let id):
                NavigationStack {
                    ProjectDetailView(projectID: id, projects: projects, taskList: taskList,
                        languageModel: languageModel, voiceRecording: voiceRecording,
                        onCaptureSurfaceChange: { projectCaptureSurface = $0 }, sections: sections,
                        onDone: { activeSheet = nil })
                }
            case .addProjectTask(let id):
                ProjectTextForm(title: "Add task", field: "Task", identifier: "project-task") {
                    projects.addTaskForToday(text: $0, to: id) != nil
                }
            case .newProject:
                ProjectsSheet(projects: projects, sections: sections, startCreating: true,
                    languageModel: languageModel, voiceRecording: voiceRecording,
                    onCaptureSurfaceChange: { projectCaptureSurface = $0 })
            case .allHabits:
                HabitsSheet(habitList: habitList)
            case .allMemos:
                MemosSheet(memoStore: memoStore, languageModel: languageModel, taskList: taskList, projects: projects.projects)
            case .editHabit(let id):
                if let habit = habitList.habits.first(where: { $0.id == id }) {
                    HabitFormSheet(
                        habit: habit,
                        onSave: { name, schedule in habitList.editHabit(id: id, name: name, schedule: schedule) != nil },
                        onDelete: { habitList.deleteHabit(id: id) }
                    )
                }
            }
        }
        .fullScreenCover(isPresented: $isShowingRecorder) {
            if let voiceRecording {
                VoiceRecorderView(session: voiceRecording, projects: projects.projects, onFinish: { isShowingRecorder = false })
            }
        }
        .confirmationDialog(
            "Delete this voice memo?",
            isPresented: Binding(
                get: { voiceMemoPendingDelete != nil },
                set: { if !$0 { voiceMemoPendingDelete = nil } }
            ),
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                if let id = voiceMemoPendingDelete { _ = memoStore.deleteMemo(id: id) }
                voiceMemoPendingDelete = nil
            }
        } message: {
            Text("Its audio and transcript are removed. This can't be undone.")
        }
        .onDisappear(perform: abandonTaskDraft)
        .onChange(of: sections.isCollapsed(.tasks)) { _, isCollapsed in
            // A hidden field mustn't keep the keyboard up. The draft text stays.
            if isCollapsed { isTaskDraftFocused = false }
        }
        .environment(\.projectsEnabled, projectsPreference.isEnabled)
        .onChange(of: projectsPreference.isEnabled) { _, _ in
            dismissDisabledProjectNavigation()
        }
        .onChange(of: projectCaptureSurface) { _, _ in
            dismissDisabledProjectNavigation()
        }
        .task {
            // Once per launch: a recording a quit or crash cut short becomes a Voice memo.
            guard voiceRecording == nil else { return }
            let live: any LiveTranscribing = KyoModelContainer.isInMemoryRequested ? NoLiveTranscriber() : LiveSpeechTranscriber(support: .shared)
            let recorder = AudioRecorderSelection.make {
                let device = DeviceAudioRecorder()
                device.beforeDeactivation = { await live.waitUntilStopped() }
                return device
            }
            let session = VoiceRecordingSession(recorder: recorder, memos: memoStore, live: live,
                userDefaults: RecordingMemoContextSelection.defaults())
            session.recoverInterruptedRecordings()
            voiceRecording = session
        }
        .onChange(of: captureSurface, initial: true) { _, surface in
            quickCapture.report(surface: surface)
        }
        // A request can wait for the recorder's session, which is made as Today first appears.
        .onChange(of: quickCapture.pending, initial: true) { _, _ in applyPendingCapture() }
        .onChange(of: voiceRecording != nil) { _, _ in applyPendingCapture() }
        .task(id: dayBoundaryRefreshToken) {
            await taskList.refreshAtEachDayBoundary()
        }
        .task(id: dayBoundaryRefreshToken) {
            await habitList.refreshAtEachDayBoundary()
        }
        .task(id: dayBoundaryRefreshToken) {
            await memoStore.refreshAtEachDayBoundary()
        }
        // Also covers a day rollover, a time zone change and a clock change, which bump the token.
        .task(id: dayBoundaryRefreshToken) {
            await schedule.refreshAtEachDayBoundary()
        }
        .task(id: dayBoundaryRefreshToken) {
            await month.refreshAtEachDayBoundary()
        }
        .task {
            await schedule.observeChanges()
        }
        // Now and the compact set move at each event's start and end; a changed event list reschedules.
        .task(id: schedule.events) {
            await schedule.advanceAtEventBoundaries()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                projectsPreference.refresh()
                taskList.refreshForCurrentDay()
                habitList.refreshForCurrentDay()
                memoStore.refreshForCurrentDay()
                month.refresh()
                Task { await schedule.refresh() }
                // The speech model may have been installed while Kyo was in the background.
                memoStore.retryTranscriptionsWaitingForModel()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
            taskList.refreshForCurrentDay()
            habitList.refreshForCurrentDay()
            memoStore.refreshForCurrentDay()
            dayBoundaryRefreshToken += 1
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange)) { _ in
            taskList.refreshForCurrentDay()
            habitList.refreshForCurrentDay()
            memoStore.refreshForCurrentDay()
            dayBoundaryRefreshToken += 1
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSSystemClockDidChange)) { _ in
            taskList.refreshForCurrentDay()
            habitList.refreshForCurrentDay()
            memoStore.refreshForCurrentDay()
            dayBoundaryRefreshToken += 1
        }
    }

    /// Today's sections in their own scroll view.
    private var todayTab: some View {
        MainScroll(
            tab: .today,
            selection: mainView,
            addItemButton: addItemButton,
            horizontalSizeClass: horizontalSizeClass,
            isShowingTaskDraft: isShowingTaskDraft,
            takeTaskDraftReveal: {
                guard revealTaskDraftWhenShown, isShowingTaskDraft else { return false }
                revealTaskDraftWhenShown = false
                isTaskDraftFocused = true
                return true
            }
        ) { scrollProxy, twoColumns in
            todaySections(scrollProxy: scrollProxy, twoColumns: twoColumns)
        }
    }

    private var addItemButton: AddItemButton {
        AddItemButton(
            addTask: beginTaskDraft,
            addHabit: { activeSheet = .habitForm },
            addWrittenMemo: { activeSheet = .composeMemo },
            addVoiceMemo: { isShowingRecorder = true }
        )
    }

    /// Everything Today shows in the scroll view. It stays a view of the same stores whether or not Month has
    /// taken its place for a while, so nothing here is recreated by switching. Where there's room, such
    /// as iPhone Duo's inner display or iPad, the sections sit in two columns under the header: what's
    /// planned for today on the left, habits and memos on the right.
    @ViewBuilder
    private func todaySections(scrollProxy: ScrollViewProxy, twoColumns: Bool) -> some View {
        TodayHeader(currentDate: taskList.currentDate, openSettings: { activeSheet = .settings })
        TodaySummary(
            tasksDone: taskList.completedCount, taskCount: taskList.taskCount,
            habitsDone: habitList.doneCount, habitCount: habitList.todayCount
        )
        if twoColumns {
            HStack(alignment: .top, spacing: 28) {
                VStack(alignment: .leading, spacing: 0) {
                    todayPlanSections(scrollProxy: scrollProxy)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                VStack(alignment: .leading, spacing: 0) {
                    todayRoutineSections
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        } else {
            todayPlanSections(scrollProxy: scrollProxy)
            todayRoutineSections
        }
    }

    /// Schedule, Tasks and Projects: what's planned for today.
    @ViewBuilder
    private func todayPlanSections(scrollProxy: ScrollViewProxy) -> some View {
        TodayScheduleSection(schedule: schedule, sections: sections)
        TodayTasksSection(
            taskList: taskList,
            sections: sections,
            projectsEnabled: projectsPreference.isEnabled,
            projects: projects.projects,
            scrollProxy: scrollProxy,
            isShowingTaskDraft: isShowingTaskDraft,
            taskDraft: $taskDraft,
            taskDraftProjectID: $taskDraftProjectID,
            revealTaskDraftWhenShown: $revealTaskDraftWhenShown,
            isTaskDraftFocused: $isTaskDraftFocused,
            openLater: { activeSheet = .later },
            doLater: { activeSheet = .scheduleTask($0) },
            saveTaskDraft: saveTaskDraft,
            scheduleTaskDraft: {
                isTaskDraftFocused = false
                activeSheet = .scheduleTaskDraft
            },
            cancelTaskDraft: abandonTaskDraft
        )
        TodayProjectsSection(
            taskList: taskList,
            projects: projects,
            sections: sections,
            projectsEnabled: projectsPreference.isEnabled,
            openAllProjects: { activeSheet = .allProjects },
            openProject: { activeSheet = .project($0) },
            addProjectTask: { activeSheet = .addProjectTask($0) },
            doLater: { activeSheet = .scheduleTask($0) }
        )
    }

    /// Habits and Memos.
    @ViewBuilder
    private var todayRoutineSections: some View {
        TodayHabitsSection(
            habitList: habitList,
            sections: sections,
            openAllHabits: { activeSheet = .allHabits },
            editHabit: { activeSheet = .editHabit($0) }
        )
        TodayMemosSection(
            memoStore: memoStore,
            sections: sections,
            openAllMemos: { activeSheet = .allMemos },
            openMemo: { activeSheet = .memo($0) },
            deleteMemo: requestDelete
        )
    }

    /// Let a capture already in progress finish with its retained assignment before closing its
    /// project route. Hiding organization must not discard a written draft or stop a recording.
    private func dismissDisabledProjectNavigation() {
        guard !projectsPreference.isEnabled, projectCaptureSurface == nil else { return }
        switch activeSheet {
        case .allProjects, .project, .newProject: activeSheet = nil
        // This sheet is the capture itself. Keep its draft and original assignment until Save or Cancel.
        case .addProjectTask: break
        default: break
        }
    }

    /// What quick capture needs to know is showing over Today.
    private var captureSurface: QuickCaptureRouter.Surface {
        if let projectCaptureSurface { return projectCaptureSurface }
        if isShowingRecorder { return .recorder }
        switch activeSheet {
        case nil: return .none
        case .composeMemo: return .compose(hasUnsavedDraft: composeHasDraft)
        default: return .otherSheet
        }
    }

    /// Applies **Record memo** or **Write memo**: opens the capture, or brings forward the one in
    /// progress. Any open sheet closes first (a memo card's player stops as it goes), and the
    /// capture opens once it has finished dismissing, because a second modal can't present over it.
    private func applyPendingCapture() {
        guard let request = quickCapture.pending, voiceRecording != nil else { return }
        quickCapture.markApplied(request)
        let command = request.command
        guard command.startsNew else { return }
        if command.closesOpenSheets, activeSheet != nil {
            captureAfterSheetDismissal = command.target
            activeSheet = nil
        } else {
            open(command.target)
        }
    }

    private func open(_ target: QuickCaptureRouter.Target) {
        switch target {
        case .recorder: isShowingRecorder = true
        case .compose: activeSheet = .composeMemo
        }
    }

    private func openCaptureAfterSheetDismissal() {
        projectCaptureSurface = nil
        composeHasDraft = false
        if let sheet = sheetAfterDismissal {
            sheetAfterDismissal = nil
            if projectsPreference.isEnabled { activeSheet = sheet }
            return
        }
        guard let target = captureAfterSheetDismissal else { return }
        captureAfterSheetDismissal = nil
        open(target)
    }

    private func beginTaskDraft() {
        let draftWasHidden = isShowingTaskDraft && sections.isCollapsed(.tasks)
        // Today's field is built again as it comes back from Month, so it takes focus once it's on screen.
        let comingFromMonth = mainView == .month
        mainView = .today
        sections.startTaskDraft()
        if !isShowingTaskDraft {
            taskDraft = ""
            taskDraftProjectID = nil
            isShowingTaskDraft = true
        } else if draftWasHidden {
            revealTaskDraftWhenShown = true
        }
        if comingFromMonth { revealTaskDraftWhenShown = true }
        isTaskDraftFocused = true
    }

    /// Voice memos confirm before they're deleted; Written memos go straight away.
    private func requestDelete(of memo: Memo) {
        if memo.kind == .voice {
            voiceMemoPendingDelete = memo.id
        } else {
            _ = memoStore.deleteMemo(id: memo.id)
        }
    }

    private func saveTaskDraft() {
        guard createTaskDraft() else { return }
        abandonTaskDraft()
    }

    private func createTaskDraft(plannedFor date: Date? = nil) -> Bool {
        if let taskDraftProjectID {
            return taskList.addTask(text: taskDraft, projectID: taskDraftProjectID, plannedFor: date ?? .now) != nil
        }
        if let date { return taskList.addTask(text: taskDraft, plannedFor: date) != nil }
        return taskList.addTask(text: taskDraft) != nil
    }

    private func abandonTaskDraft() {
        isTaskDraftFocused = false
        isShowingTaskDraft = false
        revealTaskDraftWhenShown = false
        taskDraft = ""
        taskDraftProjectID = nil
    }
}

#Preview {
    if let container = try? KyoModelContainer.make(inMemory: true) {
        TodayView(modelContainer: container)
    }
}
