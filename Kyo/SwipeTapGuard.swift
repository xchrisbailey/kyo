import Foundation

/// Keeps a swipe that ends on a row's button from also pressing it.
///
/// A row's swipe is a simultaneous `DragGesture`, which doesn't cancel a `Button` under the finger,
/// so the button's action still runs when the swipe lifts (#202). The drag has already ended by then,
/// so the guard remembers when the drag last moved rather than whether it is in progress.
/// A reference type kept in `@State`: recording a drag must not redraw the row on every frame.
final class SwipeTapGuard {
    private var lastDragChange: Date?
    private let window: TimeInterval = 0.35

    /// Call from the swipe's `onChanged`, which fires only once the finger has moved past the drag's
    /// minimum distance, so a tap never records one.
    func dragChanged() {
        lastDragChange = .now
    }

    /// Runs `action` unless a swipe moved within the last moment.
    func tap(_ action: () -> Void) {
        if let lastDragChange, Date.now.timeIntervalSince(lastDragChange) < window { return }
        action()
    }
}
