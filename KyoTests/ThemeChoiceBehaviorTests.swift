import XCTest

/// Which theme the app wears: Bedrock until a pick, a pick kept in the injected `UserDefaults`, and
/// Bedrock again for a stored value that names no current theme.
@MainActor
final class ThemeChoiceBehaviorTests: XCTestCase {
    private var suiteNames: [String] = []

    override func tearDown() {
        for name in suiteNames { UserDefaults().removePersistentDomain(forName: name) }
        suiteNames = []
        super.tearDown()
    }

    private func makeDefaults() -> UserDefaults {
        let name = "kyo.theme.tests.\(UUID().uuidString)"
        suiteNames.append(name)
        return UserDefaults(suiteName: name)!
    }

    /// Every window's theme follows the store through Observation.
    func testAPickNotifiesWhatIsObservingTheTheme() {
        let store = ThemeStore(defaults: makeDefaults())
        var shownAtChange: [String] = []
        withObservationTracking(options: .didSet) {
            _ = store.current
        } onChange: { _ in
            MainActor.assumeIsolated { shownAtChange.append(store.current.id) }
        }

        store.select(.neko)

        XCTAssertEqual(shownAtChange, [Theme.neko.id])
    }

    func testTheThemeIsBedrockWhenNothingIsStored() {
        let store = ThemeStore(defaults: makeDefaults())

        XCTAssertEqual(store.current.id, Theme.bedrock.id)
    }

    /// A user who picked Kyo before the default moved has `kyo` stored, and keeps it.
    func testAStoredKyoStillGivesKyo() {
        let defaults = makeDefaults()
        defaults.set("kyo", forKey: ThemeStore.storageKey)

        XCTAssertEqual(ThemeStore(defaults: defaults).current.id, Theme.kyo.id)
    }

    func testAPickAppliesAtOnce() {
        let store = ThemeStore(defaults: makeDefaults())

        store.select(.neko)

        XCTAssertEqual(store.current.id, Theme.neko.id)
    }

    func testAPickIsReadBackByANewStoreOnTheSameDefaults() {
        let defaults = makeDefaults()
        ThemeStore(defaults: defaults).select(.neko)

        XCTAssertEqual(ThemeStore(defaults: defaults).current.id, Theme.neko.id)
    }

    func testPickingKyoAgainIsReadBackToo() {
        let defaults = makeDefaults()
        let store = ThemeStore(defaults: defaults)
        store.select(.neko)
        store.select(.kyo)

        XCTAssertEqual(ThemeStore(defaults: defaults).current.id, Theme.kyo.id)
    }

    func testAStoredValueNamingNoCurrentThemeGivesBedrock() {
        let defaults = makeDefaults()
        defaults.set("a-theme-that-was-removed", forKey: ThemeStore.storageKey)

        XCTAssertEqual(ThemeStore(defaults: defaults).current.id, Theme.bedrock.id)
    }

    func testAStoredValueOfTheWrongTypeGivesBedrock() {
        let defaults = makeDefaults()
        defaults.set(7, forKey: ThemeStore.storageKey)

        XCTAssertEqual(ThemeStore(defaults: defaults).current.id, Theme.bedrock.id)
    }

    func testBedrockComesFirst() {
        XCTAssertEqual(Theme.all.map(\.id), ["bedrock", "kyo", "neko", "techo"])
    }

    func testEveryThemeHasItsOwnID() {
        XCTAssertEqual(Set(Theme.all.map(\.id)).count, Theme.all.count)
    }

    func testEveryThemeIsFoundByItsId() {
        for theme in Theme.all {
            XCTAssertEqual(Theme.withID(theme.id)?.id, theme.id)
        }
    }
}
