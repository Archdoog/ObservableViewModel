import Observation

/// A view model that holds main-actor state and routes work to its actor.
///
/// `@ObservableViewModel` adds this conformance.
public protocol ViewModel: AnyObject, Observable, Sendable {
    associatedtype State: ViewState

    /// The state that SwiftUI reads synchronously from `body` on the main actor.
    @MainActor var state: State { get set }

    /// Binds the streams that update state until they finish or the task is cancelled.
    ///
    /// The `observe(on:)` view modifier calls this method. The default implementation returns immediately.
    func observe() async
}

extension ViewModel {

    public func observe() async {}

    /// Replaces the state field at `keyPath` with `value` on the main actor.
    ///
    /// Use `await` when calling from the view model actor.
    @MainActor
    public func setState<Value: Sendable>(
        _ keyPath: WritableKeyPath<State, Value>,
        _ value: Value
    ) {
        state[keyPath: keyPath] = value
    }

    /// Runs `body` with mutable state in one main-actor step.
    ///
    /// Use this form when a change depends on the previous state.
    /// Separate reads and writes let another task change state between them.
    @MainActor
    public func setState(_ body: sending (inout State) -> Void) {
        body(&state)
    }
}
