/// Holds a value that isn't built until it is first read, then keeps it.
///
/// A value assigned to `@State` in a view's initializer is evaluated on every init, and SwiftUI keeps
/// only the first. A store whose initializer has side effects and needs the initializer's arguments
/// goes in one of these instead: making the holder builds nothing, so the holders later inits make
/// are thrown away unread, and the store is built once, by the holder SwiftUI kept.
@MainActor
final class BuiltOnce<Value: AnyObject> {
    private let make: () -> Value

    init(_ make: @escaping () -> Value) {
        self.make = make
    }

    private(set) lazy var value: Value = make()
}
