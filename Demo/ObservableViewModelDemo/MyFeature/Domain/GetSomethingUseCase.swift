import FactoryKit

nonisolated protocol GetSomethingUseCase: Sendable {
    var values: any AsyncSequence<String, Never> & Sendable { get async }
}

nonisolated struct GetSomethingUseCaseImpl: GetSomethingUseCase {

    @MyFeatureActor
    @Injected(\.myFeatureProvider) private var myFeatureProvider

    var values: any AsyncSequence<String, Never> & Sendable {
        get async {
            await myFeatureProvider.something
        }
    }
}
