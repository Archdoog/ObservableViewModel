# ObservableViewModel demo

This app shows one feature with an in-memory provider.
Press **Generate** to select a random animal. Consecutive selections can show the same animal.

## Run

The demo requires macOS 26 or iOS 26 for `Observations`.
Open the project from the `Demo` directory of this checkout.

1. Open `ObservableViewModelDemo.xcodeproj` in Xcode.
2. Select the `ObservableViewModelDemo` scheme.
3. Select My Mac or an iOS simulator.
4. Run the app.

Keep the demo inside this checkout. Its local package reference points to the repository root at `..`.

## Follow the value

1. The view calls `MyFeatureViewModel.generate()`.
2. The view model calls `SetSomethingUseCase` from a task on `ViewModelActor`.
3. The use case changes the provider's value on `MyFeatureActor`.
4. `Observations` emits the provider's value through `GetSomethingUseCase`.
5. The view model binds the value to `state.something` on `MainActor`.
6. SwiftUI shows the value.

The view starts observation with `.observe(on: viewModel)`.
The provider uses singleton scope so both use cases share the same value.
Values disappear when the app exits.

## Files

| File under `ObservableViewModelDemo/` | Purpose |
| --- | --- |
| `MyApp.swift` | App entry and navigation |
| `MyFeature/MyFeatureActor.swift` | Domain isolation for this feature |
| `MyFeature/Domain/MyFeatureProvider.swift` | Observable storage and value stream |
| `MyFeature/Domain/GetSomethingUseCase.swift` | Stream access |
| `MyFeature/Domain/SetSomethingUseCase.swift` | Value changes |
| `MyFeature/Domain/Container.swift` | FactoryKit registrations |
| `MyFeature/Presentation/MyFeatureViewModel.swift` | State, stream binding, and actions |
| `MyFeature/Presentation/MyFeature.swift` | SwiftUI view |

Use the [make-feature skill](../.agents/skills/make-feature/SKILL.md) to adapt this structure for another feature.
