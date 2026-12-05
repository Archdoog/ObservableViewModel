# ObservableViewModel

[![CI](https://github.com/Archdoog/ObservableViewModel/actions/workflows/ci.yml/badge.svg)](https://github.com/Archdoog/ObservableViewModel/actions/workflows/ci.yml)

Build SwiftUI features with observable state, actor-isolated behavior, and FactoryKit dependencies.
`@ObservableViewModel` generates dependency properties, an initializer, and `ViewModel` conformance.

## Requirements

- Swift 6.3 or later.
- iOS 17 or later, or macOS 14 or later.
- Xcode with a compatible Swift toolchain for the demo.

The demo requires iOS 26 or macOS 26 because its provider uses `Observations`.
The library also supports `AsyncStream` on its minimum deployment targets.

## Try the demo

1. Open [Demo/ObservableViewModelDemo.xcodeproj](Demo/ObservableViewModelDemo.xcodeproj) in Xcode.
2. Select the `ObservableViewModelDemo` scheme.
3. Select My Mac or an iOS simulator with a compatible runtime.
4. Run the app.
5. Press **Generate** to show a random animal.

The project uses this checkout as a local package dependency, so library changes appear in the demo.
See the [demo guide](Demo/README.md) for the data flow and file map.

## Add the package

In Xcode, add this package URL:

```text
https://github.com/Archdoog/ObservableViewModel.git
```

Add the `ObservableViewModel` product to your app target.
For a Swift package, add the dependency and product:

```swift
// Package dependencies
.package(url: "https://github.com/Archdoog/ObservableViewModel.git", from: "0.0.1")

// Target dependencies
.product(name: "ObservableViewModel", package: "ObservableViewModel")
```

If your source imports `FactoryKit`, add the Factory package and its `FactoryKit` product directly to that target.
Use the Factory URL in [Package.swift](Package.swift).

## Your first view model

Place this example in an app target that imports the library.
The button starts at **Count: 0** and increases the count with each press.

```swift
import Observation
import ObservableViewModel
import SwiftUI

struct CounterState: ViewState, Equatable {
    var count = 0
}

@ViewModelActor
@Observable
@ObservableViewModel
final class CounterViewModel {
    @MainActor var state: CounterState

    func increment() async {
        await setState { $0.count += 1 }
    }
}

struct CounterView: View {
    @State private var viewModel = CounterViewModel()

    var body: some View {
        Button("Count: \(viewModel.state.count)") {
            Task { await viewModel.increment() }
        }
    }
}
```

The view owns the view model through `@State`.
The view model runs its behavior on `ViewModelActor` and publishes state on `MainActor`, where SwiftUI reads it.
The closure form of `setState` reads and writes state in one main-actor step.
Use `await setState(\.count, 10)` to replace one field.

### What the macro expects

- A class with a global actor attribute, such as `@ViewModelActor`.
- An explicit `@Observable` attribute.
- An explicit `@MainActor var state: YourState` property, without a default value.
- A state type that conforms to `ViewState`, with `Sendable` values and a no-argument initializer.
- No initializer in the view model. The macro generates `@MainActor init(initialState: YourState = YourState())`.

To supply starting values, use `CounterViewModel(initialState: CounterState(count: 10))`.
You can use your own global actor instead of `ViewModelActor`.
Keep slow synchronous work outside the shared view model actor.

## Add dependencies and streams

Register dependencies as `Factory` properties on `Container`.
Pass their key paths to the macro:

```swift
@ViewModelActor
@Observable
@ObservableViewModel(\.getSomethingUseCase, \.setSomethingUseCase)
final class MyFeatureViewModel {
    @MainActor var state: MyFeatureState

    func observe() async {
        let values = await getSomethingUseCase.values
        await bind(values, to: \.something)
    }
}
```

This excerpt uses the state and registrations in the [complete feature](Demo/ObservableViewModelDemo/MyFeature).
The macro resolves each dependency with `Container.shared` when you create the view model.
For example, `\.getSomethingUseCase` generates `private let getSomethingUseCase = Container.shared.getSomethingUseCase()`.
Register test replacements before you create the view model.
For a custom container, declare and resolve that dependency property yourself.

Attach `.observe(on: viewModel)` to the SwiftUI view to start observation when the view appears.
SwiftUI cancels that task when the view disappears and restarts it when the view model instance changes.
Each `bind` call waits for its sequence. The sequence must respond to cancellation for the binding to stop.
For multiple streams, run the bindings in child tasks within `withDiscardingTaskGroup`.

`bind` accepts `AsyncStream`, `AsyncThrowingStream`, and sendable async sequences.
The generic sequence overload requires iOS 18 or macOS 15.
For a throwing stream, handle the error in `observe()` and set the feature's error state.

## Create a feature with an agent

Use the [make-feature skill](.agents/skills/make-feature/SKILL.md) to create a feature from the demo pattern.

Example request:

```text
Read .agents/skills/make-feature/SKILL.md and use it to create an Animals feature.
Put it in this app's Features folder.
Start with an in-memory animal value and an action that selects another animal.
```

In another app repository, give the agent the path to this checkout and the target app.
See [AGENTS.md](AGENTS.md) for repository checks.

## Test concurrent features

See [ConcurrentObservationTests.swift](Tests/ObservableViewModelTests/ConcurrentObservationTests.swift) for a complete Swift Testing example.
It uses `ObservationsShim` and `fulfillment` from [ObservationsKit](https://github.com/Archdoog/ObservationsKit).
The test target depends on `ObservationShim`, `ObservationTesting`, and `FactoryTesting`.

The suite uses `@Suite("Concurrent observation", .container)` to give each test case its own FactoryKit container and singleton scope.
Parameterized cases run concurrently with different dependency values.

The update test observes state and waits for the expected value:

```swift
let counts = ObservationsShim { viewModel.state.count }

try await counts.fulfillment(of: 0, timeout: .seconds(2))
try await counts.fulfillment(of: updatedValue, timeout: .seconds(2)) {
    await viewModel.set(updatedValue)
}
```

The test waits for the initial binding before changing the source, then cancels and awaits its observation task.
A `defer` cancels observation if `fulfillment` throws.
A separate cancellation test checks that source changes leave view state unchanged after observation stops.
The tests use the generic `bind` overload, which requires iOS 18 or macOS 15.

## Development

Run the package tests from the repository root:

```sh
swift test
```

Build the demo without signing:

```sh
xcodebuild build \
  -project Demo/ObservableViewModelDemo.xcodeproj \
  -scheme ObservableViewModelDemo \
  -destination 'platform=macOS' \
  -skipMacroValidation \
  CODE_SIGNING_ALLOWED=NO
```

## License

See [LICENSE](LICENSE).
