import XCTest

/// The holder `TodayView` keeps Month's model in: a holder that is made but never read builds
/// nothing, so the holders a re-run initializer makes are free, and the one SwiftUI keeps builds its
/// value once, from the same stores the view's other state was built from.
@MainActor
final class BuiltOnceBehaviorTests: XCTestCase {
    private final class Store {}

    func testMakingAHolderBuildsNothing() {
        var builds = 0
        _ = BuiltOnce { builds += 1; return Store() }

        XCTAssertEqual(builds, 0)
    }

    func testTheValueIsBuiltOnFirstReadAndKept() {
        var builds = 0
        let holder = BuiltOnce { builds += 1; return Store() }

        let first = holder.value
        let second = holder.value

        XCTAssertEqual(builds, 1)
        XCTAssertTrue(first === second)
    }

    /// As in `TodayView.init`: a store in a local `lazy var` that another state value reads first is
    /// the one the holder's value is built from, not a second copy.
    func testAHolderSharesALazyStoreAlreadyBuiltForAnotherReader() {
        final class Model {
            let store: Store
            init(store: Store) { self.store = store }
        }
        var storeBuilds = 0
        lazy var store: Store = {
            storeBuilds += 1
            return Store()
        }()
        let holder = BuiltOnce { Model(store: store) }

        let readFirst = store

        XCTAssertTrue(holder.value.store === readFirst)
        XCTAssertEqual(storeBuilds, 1)
    }
}
