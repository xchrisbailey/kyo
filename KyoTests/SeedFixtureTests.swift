import SwiftData
import XCTest

/// The screenshot fixture: what a seeded launch shows on Today, and that only an in-memory launch
/// is ever seeded.
@MainActor
final class SeedFixtureTests: XCTestCase {
    private let inMemory = ["KYO_IN_MEMORY_STORE": "1", "KYO_SEED_FIXTURE": "today"]

    func testOnlyAnInMemoryLaunchNamingAKnownFixtureIsSeeded() {
        XCTAssertEqual(SeedFixtureSelection.fixture(in: inMemory), .today)
        XCTAssertNil(SeedFixtureSelection.fixture(in: ["KYO_SEED_FIXTURE": "today"]), "a launch on the real store is never seeded")
        XCTAssertNil(SeedFixtureSelection.fixture(in: ["KYO_IN_MEMORY_STORE": "1", "KYO_SEED_FIXTURE": "nope"]))
        XCTAssertNil(SeedFixtureSelection.fixture(in: ["KYO_IN_MEMORY_STORE": "1"]))
    }

    func testTheTodayFixtureFillsTodayWithTasksHabitsAndEachKindOfMemo() throws {
        let container = try KyoModelContainer.make(inMemory: true)
        SeedFixtureSelection.seedIfRequested(into: container, environment: inMemory)
        let defaults = try XCTUnwrap(UserDefaults(suiteName: "kyo.seed-fixture-tests.\(UUID().uuidString)"))

        let tasks = TaskListStore(userDefaults: defaults, modelContainer: container).tasks
        XCTAssertEqual(tasks.filter(\.isComplete).count, 1)
        XCTAssertGreaterThan(tasks.filter { !$0.isComplete }.count, 1)
        XCTAssertFalse(HabitListStore(userDefaults: defaults, modelContainer: container).habits.isEmpty)

        let memos = MemoStore(modelContainer: container, userDefaults: defaults)
        let voice = try XCTUnwrap(memos.memo(id: SeedFixture.voiceMemoID))
        XCTAssertEqual(voice.transcriptState, .transcribed)
        XCTAssertGreaterThan(memos.audioData(forMemoID: voice.id)?.count ?? 0, 1_000, "the voice memo has audio to play")
        let photo = try XCTUnwrap(memos.memo(id: SeedFixture.photoMemoID))
        XCTAssertEqual(photo.photoIDs.count, 1)
        XCTAssertNotNil(memos.memo(id: SeedFixture.writtenMemoID))
        XCTAssertEqual(Set(memos.memos.map(\.id)), [SeedFixture.voiceMemoID, SeedFixture.photoMemoID, SeedFixture.writtenMemoID])
    }
}