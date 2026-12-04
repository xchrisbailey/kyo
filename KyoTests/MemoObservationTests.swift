import Combine
import SwiftData
import XCTest

/// When the memo store, quick capture, a recording and Memo → Task are built and what they report,
/// as Today, Month, the recorder and the Memo → Task sheet rely on.
@MainActor
final class MemoObservationTests: XCTestCase {
    private var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        return calendar
    }()

    private var now = Date()

    override func setUp() {
        super.setUp()
        now = calendar.date(from: DateComponents(year: 2026, month: 9, day: 29, hour: 9, minute: 41))!
    }

    // MARK: Memo store

    /// The state `TodayView.init` makes for memos, which SwiftUI may make again while the view is on screen.
    private struct TodayState {
        let memoStore: BuiltOnce<MemoStore>
        let projects: BuiltOnce<ProjectListStore>
        let month: BuiltOnce<MonthModel>
    }

    private var memoStoreBuilds = 0

    private func makeTodayState(container: ModelContainer, memoSync: ControllableMemoTransport, recordings: ControllableMemoFileTransport) -> TodayState {
        lazy var memoStore: MemoStore = {
            memoStoreBuilds += 1
            return MemoStore(modelContainer: container, memoSync: memoSync, watchRecordings: recordings)
        }()
        return TodayState(
            memoStore: BuiltOnce { memoStore },
            projects: BuiltOnce { ProjectListStore(modelContainer: container, taskList: TaskListStore(modelContainer: container), memoStore: memoStore) },
            month: BuiltOnce { MonthModel(sources: [MemoMonthContent(store: memoStore)]) }
        )
    }

    /// The store registers for memo sync and Watch recordings and publishes a snapshot as it's built
    /// (ADR 0005), so Today, its projects and Month share one, and a re-run initializer builds none.
    func testTodayBuildsOneMemoStoreSharedByProjectsAndMonth() throws {
        let container = try KyoModelContainer.make(inMemory: true)
        let memoSync = ControllableMemoTransport()
        let recordings = ControllableMemoFileTransport()
        let kept = makeTodayState(container: container, memoSync: memoSync, recordings: recordings)
        XCTAssertEqual(memoStoreBuilds, 0)
        XCTAssertTrue(memoSync.published.isEmpty)

        let store = kept.memoStore.value
        _ = kept.projects.value
        _ = kept.month.value
        _ = makeTodayState(container: container, memoSync: memoSync, recordings: recordings)

        XCTAssertTrue(kept.projects.value.memoStore === store)
        XCTAssertEqual(memoStoreBuilds, 1)
        XCTAssertEqual(memoSync.published.count, 1)
    }

    /// Every refresh reports a change to Today's memos, even one that leaves them equal, as it did
    /// when they were published.
    func testEveryRefreshReportsTodaysMemosEvenWhenUnchanged() throws {
        let store = MemoStore(modelContainer: try KyoModelContainer.make(inMemory: true), now: { self.now }, calendar: calendar)
        store.addWrittenMemo(text: "Call the dentist")
        let memos = ObservedValues { store.memos.map(\.text) }

        store.refreshForCurrentDay()

        XCTAssertEqual(memos.values, [["Call the dentist"], ["Call the dentist"]])
    }

    /// Month is told once of each change to the saved memos, after it's stored, as it was when the
    /// revision was published.
    func testMonthIsToldOnceOfEachMemoChangeAfterItIsStored() throws {
        let store = MemoStore(modelContainer: try KyoModelContainer.make(inMemory: true), now: { self.now }, calendar: calendar)
        let content = MemoMonthContent(store: store)
        let today = calendar.startOfDay(for: now)
        var rowsAtEachChange: [Int] = []
        let subscription = content.changes.sink {
            rowsAtEachChange.append(content.content(on: [today], calendar: self.calendar)[today]?.rows.count ?? 0)
        }
        defer { subscription.cancel() }

        let memo = try XCTUnwrap(store.addWrittenMemo(text: "Call the dentist"))
        store.deleteMemo(id: memo.id)

        XCTAssertEqual(rowsAtEachChange, [1, 0])
    }

    /// An open card reads its memo, and a project's memo list reads the project's memos, straight
    /// from storage; a change to the memo redraws both, as every store change did when it was published.
    func testAChangeToAMemoRedrawsWhatReadsItOrItsProjectsMemos() throws {
        let container = try KyoModelContainer.make(inMemory: true)
        let store = MemoStore(modelContainer: container, now: { self.now }, calendar: calendar)
        let projects = ProjectListStore(modelContainer: container, taskList: TaskListStore(modelContainer: container), memoStore: store)
        let project = try XCTUnwrap(projects.createProject(name: "Kyo"))
        let memo = try XCTUnwrap(store.addWrittenMemo(text: "Call the dentist", photos: [], projectID: project.id))
        let card = ObservationProbe.track { _ = store.memo(id: memo.id) }
        let projectMemos = ObservationProbe.track { _ = store.memos(in: project.id) }

        store.assignMemo(id: memo.id, to: nil)

        XCTAssertTrue(card.hasFired)
        XCTAssertTrue(projectMemos.hasFired)
        XCTAssertNil(store.memo(id: memo.id)?.projectID)
        XCTAssertTrue(store.memos(in: project.id).isEmpty)
        let edited = ObservationProbe.track { _ = store.memo(id: memo.id) }

        store.editMemo(id: memo.id, text: "Call the dentist today")

        XCTAssertTrue(edited.hasFired)
    }

    // MARK: Quick capture

    /// An intent's request reaches Today, and applying it clears it; what Today reports showing
    /// redraws nothing.
    func testOnlyRequestsRedrawWhatReadsThePendingCapture() throws {
        let router = QuickCaptureRouter()
        let reported = ObservationProbe.track { _ = router.pending }

        router.report(surface: .otherSheet)
        XCTAssertFalse(reported.hasFired)

        router.perform(.recordMemo)
        XCTAssertTrue(reported.hasFired)
        let request = try XCTUnwrap(router.pending)
        let applied = ObservationProbe.track { _ = router.pending }

        router.markApplied(request)

        XCTAssertTrue(applied.hasFired)
        XCTAssertNil(router.pending)
    }

    // MARK: Recording

    /// A tick moves the clock and the waveform many times a second; it redraws what reads them and
    /// leaves the controls and photos alone.
    func testATickRedrawsOnlyTheElapsedTimeAndWaveform() async throws {
        let store = MemoStore(modelContainer: try KyoModelContainer.make(inMemory: true), now: { self.now }, calendar: calendar)
        let session = VoiceRecordingSession(recorder: FakeAudioRecorder(), memos: store, now: { self.now })
        await session.begin()
        XCTAssertEqual(session.phase, .recording)
        let controls = ObservationProbe.track { _ = session.phase; _ = session.photos; _ = session.outcome }
        let clock = ObservationProbe.track { _ = session.elapsed }
        let waveform = ObservationProbe.track { _ = session.levels }

        now = now.addingTimeInterval(1)
        session.tick()

        XCTAssertTrue(clock.hasFired)
        XCTAssertTrue(waveform.hasFired)
        XCTAssertFalse(controls.hasFired)
    }

    // MARK: Memo → Task

    /// The sheet redraws when the suggestions it was finding arrive.
    func testFoundSuggestionsRedrawTheSheet() async throws {
        let container = try KyoModelContainer.make(inMemory: true)
        let model = FakeOnDeviceLanguageModel(availability: .available, answer: .suggestions(["Call the dentist"]))
        let suggestions = MemoTaskSuggestions(memoText: "Call the dentist", model: model, tasks: TaskListStore(modelContainer: container))
        let sheet = ObservationProbe.track { _ = suggestions.phase; _ = suggestions.rows }

        await suggestions.load()

        XCTAssertTrue(sheet.hasFired)
        XCTAssertEqual(suggestions.rows.map(\.text), ["Call the dentist"])
    }
}
