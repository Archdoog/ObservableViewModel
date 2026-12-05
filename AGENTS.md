# Repository guide

Read [README.md](README.md) for setup and public usage.

## Create a feature

When you create a feature with ObservableViewModel, read [.agents/skills/make-feature/SKILL.md](.agents/skills/make-feature/SKILL.md).
Use [Demo/ObservableViewModelDemo/MyFeature](Demo/ObservableViewModelDemo/MyFeature) as the working reference.
Create app features in the requested app target, outside the library's `Sources` directory.

## Change the library

- Keep runtime APIs in `Sources/ObservableViewModel` and macro expansion in `Sources/ObservableViewModelMacros`.
- Preserve the explicit actor, `@Observable`, and state declarations that the macro requires.
- Keep view state on `MainActor` and feature behavior on its declared global actor.
- When behavior changes, add or update a test in `Tests/ObservableViewModelTests`.
- When the public pattern changes, update the README, demo, and feature skill together.

## Verify changes

Run `swift test` from the repository root for library or macro changes.
For demo changes, build the Xcode project with the command in [README.md](README.md#development).
Use `-destination 'generic/platform=iOS Simulator'` to check its iOS build.
Report the checks you ran and any checks you could not complete.

## Write documentation

Use short, active sentences and consistent names.
Check examples against the package's Swift language mode and deployment targets.
State higher OS requirements for APIs such as `Observations`.
