import SwiftData
import XCTest

/// When the project list is built and what it reports, as Today and the project views rely on.
@MainActor
final class ProjectListObservationTests: XCTestCase {
    /// Counts what a phone task list does to the Watch Connectivity transport as it's built.
    private final class CountingTransport: TaskSnapshotTransport {
        private(set) var publishes = 0

        func publish(_ snapshot: TaskListSnapshot) { publishes += 1 }
        func setSnapshotHandler(_ handler: @escaping @MainActor (TaskListSnapshot) -> Void) {}
        func send(_ command: TaskCommand) {}
        func setCommandHandler(_ handler: @escaping @MainActor (TaskCommand) -> Void) {}
    }

    /// The state `TodayView.init` makes for projects, which SwiftUI may make again while the view is on screen.
    private struct TodayState {
        let taskList: BuiltOnce<TaskListStore>
        let memoStore: () -> MemoStore
        let projects: BuiltOnce<ProjectListStore>
    }

    private var memoStoreBuilds = 0

    private func makeTodayState(container: ModelContainer, transport: CountingTransport) -> TodayState {
        lazy var taskList = TaskListStore(modelContainer: container, sync: .publish(to: transport))
        lazy var memoStore: MemoStore = {
            memoStoreBuilds += 1
            return MemoStore(modelContainer: container)
        }()
        return TodayState(
            taskList: BuiltOnce { taskList },
            memoStore: { memoStore },
            projects: BuiltOnce { ProjectListStore(modelContainer: container, taskList: taskList, memoStore: memoStore) }
        )
    }

    /// Making Today's state builds nothing; the project list kept holds the very task list and memo
    /// store Today keeps, and a re-run initializer builds none of them.
    func testTodayBuildsOneProjectListHoldingItsTaskListAndMemoStore() throws {
        let container = try KyoModelContainer.make(inMemory: true)
        let transport = CountingTransport()
        let kept = makeTodayState(container: container, transport: transport)
        XCTAssertEqual(transport.publishes, 0)
        XCTAssertEqual(memoStoreBuilds, 0)

        let projects = kept.projects.value
        _ = makeTodayState(container: container, transport: transport)

        XCTAssertTrue(projects === kept.projects.value)
        XCTAssertTrue(projects.taskList === kept.taskList.value)
        XCTAssertTrue(projects.memoStore === kept.memoStore())
        XCTAssertEqual(transport.publishes, 1)
        XCTAssertEqual(memoStoreBuilds, 1)
    }

    /// A save that leaves the projects equal still reports a change, as it did when it was published.
    func testEverySaveReportsAChangeEvenWhenTheProjectsAreUnchanged() throws {
        let container = try KyoModelContainer.make(inMemory: true)
        let projects = ProjectListStore(modelContainer: container, taskList: TaskListStore(modelContainer: container))
        let project = try XCTUnwrap(projects.createProject(name: "Kyo"))
        let before = projects.projects
        let list = ObservationProbe.track { _ = projects.projects }

        _ = projects.renameProject(id: project.id, name: "Kyo")

        XCTAssertEqual(projects.projects, before)
        XCTAssertTrue(list.hasFired)
    }

    /// Archiving writes through the task list, so Today's project groups and the task views redraw.
    func testArchivingRedrawsTheProjectAndTaskViews() throws {
        let container = try KyoModelContainer.make(inMemory: true)
        let tasks = TaskListStore(modelContainer: container)
        let projects = ProjectListStore(modelContainer: container, taskList: tasks)
        let project = try XCTUnwrap(projects.createProject(name: "Kyo"))
        _ = try XCTUnwrap(projects.addTaskForToday(text: "Widgets", to: project.id))
        let todayGroups = ObservationProbe.track { _ = projects.todayProjects }
        let catalog = ObservationProbe.track { _ = tasks.projectCatalog }

        _ = projects.archiveProject(id: project.id)

        XCTAssertTrue(projects.todayProjects.isEmpty)
        XCTAssertTrue(todayGroups.hasFired)
        XCTAssertTrue(catalog.hasFired)
    }

    /// Moving a task between Today and its project reaches a view reading the project's tasks.
    func testDoTodayAndReturnRedrawTheProjectsTasks() throws {
        let container = try KyoModelContainer.make(inMemory: true)
        let projects = ProjectListStore(modelContainer: container, taskList: TaskListStore(modelContainer: container))
        let project = try XCTUnwrap(projects.createProject(name: "Kyo"))
        let task = try XCTUnwrap(projects.addTask(text: "Widgets", to: project.id))
        let today = ObservationProbe.track { _ = projects.todayTasks(in: project.id) }

        _ = try XCTUnwrap(projects.doToday(taskID: task.id))

        XCTAssertEqual(projects.todayTasks(in: project.id).map(\.id), [task.id])
        XCTAssertTrue(today.hasFired)
        let unscheduled = ObservationProbe.track { _ = projects.unscheduledTasks(in: project.id) }

        _ = try XCTUnwrap(projects.returnToProject(taskID: task.id))

        XCTAssertEqual(projects.unscheduledTasks(in: project.id).map(\.id), [task.id])
        XCTAssertTrue(unscheduled.hasFired)
    }
}
