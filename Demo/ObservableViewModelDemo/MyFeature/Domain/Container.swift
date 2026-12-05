import FactoryKit

extension Container {

    var myFeatureProvider: Factory<MyFeatureProviding> {
        self {
            MyFeatureProvider()
        }
        .singleton
    }

    // MARK: UseCase

    var getSomethingUseCase: Factory<GetSomethingUseCase> {
        self {
            GetSomethingUseCaseImpl()
        }
    }

    var setSomethingUseCase: Factory<SetSomethingUseCase> {
        self {
            SetSomethingUseCaseImpl()
        }
    }
}
