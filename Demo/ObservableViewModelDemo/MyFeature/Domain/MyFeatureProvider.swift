import Observation

protocol MyFeatureProviding: Sendable {
    nonisolated var something: any AsyncSequence<String, Never> & Sendable { get }
    @MyFeatureActor func set(something: String)
}

@MyFeatureActor
@Observable
final class MyFeatureProvider: MyFeatureProviding, Sendable {

    private var currentSomething: String?
    nonisolated var something: any AsyncSequence<String, Never> & Sendable {
        Observations { @MyFeatureActor in
            self.currentSomething
        }
        .compactMap { $0 }
    }

    nonisolated init() {
    }

    func set(something: String) {
        currentSomething = something
    }
}
