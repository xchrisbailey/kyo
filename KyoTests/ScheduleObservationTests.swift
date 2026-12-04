import Combine
import XCTest

/// When the Schedule model is built and what it reports, as Today, Month and their sheets rely on.
@MainActor
final class ScheduleObservationTests: XCTestCase {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!
        return calendar
    }()
    private var suites: [String] = []

    override func tearDown() {
        for suite in suites { UserDefaults().removePersistentDomain(forName: suite) }
        suites = []
        super.tearDown()
    }

    private func date(_ hour: Int, _ minute: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: 2026, month: 10, day: 2, hour: hour, minute: minute))!
    }

    private func standup() -> ScheduleEvent {
        ScheduleEvent(id: ScheduleEventID(eventID: "standup", occurrenceDate: date(9)), title: "Standup", start: date(9), end: date(10))
    }

    private func makeStore(
        _ service: FakeCalendarService, now: @escaping () -> Date, openSettings: @escaping @MainActor () -> Void = {}
    ) -> ScheduleStore {
        let suite = "kyo.tests.schedule-observation.\(UUID().uuidString)"
        suites.append(suite)
        return ScheduleStore(
            service: service, now: now, calendar: calendar, locale: Locale(identifier: "en_US"),
            defaults: UserDefaults(suiteName: suite)!, openSettings: openSettings
        )
    }

    /// The state `TodayView.init` makes for the Schedule, which SwiftUI may make again while the view is on screen.
    private struct TodayState {
        let schedule: BuiltOnce<ScheduleStore>
        let month: BuiltOnce<MonthModel>
    }

    private func makeTodayState(service: FakeCalendarService, builds: @escaping () -> Void) -> TodayState {
        lazy var schedule: ScheduleStore = {
            builds()
            return makeStore(service, now: { self.date(8) })
        }()
        return TodayState(
            schedule: BuiltOnce { schedule },
            month: BuiltOnce { MonthModel(sources: [EventMonthContent(schedule: schedule, calendar: self.calendar)]) }
        )
    }

    /// Today and Month share one Schedule model, a re-run initializer builds none, and building it
    /// never asks for calendar access: only Connect does.
    func testTodayBuildsOneScheduleThatMonthSharesWithoutAskingForAccess() async {
        let service = FakeCalendarService(access: .notDetermined)
        var builds = 0
        let kept = makeTodayState(service: service) { builds += 1 }

        _ = kept.month.value
        let schedule = kept.schedule.value
        _ = makeTodayState(service: service) { builds += 1 }
        await schedule.refresh()

        XCTAssertEqual(builds, 1)
        XCTAssertEqual(schedule.access, .notDetermined)
        let requests = await service.requestCount
        XCTAssertEqual(requests, 0)
    }

    /// Each move of the clock is one presentation change for Month and one update for the section;
    /// a reading that doesn't move it is neither.
    func testEachClockMoveIsOnePresentationChange() async {
        var clock = date(8)
        let store = makeStore(FakeCalendarService(events: [standup()]), now: { clock })
        await store.refresh()
        var presentationChanges = 0
        let subscription = store.presentationDidChange.sink { presentationChanges += 1 }
        defer { subscription.cancel() }
        let seen = ObservedValues { store.asOf }

        store.updateClock()
        clock = date(9)
        store.updateClock()
        await store.refresh()

        XCTAssertEqual(presentationChanges, 1)
        XCTAssertEqual(seen.values, [date(8), date(9)])
        XCTAssertEqual(store.state(of: standup()), .inProgress)
    }

    /// A refresh that lands tells Month once, and the section reads the events it brought.
    func testARefreshTellsMonthOnceAndTheSectionSeesItsEvents() async {
        let store = makeStore(FakeCalendarService(events: [standup()]), now: { self.date(8) })
        var visibleChanges = 0
        let subscription = store.visibleEventsDidChange.sink { visibleChanges += 1 }
        defer { subscription.cancel() }
        let seen = ObservedValues { store.events.map(\.title) }

        await store.refresh()

        XCTAssertEqual(visibleChanges, 1)
        XCTAssertEqual(seen.values.last, ["Standup"])
    }

    /// Each Open Settings tap opens Settings once and is one update to the control's reported value.
    func testEachOpenSettingsTapIsOneRequest() async {
        var opens = 0
        let store = makeStore(FakeCalendarService(access: .denied), now: { self.date(8) }, openSettings: { opens += 1 })
        await store.refresh()
        let seen = ObservedValues { store.settingsOpenRequests }

        store.openSettings()
        store.openSettings()

        XCTAssertEqual(opens, 2)
        XCTAssertEqual(seen.values, [0, 1, 2])
    }

    /// Opening and closing an event's details are each one change to what the details sheet reads.
    func testOpeningAndClosingDetailsUpdatesTheSheet() async {
        let event = standup()
        let store = makeStore(FakeCalendarService(events: [event]), now: { self.date(8) })
        await store.refresh()
        let seen = ObservedValues { store.presentedDetail?.id }

        store.open(event.id)
        store.dismissDetail()

        XCTAssertEqual(seen.values, [nil, event.id, nil])
    }
}
