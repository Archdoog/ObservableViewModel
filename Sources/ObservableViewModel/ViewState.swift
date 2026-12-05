/// The value a view model publishes to its view.
///
/// State crosses actor boundaries and must be `Sendable`.
/// The macro's default `initialState` argument requires a no-argument initializer.
public protocol ViewState: Sendable {
    init()
}
