import Observation
import XCTest

/// What the Watch-only stores report and when, as `KyoWatchApp` and `WatchTodayView` rely on to
/// redraw: the theme and the Projects preference the phone sends, and the memo list with the
/// recordings still waiting in the outbox. September 2026, UTC.
@MainActor
final class WatchObservationTests: XCTestCase {
    private var suiteNames: [String] = []
    private var directories: [URL] = []

    override func tearDown() {
        for name in suiteNames { UserDefaults().removePersistentDomain(forName: name) }
        for directory in directories { try? FileManager.default.removeItem(at: directory) }
        suiteNames = []
        directories = []
        super.tearDown()
    }

    private func makeDefaults() -> UserDefaults {
        let name = "kyo.watch-observation.tests.\(UUID().uuidString)"
        suiteNames.append(name)
        return UserDefaults(suiteName: name)!
    }

    private func makeDirectory() -> URL {
        let directory = FileManager.default.temporaryDirectory.appending(path: "WatchObservationTests-\(UUID().uuidString)")
        directories.append(directory)
        return directory
    }

    private var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? .gmt
        return calendar
    }()

    private var now: Date {
        calendar.date(from: DateComponents(year: 2026, month: 9, day: 29, hour: 9, minute: 41))!
    }

    // MARK: Theme

    /// Every id received redraws the app's palette, even the one already worn, as every receive did
    /// when the palette was published.
    func testEveryReceivedThemeIdRedrawsThePalette() {
        let theme = WatchThemeStore(defaults: makeDefaults())
        let palettes = ObservedValues { theme.palette.themeID }

        theme.receive(themeID: "neko")
        theme.receive(themeID: "neko")

        XCTAssertEqual(palettes.values, ["bedrock", "neko", "neko"])
    }

    // MARK: Projects preference

    /// A newer preference from the phone redraws Today's task sections; a stale one leaves them.
    func testOnlyANewerProjectsPreferenceRedrawsToday() {
        let preference = WatchProjectsPreferenceStore(defaults: makeDefaults())
        let enabled = ObservedValues { preference.isEnabled }

        preference.receive(WatchProjectsPreference(revision: 20, isEnabled: false))
        preference.receive(WatchProjectsPreference(revision: 10, isEnabled: true))
        preference.receive(WatchProjectsPreference(revision: 21, isEnabled: true))

        XCTAssertEqual(enabled.values, [true, false, true])
    }

    // MARK: Memo list

    /// The first snapshot redraws the Memos section even when it has no memos for today, so "not
    /// synced yet" gives way to "no memos today".
    func testTheFirstSnapshotRedrawsWhetherTheListHasSynced() {
        let snapshots = ControllableMemoTransport()
        let list = WatchMemoList(userDefaults: makeDefaults(), now: { self.now }, calendar: calendar, sync: snapshots)
        let synced = ObservationProbe.track { _ = list.hasSynced }

        snapshots.deliver(MemoListSnapshot(revision: 1, memos: []))

        XCTAssertTrue(synced.hasFired)
        XCTAssertTrue(list.hasSynced)
    }

    /// The list mirrors every change to the outbox after it's stored, and has done so by the time
    /// the recording is handed to the transport; the entries it was built with don't count as one.
    func testTheListMirrorsEachOutboxChangeBeforeTheTransferStarts() throws {
        let defaults = makeDefaults()
        let files = ControllableMemoFileTransport()
        let outbox = WatchRecordingOutbox(userDefaults: defaults, directory: makeDirectory(), calendar: calendar, transport: files)
        let list = WatchMemoList(
            userDefaults: defaults, now: { self.now }, calendar: calendar, outbox: outbox, sync: ControllableMemoTransport()
        )
        let listed = ObservedValues { list.listedMemos.map(\.id) }
        var waitingAtTransfer: [UUID] = []
        files.onTransfer = { _, _ in waitingAtTransfer = list.waitingRecordings.map(\.id) }
        let first = UUID()
        let second = UUID()

        try outbox.saveVoiceMemo(RecordedAudio(id: first, startedAt: now, duration: 3, data: Data([1])), stoppedAtCap: false, photos: [])
        XCTAssertEqual(waitingAtTransfer, [first])
        try outbox.saveVoiceMemo(
            RecordedAudio(id: second, startedAt: now.addingTimeInterval(60), duration: 3, data: Data([2])), stoppedAtCap: false, photos: []
        )
        outbox.retire(acknowledged: [first])

        XCTAssertEqual(listed.values, [[], [first], [second, first], [second]])
    }
}
