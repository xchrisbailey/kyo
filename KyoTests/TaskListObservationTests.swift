import Combine
import SwiftData
import XCTest

/// When the task list and the scheduling draft are built and what they report, as their views and
/// Month rely on.
@MainActor
final class TaskListObservationTests: XCTestCase {
    /// Counts what a phone store does to the Watch Connectivity transport as it's built.
    private final class CountingTransport: TaskSnapshotTransport {
        private(set) var publishes = 0
        private(set) var commandHandlers = 0

        func publish(_ snapshot: TaskListSnapshot) { publishes += 1 }
        func setSnapshotHandler(_ handler: @escaping @MainActor (TaskListSnapshot) -> Void) {}
        func send(_ command: TaskCommand) {}
        func setCommandHandler(_ handler: @escaping @MainActor (TaskCommand) -> Void) { commandHandlers += 1 }
    }

    /// The state `TodayView.init` makes, which SwiftUI may make again while the view is on screen.
    private struct TodayState {
        let taskList: BuiltOnce<TaskListStore>
        let projects: BuiltOnce<ProjectListStore>
        let month: BuiltOnce<MonthModel>
    }

    private func makeTodayState(container: ModelContainer, transport: CountingTransport) -> TodayState {
        lazy var taskList = TaskListStore(modelContainer: container, sync: .publish(to: transport))
        return TodayState(
            taskList: BuiltOnce { taskList },
            projects: BuiltOnce { ProjectListStore(modelContainer: container, taskList: taskList) },
            month: BuiltOnce { MonthModel(sources: [TaskMonthContent(taskList: taskList)]) }
        )
    }

    /// The store registers with the transport and publishes a snapshot as it's built (ADR 0001,
    /// 0002), so Today, its projects and Month share one, and a re-run initializer builds none.
    func testTodayBuildsOneTaskListThatRegistersAndPublishesOnce() throws {
        let container = try KyoModelContainer.make(inMemory: true)
        let transport = CountingTransport()
        let kept = makeTodayState(container: container, transport: transport)

        let taskList = kept.taskList.value
        let projects = kept.projects.value
        _ = kept.month.value
        _ = makeTodayState(container: container, transport: transport)

        XCTAssertTrue(projects.taskList === taskList)
        XCTAssertEqual(transport.commandHandlers, 1)
        XCTAssertEqual(transport.publishes, 1)
    }

    /// Month refreshes once per refresh of the list, as it did when the list was published, even
    /// when Today's tasks come out equal.
    func testEachRefreshIsOneMonthChangeEvenWhenTodayIsUnchanged() throws {
        let list = TaskListStore(modelContainer: try KyoModelContainer.make(inMemory: true))
        _ = try XCTUnwrap(list.addTask(text: "Call"))
        let content = TaskMonthContent(taskList: list)
        var changes = 0
        let subscription = content.changes.sink { changes += 1 }
        defer { subscription.cancel() }

        list.refreshForCurrentDay()
        list.refreshForCurrentDay()

        XCTAssertEqual(changes, 2)
    }

    /// Month is told of a renamed project once the new name is stored, so its rows already carry it.
    func testARenamedProjectIsShownByTheChangeThatReportsIt() throws {
        let calendar = Calendar(identifier: .gregorian)
        let today = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 10, day: 6)))
        let friday = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 10, day: 9)))
        let container = try KyoModelContainer.make(inMemory: true)
        let list = TaskListStore(modelContainer: container, now: { today }, calendar: calendar)
        let projects = ProjectListStore(modelContainer: container, taskList: list)
        let project = try XCTUnwrap(projects.createProject(name: "Kyo"))
        _ = try XCTUnwrap(projects.addTask(text: "Widgets", to: project.id, plannedFor: friday))
        let content = TaskMonthContent(taskList: list)
        var namesAtEachChange: [String?] = []
        let subscription = content.changes.sink {
            namesAtEachChange.append(content.content(on: [friday], calendar: calendar)[friday]?.rows.first?.projectName)
        }
        defer { subscription.cancel() }

        _ = projects.renameProject(id: project.id, name: "Build Kyo")

        XCTAssertEqual(namesAtEachChange.first, "Build Kyo")
        XCTAssertTrue(namesAtEachChange.allSatisfy { $0 == "Build Kyo" })
    }

    /// A described day makes the draft wait for interpretation; choosing the day already proposed
    /// still makes it a valid choice, and the view showing Confirm hears of it.
    func testChoosingTheDayAlreadyProposedMakesItAValidChoiceAgain() throws {
        let calendar = Calendar(identifier: .gregorian)
        let today = try XCTUnwrap(calendar.date(from: DateComponents(year: 2026, month: 10, day: 12)))
        let workflow = TaskSchedulingWorkflow(now: { today }, calendar: calendar)
        workflow.schedulingDescription = "Friday"
        XCTAssertFalse(workflow.canConfirm)
        let confirm = ObservationProbe.track { _ = workflow.canConfirm }

        workflow.chooseToday()

        XCTAssertEqual(workflow.proposedDate, today)
        XCTAssertTrue(workflow.canConfirm)
        XCTAssertTrue(confirm.hasFired)
    }

    /// Typing a description invalidates the proposed day once per edit, and a view reading Confirm hears of it.
    func testEditingTheDescriptionDisablesConfirm() throws {
        let workflow = TaskSchedulingWorkflow()
        let confirm = ObservationProbe.track { _ = workflow.canConfirm }

        workflow.schedulingDescription = "Friday"

        XCTAssertFalse(workflow.canConfirm)
        XCTAssertTrue(confirm.hasFired)
    }
}
