/// The default actor for view model behavior.
///
/// View models marked `@ViewModelActor` share one serial executor.
/// Route slow synchronous work to dependencies with their own isolation.
/// To use another executor, declare a global actor and apply its attribute to the view model.
@globalActor
public actor ViewModelActor {
    public static let shared = ViewModelActor()
}
