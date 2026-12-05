import FactoryKit

nonisolated protocol SetSomethingUseCase: Sendable {
    func callAsFunction(_ something: String) async
}

nonisolated struct SetSomethingUseCaseImpl: SetSomethingUseCase {

    @MyFeatureActor
    @Injected(\.myFeatureProvider) var myFeatureProvider

    func callAsFunction(_ something: String) async {
        await myFeatureProvider.set(something: something)
    }
}
