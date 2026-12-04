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
