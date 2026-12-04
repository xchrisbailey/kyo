import Foundation

/// Keeps a swipe that ends on a row's button from also pressing it.
///
/// A row's swipe is a simultaneous `DragGesture`, which doesn't cancel a `Button` under the finger,
/// so the button's action still runs when the swipe lifts (#202). The drag has already ended by then,
/// so the guard remembers when the drag last moved or ended rather than whether it is in progress.
/// A reference type kept in `@State`: recording a drag must not redraw the row on every frame.
final class SwipeTapGuard {
    private var lastDragEvent: Date?
    /// Has to cover the time from the drag's last event (its end, at lift) to the button's action.
    /// A real tap on the same row this soon after a drag, such as a scroll that started on it, is
    /// dropped too.
    private let window: TimeInterval = 0.35

    /// Call from the swipe's `onChanged` and `onEnded`. `onChanged` fires only once the finger has
    /// moved past the drag's minimum distance, so a tap never records one; `onEnded` covers a swipe
    /// that paused before lifting.
    func recordDrag() {
        lastDragEvent = .now
    }

    /// Runs `action` unless a drag moved or ended within the last moment.
    func tap(_ action: () -> Void) {
        if let lastDragEvent, Date.now.timeIntervalSince(lastDragEvent) < window { return }
        action()
    }
}
