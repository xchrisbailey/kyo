import SwiftUI
import WatchKit

struct WatchTodayView: View {
    // Owned by `WatchAppModel`, so a background launch can apply snapshots without this view.
    @ObservedObject private var projectsPreference = WatchAppModel.shared.projectsPreference
    @ObservedObject private var taskList = WatchAppModel.shared.taskList
    @ObservedObject private var habitList = WatchAppModel.shared.habitList
    @ObservedObject private var memoList = WatchAppModel.shared.memoList
    /// Which sections are collapsed, kept on the watch and separate from the phone's.
    @StateObject private var sections = CollapsedSectionsSelection.make()
    @State private var activeSheet: WatchPreviewSheet?
    /// Made once the memo list exists, which is where the outbox a recording is saved to lives.
    @State private var recordingSession: VoiceRecordingSession?
    @State private var isRecording = false
    // Quick capture (the Record memo control and complications) asks this router to open the recorder.
    @ObservedObject private var quickCapture = QuickCaptureRouter.shared
    /// Set while a sheet that has to close first is dismissing, so the recorder opens once it's gone.
    @State private var recordAfterSheetDismissal = false
    @State private var dayBoundaryRefreshToken = 0
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 0) {
                // A `List` rather than a `ScrollView` because `.swipeActions` only works on list
                // rows. Everything except the task rows is a single plain row, styled to look
                // the same as the old `VStack`. watchOS has no `listRowSpacing` or separator
                // control, so the minimum row height is dropped and `WatchTaskRowBackground`
                // bleeds into the small gap between rows to keep the section one joined card.
                List {
                    WatchTodayHeader(date: taskList.currentDate)
                        .listRow(top: 8, bottom: 8)
                    WatchTodaySummary(
                        completedTasks: taskList.completedCount,
                        taskCount: taskList.taskCount,
                        doneHabits: habitList.doneCount,
                        habitCount: habitList.todayCount
                    )
                    .listRow()

                    WatchTaskSection(
                        tasks: taskList.tasksSection(projectsEnabled: projectsPreference.isEnabled),
                        sections: sections,
                        onToggle: toggleTask,
                        onEdit: editTask,
                        onDelete: deleteTask
                    )
                    WatchProjectSection(
                        projects: taskList.projectSections(projectsEnabled: projectsPreference.isEnabled),
                        tasks: taskList.tasks,
                        sections: sections,
                        onToggle: toggleTask,
                        onEdit: editTask,
                        onDelete: deleteTask
                    )

                    WatchHabitSection(
                        habits: habitList.todayHabits,
                        doneCount: habitList.doneCount,
                        todayCount: habitList.todayCount,
                        emptyMessage: habitEmptyMessage,
                        sections: sections,
                        onToggle: toggleHabit
                    )
                    WatchMemoSection(
                        memos: memoList.listedMemos,
                        hasSynced: memoList.hasSynced,
                        canRecord: recordingSession != nil,
                        sections: sections,
                        onRecord: { isRecording = true }
                    )
                    // The memo rows end flush, so this keeps the list's bottom margin.
                    Color.clear
                        .frame(height: 12)
                        .accessibilityHidden(true)
                        .listRow()
                }
                .listStyle(.plain)
                .environment(\.defaultMinListRowHeight, 1)
                .scrollContentBackground(.hidden)
                .scrollIndicators(.hidden)
                .frame(height: max(0, geometry.size.height - 54), alignment: .top)

                WatchActionBar(openAdd: { activeSheet = .add })
            }
            .frame(width: geometry.size.width, height: geometry.size.height, alignment: .top)
        }
        .ignoresSafeArea(edges: .top)
        .sheet(item: $activeSheet, onDismiss: openRecorderAfterSheetDismissal) { sheet in
            switch sheet {
            case .add:
                WatchTaskTextSheet(
                    title: "Add a task",
                    placeholder: "New task",
                    initialText: "",
                    buttonLabel: "Add",
                    buttonHint: "Saves this task to today's list",
                    save: { text in _ = taskList.addTask(text: text) }
                )
            case .edit(let task):
                WatchTaskTextSheet(
                    title: "Edit task",
                    placeholder: "Task",
                    initialText: task.text,
                    buttonLabel: "Save",
                    buttonHint: "Saves your changes to this task",
                    save: { text in _ = taskList.editTask(id: task.id, text: text) }
                )
            }
        }
        .sheet(isPresented: $isRecording) {
            if let recordingSession {
                WatchRecorderView(session: recordingSession) { isRecording = false }
            }
        }
        .task {
            // Once per launch: a recording a quit or crash cut short goes into the outbox.
            guard recordingSession == nil, let outbox = memoList.outbox else { return }
            let model = WatchAppModel.shared
            let recorder = AudioRecorderSelection.make {
                WatchAudioRecorder(directory: model.isolatedRecordingDirectory ?? WatchAudioRecorder.defaultDirectory)
            }
            let session = VoiceRecordingSession(recorder: recorder, memos: outbox, userDefaults: model.recordingDefaults)
            session.recoverInterruptedRecordings()
            recordingSession = session
        }
        .onChange(of: captureSurface, initial: true) { _, surface in
            quickCapture.report(surface: surface)
        }
        .onChange(of: quickCapture.pending, initial: true) { _, _ in applyPendingCapture() }
        // A request from a cold launch waits for the recording session, made in the task above.
        .onChange(of: recordingSession == nil) { _, _ in applyPendingCapture() }
        .task(id: dayBoundaryRefreshToken) {
            await taskList.refreshAtEachDayBoundary()
        }
        .task(id: dayBoundaryRefreshToken) {
            await habitList.refreshAtEachDayBoundary()
        }
        .task(id: dayBoundaryRefreshToken) {
            await memoList.refreshAtEachDayBoundary()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                taskList.refreshForCurrentDay()
                habitList.refreshForCurrentDay()
                memoList.refreshForCurrentDay()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSSystemTimeZoneDidChange)) { _ in
            taskList.refreshForCurrentDay()
            habitList.refreshForCurrentDay()
            memoList.refreshForCurrentDay()
            dayBoundaryRefreshToken += 1
        }
        .onReceive(NotificationCenter.default.publisher(for: .NSSystemClockDidChange)) { _ in
            taskList.refreshForCurrentDay()
            habitList.refreshForCurrentDay()
            memoList.refreshForCurrentDay()
            dayBoundaryRefreshToken += 1
        }
    }

    private func toggleTask(_ task: DailyTask) {
        taskList.toggleTask(id: task.id)
    }

    private func editTask(_ task: DailyTask) {
        activeSheet = .edit(task)
    }

    private func deleteTask(_ task: DailyTask) {
        taskList.deleteTask(id: task.id)
    }

    /// Checks the habit off or unchecks it, with a success haptic only on checking off.
    private func toggleHabit(_ entry: TodayHabit) {
        let wasCheckedOff = entry.isCheckedOffToday
        guard habitList.toggleCheckOff(id: entry.habit.id) != nil, !wasCheckedOff else { return }
        WKInterfaceDevice.current().play(.success)
    }

    /// What quick capture needs to know is showing over Today.
    private var captureSurface: QuickCaptureRouter.Surface {
        if isRecording { return .recorder }
        return activeSheet == nil ? .none : .otherSheet
    }

    /// Applies **Record memo**: opens the recorder and starts recording, or brings forward the
    /// recording in progress. An open sheet closes first, and the recorder opens once it has
    /// finished dismissing, because a second modal can't present over it.
    private func applyPendingCapture() {
        guard let request = quickCapture.pending, recordingSession != nil else { return }
        quickCapture.markApplied(request)
        let command = request.command
        // The Watch only records, so the target is always the recorder.
        guard command.target == .recorder, command.startsNew else { return }
        if command.closesOpenSheets, activeSheet != nil {
            recordAfterSheetDismissal = true
            activeSheet = nil
        } else {
            isRecording = true
        }
    }

    private func openRecorderAfterSheetDismissal() {
        guard recordAfterSheetDismissal else { return }
        recordAfterSheetDismissal = false
        isRecording = true
    }

    private var habitEmptyMessage: String {
        if !habitList.hasSynced { return "Open Kyo on iPhone to sync habits" }
        if habitList.habits.isEmpty { return "No habits yet. Add them on iPhone." }
        return "Nothing due today"
    }
}

#Preview {
    WatchTodayView()
}
