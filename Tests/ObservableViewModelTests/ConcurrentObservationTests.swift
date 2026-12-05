import FactoryKit
import FactoryTesting
import Observation
import ObservationShim
import ObservationTesting
import ObservableViewModel
import Testing

@globalActor
private actor CounterSourceActor {
    static let shared = CounterSourceActor()
}

@CounterSourceActor
private protocol CounterSource: Sendable {
    var values: ObservationsShim<Int, Never> { get }
    func set(_ value: Int)
}

@CounterSourceActor
@Observable
private final class ObservableCounterSource: CounterSource {
    private var value = 0

    nonisolated init() {}

    var values: ObservationsShim<Int, Never> {
        ObservationsShim { self.value }
    }

    func set(_ value: Int) {
        self.value = value
    }
}

extension Container {
    fileprivate var observationCounter: Factory<any CounterSource> {
        self { ObservableCounterSource() }.cached
    }
}

private struct ObservedCounterState: ViewState {
    var count = -1
}

@available(iOS 18.0, macOS 15.0, *)
@ViewModelActor
@Observable
@ObservableViewModel(\.observationCounter)
private final class ObservedCounterViewModel {
    @MainActor var state: ObservedCounterState

    func observe() async {
        let values = await observationCounter.values
        await bind(values, to: \.count)
    }

    func set(_ value: Int) async {
        await observationCounter.set(value)
    }
}

@Suite("Concurrent observation", .container)
@MainActor
struct ConcurrentObservationTests {
    @Test(arguments: [10, 20, 30])
    @available(iOS 18.0, macOS 15.0, *)
    func bindsTheInitialValueFromItsOwnContainer(initialValue: Int) async throws {
        let source = ObservableCounterSource()
        await source.set(initialValue)
        Container.shared.observationCounter.register { source }
        let viewModel = ObservedCounterViewModel()
        let observation = Task { await viewModel.observe() }
        defer { observation.cancel() }

        try await ObservationsShim { viewModel.state.count }
            .fulfillment(of: initialValue, timeout: .seconds(2))

        #expect(viewModel.state.count == initialValue)
        observation.cancel()
        await observation.value
    }

    @Test(arguments: [100, 200, 300])
    @available(iOS 18.0, macOS 15.0, *)
    func bindsAnActionFromItsOwnContainer(updatedValue: Int) async throws {
        let source = ObservableCounterSource()
        Container.shared.observationCounter.register { source }
        let viewModel = ObservedCounterViewModel()
        let observation = Task { await viewModel.observe() }
        defer { observation.cancel() }
        let counts = ObservationsShim { viewModel.state.count }

        try await counts.fulfillment(of: 0, timeout: .seconds(2))
        try await counts.fulfillment(of: updatedValue, timeout: .seconds(2)) {
            await viewModel.set(updatedValue)
        }

        #expect(viewModel.state.count == updatedValue)
        observation.cancel()
        await observation.value
    }

    @Test
    @available(iOS 18.0, macOS 15.0, *)
    func cancellationStopsStateUpdatesWhileTheSourceRemainsActive() async throws {
        let source = ObservableCounterSource()
        Container.shared.observationCounter.register { source }
        let viewModel = ObservedCounterViewModel()
        let observation = Task { await viewModel.observe() }
        defer { observation.cancel() }

        try await ObservationsShim { viewModel.state.count }
            .fulfillment(of: 0, timeout: .seconds(2))
        observation.cancel()
        await observation.value

        let values = await source.values
        try await values.fulfillment(of: 99, timeout: .seconds(2)) {
            await viewModel.set(99)
        }

        #expect(viewModel.state.count == 0)
    }
}
