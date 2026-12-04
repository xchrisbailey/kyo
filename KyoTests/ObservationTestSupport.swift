import Observation
import Synchronization

/// Whether a change has reached what `read` reads since `track` started, the way a view's body
/// is told to update. It hears the first change only, so a test makes one per action it checks.
final class ObservationProbe: Sendable {
    private let fired = Mutex(false)

    var hasFired: Bool { fired.withLock { $0 } }

    @MainActor
    static func track(_ read: () -> Void) -> ObservationProbe {
        let probe = ObservationProbe()
        withObservationTracking(read) { [probe] in
            probe.fired.withLock { $0 = true }
        }
        return probe
    }
}

/// Every value `read` has given, the way a view would see them: the first, then one per change,
/// read after the change is stored.
@MainActor
final class ObservedValues<Value> {
    private(set) var values: [Value] = []
    private let read: () -> Value

    init(_ read: @escaping () -> Value) {
        self.read = read
        record()
    }

    private func record() {
        let value = withObservationTracking(options: .didSet) {
            read()
        } onChange: { [weak self] _ in
            MainActor.assumeIsolated { self?.record() }
        }
        values.append(value)
    }
}
