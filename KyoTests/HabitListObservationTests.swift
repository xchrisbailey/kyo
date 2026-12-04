import Combine
import SwiftData
import XCTest

/// When the habit list is built and what it reports, as Today, the Habits sheet, Month and the
/// Watch rely on. September 2026: the 7th is a Monday.
@MainActor
final class HabitListObservationTests: XCTestCase {
    /// Counts what a phone store does to the Watch Connectivity transport as it's built.
    private final class CountingTransport: HabitSnapshotTransport {
        private(set) var publishes = 0
        private(set) var commandHandlers = 0

        func publish(_ snapshot: HabitListSnapshot) { publishes += 1 }
        func setHabitSnapshotHandler(_ handler: @escaping @MainActor (HabitListSnapshot) -> Void) {}
        func send(_ command: HabitCommand) {}
        func setHabitCommandHandler(_ handler: @escaping @MainActor (HabitCommand) -> Void) { commandHandlers += 1 }
    }

    private let calendar = Calendar(identifier: .gregorian)
    private var now = Date()

    override func setUp() {
        super.setUp()
        now = calendar.date(from: DateComponents(year: 2026, month: 9, day: 7, hour: 10))!
    }

    private func makeDefaults() throws -> UserDefaults {
        let suiteName = "HabitListObservationTests-\(UUID().uuidString)"
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suiteName))
        addTeardownBlock { defaults.removePersistentDomain(forName: suiteName) }
        return defaults
    }

    private func makePhone(sync: HabitListSync? = nil) throws -> HabitListStore {
        HabitListStore(
            userDefaults: try makeDefaults(), storageKey: "habits", modelContainer: try HabitStorage.makeContainer(),
            now: { self.now }, calendar: calendar, sync: sync
        )
    }

    private func makeWatch(_ transport: ControllableHabitTransport) throws -> HabitListStore {
        HabitListStore(
            userDefaults: try makeDefaults(), storageKey: "habits",
            now: { self.now }, calendar: calendar, sync: .mirror(from: transport)
        )
    }

    /// The state `TodayView.init` makes for habits, which SwiftUI may make again while the view is on screen.
    private struct TodayState {
        let habitList: BuiltOnce<HabitListStore>
        let month: BuiltOnce<MonthModel>
    }

    private func makeTodayState(container: ModelContainer, defaults: UserDefaults, transport: CountingTransport) -> TodayState {
        lazy var habits = HabitListStore(
            userDefaults: defaults, storageKey: "habits", modelContainer: container, sync: .publish(to: transport)
        )
        return TodayState(
            habitList: BuiltOnce { habits },
            month: BuiltOnce { MonthModel(sources: [HabitMonthContent(habits: habits)]) }
        )
    }

    /// The store registers with the transport and publishes a snapshot as it's built (ADR 0003),
    /// so Today and Month share one, and a re-run initializer builds none.
    func testTodayBuildsOneHabitListThatRegistersAndPublishesOnce() throws {
        let container = try HabitStorage.makeContainer()
        let defaults = try makeDefaults()
        let transport = CountingTransport()
        let kept = makeTodayState(container: container, defaults: defaults, transport: transport)

        _ = kept.habitList.value
        _ = kept.month.value
        _ = makeTodayState(container: container, defaults: defaults, transport: transport)

        XCTAssertEqual(transport.commandHandlers, 1)
        XCTAssertEqual(transport.publishes, 1)
    }

    /// Month is told of each assignment to the habits once they're stored, as it was when they
    /// were published, even a move that leaves the order as it was.
    func testEachHabitsChangeIsOneMonthChangeReadAfterItIsStored() throws {
        let list = try makePhone()
        let walk = try XCTUnwrap(list.addHabit(name: "Walk"))
        let content = HabitMonthContent(habits: list, calendar: calendar)
        var checkedAtEachChange: [Bool] = []
        let subscription = content.changes.sink {
            let kind = content.content(on: [self.now], calendar: self.calendar)[self.now]?.rows.first?.kind
            if case .habit(isChecked: true) = kind {
                checkedAtEachChange.append(true)
            } else {
                checkedAtEachChange.append(false)
            }
        }
        defer { subscription.cancel() }

        list.toggleCheckOff(id: walk.id)
        list.moveHabits(fromOffsets: [0], toOffset: 0)

        XCTAssertEqual(checkedAtEachChange, [true, true])
    }

    /// A Watch with no snapshot yet asks for the phone; the phone's first snapshot, even with no
    /// habits, replaces that with the empty state.
    func testTheFirstSnapshotMarksTheWatchSyncedEvenWithNoHabits() throws {
        let transport = ControllableHabitTransport()
        let watch = try makeWatch(transport)
        let synced = ObservedValues { watch.hasSynced }

        _ = try makePhone(sync: .publish(to: transport))

        XCTAssertEqual(synced.values, [false, true])
        XCTAssertTrue(watch.habits.isEmpty)
    }

    /// A Watch check-off shows at once from the outbox, and the phone's acknowledgement redraws the
    /// Watch with the check-off still in place, now from the snapshot.
    func testAWatchCheckOffAndItsAcknowledgementRedrawTheWatch() throws {
        let transport = ControllableHabitTransport()
        let phone = try makePhone(sync: .publish(to: transport))
        let walk = try XCTUnwrap(phone.addHabit(name: "Walk"))
        let watch = try makeWatch(transport)
        let checked = ObservedValues { watch.todayHabits.map(\.isCheckedOffToday) }
        transport.disconnect()

        watch.toggleCheckOff(id: walk.id)
        XCTAssertEqual(checked.values, [[false], [true]])
        let acknowledgement = ObservationProbe.track { _ = watch.habits }
        transport.reconnect()

        XCTAssertTrue(acknowledgement.hasFired)
        XCTAssertEqual(checked.values.last, [true])
        XCTAssertEqual(phone.todayHabits.map(\.isCheckedOffToday), [true])
    }
}