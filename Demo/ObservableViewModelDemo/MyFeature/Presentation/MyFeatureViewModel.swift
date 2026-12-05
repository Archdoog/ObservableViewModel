import Observation
import ObservableViewModel
import FactoryKit

struct MyFeatureState: ViewState, Equatable {
    var something: String = ""
}

@ViewModelActor
@Observable
@ObservableViewModel(
    \.getSomethingUseCase,
    \.setSomethingUseCase
)
final class MyFeatureViewModel {
    @MainActor var state: MyFeatureState

    func observe() async {
        let somethingStream = await getSomethingUseCase.values

        await bind(somethingStream, to: \.something)
    }

    nonisolated func generate() {
        Task {
            await setSomethingUseCase(randomString())
        }
    }

    private func randomString() -> String {
        let strings = ["🐈", "🦎", "🐕", "🐅", "🐠", "🦒"]
        let index = Int.random(in: (0..<strings.count))
        return strings[index]
    }
}
